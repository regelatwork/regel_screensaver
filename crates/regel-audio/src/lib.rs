//! regel-audio: Low-latency PipeWire & FFT frequency analysis kernel with Automatic Gain Control (AGC) and Gamma curve.

use rustfft::{num_complex::Complex, FftPlanner};
use serde::{Deserialize, Serialize};
use std::sync::Arc;

/// Represents normalized audio frequency bands (0.0 to 1.0) and metrics.
#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq)]
#[repr(C)]
pub struct AudioSpectrum {
    /// Sub-bass frequencies (20 Hz - 60 Hz): Drives shockwaves, gravity wells, heavy impacts.
    pub sub_bass: f32,
    /// Bass frequencies (60 Hz - 250 Hz): Drives rhythm pulses, dye jets, and building height EQ.
    pub bass: f32,
    /// Mid-range frequencies (250 Hz - 4 kHz): Drives vocal turbulence and organism activity.
    pub mids: f32,
    /// Treble frequencies (4 kHz - 20 kHz): Drives sparkles, rain mist, dew drops, laser flickers.
    pub treble: f32,
    /// Root Mean Square (RMS) overall amplitude volume (0.0 to 1.0).
    pub rms: f32,
    /// Transient attack burst indicator (percussive claps, snare hits, key strikes, mic taps).
    pub transient: bool,
    /// Estimated tempo in Beats Per Minute (BPM, typically 40.0 to 240.0).
    pub bpm: f32,
    /// Discrete rhythmic beat pulse (quarter-note trigger).
    pub beat: bool,
    /// Discrete measure/downbeat pulse (beat 1 of measure).
    pub downbeat: bool,
    /// Continuous cyclic phase ramp (0.0 to 1.0) indicating progress through current beat.
    pub beat_phase: f32,
    /// Singing voice activity indicator (isolated melodic vocals vs speech/noise).
    pub is_vocal: bool,
    /// Vocal formant energy level (0.0 to 1.0).
    pub vocal_energy: f32,
}

impl Default for AudioSpectrum {
    fn default() -> Self {
        Self {
            sub_bass: 0.05,
            bass: 0.05,
            mids: 0.05,
            treble: 0.05,
            rms: 0.05,
            transient: false,
            bpm: 120.0,
            beat: false,
            downbeat: false,
            beat_phase: 0.0,
            is_vocal: false,
            vocal_energy: 0.0,
        }
    }
}

/// Real-time FFT spectrum analyzer with Automatic Gain Control (AGC), Gamma response, and ambient floor.
pub struct SpectrumAnalyzer {
    sample_rate: f32,
    window_size: usize,
    hann_window: Vec<f32>,
    planner: Arc<dyn rustfft::Fft<f32>>,
    previous_rms: f32,
    ambient_floor: f32,
    auto_gain: bool,
    manual_gain: f32,
    gamma: f32,
    running_peak: f32,
    previous_bass: f32,
    previous_sub_bass: f32,
    previous_mids: f32,
    previous_treble: f32,
    onset_baseline: f32,
    ioi_history: [f32; 8],
    ioi_count: usize,
    ioi_cursor: usize,
    has_beat_lock: bool,
    time_since_last_beat: f32,
    off_phase_streak: u32,
    bar_energies: [f32; 4],
    accent_candidate: u32,
    accent_streak: u32,
    estimated_bpm: f32,
    beat_phase: f32,
    beat_counter: u32,
    last_onset_time: f32,
    elapsed_time: f32,
    silence_duration: f32,
    vocal_hysteresis: f32,
}

impl SpectrumAnalyzer {
    /// Creates a new spectrum analyzer for a given sample rate (e.g., 48000 Hz) and FFT size (e.g., 1024).
    pub fn new(sample_rate: f32, window_size: usize, ambient_floor: f32) -> Self {
        assert!(window_size.is_power_of_two(), "FFT window size must be power of two");

        let mut planner = FftPlanner::new();
        let fft = planner.plan_fft_forward(window_size);

        // Precompute Hann window to reduce spectral leakage
        let hann_window: Vec<f32> = (0..window_size)
            .map(|i| {
                0.5 * (1.0 - ((2.0 * std::f32::consts::PI * i as f32) / (window_size as f32 - 1.0)).cos())
            })
            .collect();

        Self {
            sample_rate,
            window_size,
            hann_window,
            planner: fft,
            previous_rms: 0.0,
            ambient_floor: ambient_floor.max(0.01),
            auto_gain: true,
            manual_gain: 3.0,
            gamma: 0.45,
            running_peak: 0.06,
            previous_bass: 0.05,
            previous_sub_bass: 0.05,
            previous_mids: 0.05,
            previous_treble: 0.05,
            onset_baseline: 0.0,
            ioi_history: [0.5; 8],
            ioi_count: 0,
            ioi_cursor: 0,
            has_beat_lock: false,
            time_since_last_beat: 0.0,
            off_phase_streak: 0,
            bar_energies: [0.0; 4],
            accent_candidate: 0,
            accent_streak: 0,
            estimated_bpm: 120.0,
            beat_phase: 0.0,
            beat_counter: 0,
            last_onset_time: -1.0,
            elapsed_time: 0.0,
            silence_duration: 0.0,
            vocal_hysteresis: 0.0,
        }
    }

    pub fn set_auto_gain(&mut self, enabled: bool) {
        self.auto_gain = enabled;
    }

    pub fn set_manual_gain(&mut self, gain: f32) {
        self.manual_gain = gain.clamp(0.1, 20.0);
    }

    pub fn set_gamma(&mut self, gamma: f32) {
        self.gamma = gamma.clamp(0.20, 1.0);
    }

    pub fn auto_gain(&self) -> bool {
        self.auto_gain
    }

    pub fn manual_gain(&self) -> f32 {
        self.manual_gain
    }

    pub fn gamma(&self) -> f32 {
        self.gamma
    }

    /// Analyzes a slice of raw mono PCM float samples and extracts normalized spectrum bands.
    pub fn analyze(&mut self, samples: &[f32]) -> AudioSpectrum {
        if samples.len() < self.window_size {
            return AudioSpectrum::default();
        }

        // 1. Sanitize incoming PCM samples against non-finite values (NaN / Inf) and clamp to [-1.0, 1.0]
        let sanitized_samples: Vec<f32> = samples[..self.window_size]
            .iter()
            .map(|&s| if s.is_finite() { s.clamp(-1.0, 1.0) } else { 0.0 })
            .collect();

        // Calculate raw RMS volume
        let sum_squares: f32 = sanitized_samples.iter().map(|&s| s * s).sum();
        let raw_rms = (sum_squares / self.window_size as f32).sqrt().min(1.0);

        // 2. Apply Hann window & prepare complex buffer
        let mut buffer: Vec<Complex<f32>> = sanitized_samples
            .iter()
            .zip(&self.hann_window)
            .map(|(&sample, &window)| Complex {
                re: sample * window,
                im: 0.0,
            })
            .collect();

        // 3. Execute forward FFT
        self.planner.process(&mut buffer);

        // 4. Calculate magnitude spectrum for positive frequencies
        let half_size = self.window_size / 2;
        let bin_hz = self.sample_rate / self.window_size as f32;

        let mut sub_bass_max = 0.0f32;
        let mut bass_max = 0.0f32;
        let mut mids_max = 0.0f32;
        let mut treble_max = 0.0f32;

        let mut vocal_sum = 0.0f32;
        let mut vocal_max = 0.0f32;
        let mut vocal_bins = 0usize;
        let mut total_magnitude_sum = 0.0f32;

        for bin in 1..half_size {
            let freq = bin as f32 * bin_hz;
            let magnitude = (buffer[bin].re.hypot(buffer[bin].im)) * 2.0 / (self.window_size as f32);
            total_magnitude_sum += magnitude;

            if freq >= 20.0 && freq < 60.0 {
                sub_bass_max = sub_bass_max.max(magnitude);
            } else if freq >= 60.0 && freq < 250.0 {
                bass_max = bass_max.max(magnitude);
            } else if freq >= 250.0 && freq < 4000.0 {
                mids_max = mids_max.max(magnitude);
            } else if freq >= 4000.0 && freq < 20000.0 {
                treble_max = treble_max.max(magnitude);
            }

            if freq >= 800.0 && freq <= 3500.0 {
                vocal_sum += magnitude;
                vocal_max = vocal_max.max(magnitude);
                vocal_bins += 1;
            }
        }

        // 5. Automatic Gain Control (AGC) & Adaptive Peak Tracking
        let frame_peak = sub_bass_max.max(bass_max).max(mids_max).max(treble_max).max(raw_rms);

        if frame_peak > self.running_peak {
            // Fast attack: immediate responsiveness to mic hits and loud transients
            self.running_peak = self.running_peak * 0.25 + frame_peak * 0.75;
        } else {
            // Slow decay: adapts back toward sensitivity floor over ~2 seconds
            self.running_peak = (self.running_peak * 0.993).max(0.015);
        }

        let effective_multiplier = if self.auto_gain {
            let target_headroom = 0.85;
            let dynamic_factor = (target_headroom / self.running_peak.max(0.01)).clamp(1.0, 35.0);
            dynamic_factor * self.manual_gain
        } else {
            self.manual_gain * 3.0
        };

        // 6. Gamma Perceptual Non-linear Mapping with Soft Noise Gate
        let gamma = self.gamma;
        let floor = self.ambient_floor;

        let process_band = |raw: f32| -> f32 {
            // Soft noise gate knee between 0.001 and 0.006 to suppress line hiss in silence
            let gate = if raw < 0.001 {
                0.0
            } else if raw > 0.006 {
                1.0
            } else {
                (raw - 0.001) / 0.005
            };

            let amplified = (raw * effective_multiplier * gate).clamp(0.0, 1.0);
            let curved = if amplified > 0.0 {
                amplified.powf(gamma)
            } else {
                0.0
            };
            curved.clamp(0.0, 1.0).max(floor)
        };

        let norm_sub_bass = process_band(sub_bass_max);
        let norm_bass = process_band(bass_max);
        let norm_mids = process_band(mids_max);
        let norm_treble = process_band(treble_max);
        let norm_rms = process_band(raw_rms);

        // 7. Detect percussive transient (mic taps, percussive claps, drum kicks)
        let transient = (norm_rms - self.previous_rms) > 0.20
            || (raw_rms > 0.015 && raw_rms > self.previous_rms * 2.5);

        // 8. Broadband Multi-Band Beat, Tempo & Bar Tracking
        let dt = self.window_size as f32 / self.sample_rate;
        self.elapsed_time += dt;
        self.time_since_last_beat += dt;

        let sub_flux = (norm_sub_bass - self.previous_sub_bass).max(0.0);
        let bass_flux = (norm_bass - self.previous_bass).max(0.0);
        let mids_flux = (norm_mids - self.previous_mids).max(0.0);
        let treble_flux = (norm_treble - self.previous_treble).max(0.0);
        let rms_flux = (norm_rms - self.previous_rms).max(0.0);

        let onset_strength = sub_flux * 0.70
            + bass_flux * 1.10
            + mids_flux * 0.90
            + treble_flux * 0.60
            + rms_flux * 1.00;
        let onset_threshold = self.onset_baseline * 1.55 + 0.14;
        let is_onset = raw_rms > 0.004
            && onset_strength > onset_threshold
            && (self.elapsed_time - self.last_onset_time) > 0.18;
        self.onset_baseline = self.onset_baseline * 0.90 + onset_strength * 0.10;

        if is_onset {
            let interval = self.elapsed_time - self.last_onset_time;
            self.last_onset_time = self.elapsed_time;

            if interval >= 0.25 && interval <= 1.55 {
                self.ioi_history[self.ioi_cursor] = interval;
                self.ioi_cursor = (self.ioi_cursor + 1) % self.ioi_history.len();
                self.ioi_count = (self.ioi_count + 1).min(self.ioi_history.len());

                // Find consensus interval cluster within +-12% tolerance
                let mut best_count = 0usize;
                let mut best_sum = 0.0f32;
                for i in 0..self.ioi_count {
                    let center = self.ioi_history[i];
                    let mut count = 0usize;
                    let mut sum = 0.0f32;
                    for j in 0..self.ioi_count {
                        let cand = self.ioi_history[j];
                        if (cand - center).abs() <= center * 0.12 {
                            count += 1;
                            sum += cand;
                        }
                    }
                    if count > best_count {
                        best_count = count;
                        best_sum = sum;
                    }
                }

                let consensus_interval = if best_count >= 2 {
                    best_sum / best_count as f32
                } else {
                    interval
                };

                let instant_bpm = 60.0 / consensus_interval;
                let normalized_bpm = if instant_bpm < 45.0 {
                    instant_bpm * 2.0
                } else if instant_bpm > 195.0 {
                    instant_bpm * 0.5
                } else {
                    instant_bpm
                };

                let alpha = if !self.has_beat_lock || best_count >= 3 { 0.45 } else { 0.20 };
                self.estimated_bpm = (self.estimated_bpm * (1.0 - alpha) + normalized_bpm * alpha).clamp(40.0, 240.0);
            }
        }

        let beat_period = 60.0 / self.estimated_bpm.max(40.0);
        self.beat_phase += dt / beat_period;

        let mut beat = false;
        let mut downbeat = false;
        let mut first_locked_beat = false;

        if is_onset {
            if !self.has_beat_lock {
                beat = true;
                downbeat = true;
                first_locked_beat = true;
                self.has_beat_lock = true;
                self.beat_phase = 0.0;
                self.beat_counter = 0;
                self.time_since_last_beat = 0.0;
                self.off_phase_streak = 0;
                self.bar_energies = [0.0; 4];
                self.bar_energies[0] = frame_peak;
            } else {
                let err = if self.beat_phase >= 0.5 {
                    self.beat_phase - 1.0
                } else {
                    self.beat_phase
                };

                if self.beat_phase >= 0.72 && self.time_since_last_beat >= beat_period * 0.55 {
                    beat = true;
                    self.beat_phase = 0.0;
                    self.time_since_last_beat = 0.0;
                    self.off_phase_streak = 0;
                } else if self.beat_phase <= 0.25 && self.time_since_last_beat < beat_period * 0.50 {
                    self.beat_phase = (self.beat_phase * 0.5).max(0.0);
                    self.off_phase_streak = 0;
                } else {
                    self.off_phase_streak += 1;
                    if self.off_phase_streak >= 2 && self.time_since_last_beat >= beat_period * 0.50 {
                        beat = true;
                        self.beat_phase = 0.0;
                        self.time_since_last_beat = 0.0;
                        self.off_phase_streak = 0;
                    } else {
                        self.beat_phase = (self.beat_phase - err * 0.50).rem_euclid(1.0);
                    }
                }
            }
        }

        if self.beat_phase >= 1.0 {
            self.beat_phase -= 1.0;
            if !beat && self.has_beat_lock && self.time_since_last_beat >= beat_period * 0.50 {
                beat = true;
                self.time_since_last_beat = 0.0;
            }
        }

        if beat && !first_locked_beat {
            self.beat_counter = (self.beat_counter + 1) % 4;
            let idx = self.beat_counter as usize;
            self.bar_energies[idx] = self.bar_energies[idx] * 0.65 + frame_peak * 0.35;

            // Detect consistent accented downbeat if another beat position is >28% louder
            let mut max_idx = 0usize;
            for i in 1..4 {
                if self.bar_energies[i] > self.bar_energies[max_idx] {
                    max_idx = i;
                }
            }
            let other_sum: f32 = (0..4)
                .filter(|&i| i != max_idx)
                .map(|i| self.bar_energies[i])
                .sum();
            let other_avg = other_sum / 3.0;
            if max_idx != 0 && other_avg > 0.01 && self.bar_energies[max_idx] > other_avg * 1.28 {
                if self.accent_candidate == max_idx as u32 {
                    self.accent_streak += 1;
                } else {
                    self.accent_candidate = max_idx as u32;
                    self.accent_streak = 1;
                }
                if self.accent_streak >= 2 && idx == max_idx {
                    self.beat_counter = 0;
                    self.accent_streak = 0;
                }
            } else {
                self.accent_streak = 0;
            }

            if self.beat_counter == 0 {
                downbeat = true;
            }
        }

        // 9. Vocal Presence & Harmonic Formant Detection
        let vocal_avg = if vocal_bins > 0 { vocal_sum / vocal_bins as f32 } else { 0.0 };
        let vocal_concentration = if total_magnitude_sum > 0.0001 { vocal_sum / total_magnitude_sum } else { 0.0 };
        let harmonic_salience = if vocal_avg > 0.0001 { vocal_max / vocal_avg } else { 0.0 };

        let candidate_vocal = raw_rms > 0.012 && vocal_concentration > 0.28 && harmonic_salience > 2.5;
        if candidate_vocal {
            self.vocal_hysteresis = (self.vocal_hysteresis * 0.75 + 0.25).min(1.0);
        } else {
            self.vocal_hysteresis = (self.vocal_hysteresis * 0.92).max(0.0);
        }

        let mut is_vocal = self.vocal_hysteresis > 0.45;
        let mut vocal_energy = (norm_mids * self.vocal_hysteresis).clamp(0.0, 1.0);

        // 10. Silence Gating (Zero-activity in prolonged quiet audio)
        let silence_timeout = (beat_period * 2.4).max(1.8);
        if raw_rms < 0.004 {
            self.silence_duration += dt;
            if self.silence_duration > silence_timeout {
                beat = false;
                downbeat = false;
                self.has_beat_lock = false;
                self.beat_counter = 0;
                self.off_phase_streak = 0;
            }
            if self.silence_duration > 0.35 {
                is_vocal = false;
                self.vocal_hysteresis = 0.0;
                vocal_energy = 0.0;
            }
        } else {
            self.silence_duration = 0.0;
        }

        self.previous_rms = norm_rms;
        self.previous_bass = norm_bass;
        self.previous_sub_bass = norm_sub_bass;
        self.previous_mids = norm_mids;
        self.previous_treble = norm_treble;

        AudioSpectrum {
            sub_bass: norm_sub_bass,
            bass: norm_bass,
            mids: norm_mids,
            treble: norm_treble,
            rms: norm_rms,
            transient,
            bpm: self.estimated_bpm,
            beat,
            downbeat,
            beat_phase: self.beat_phase,
            is_vocal,
            vocal_energy,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn generate_sine(sample_rate: f32, freq: f32, amplitude: f32, count: usize) -> Vec<f32> {
        (0..count)
            .map(|i| amplitude * (2.0 * std::f32::consts::PI * freq * i as f32 / sample_rate).sin())
            .collect()
    }

    #[test]
    fn test_silence_floor_enforcement() {
        let mut analyzer = SpectrumAnalyzer::new(48000.0, 1024, 0.05);
        let silence = vec![0.0f32; 1024];
        let spectrum = analyzer.analyze(&silence);

        assert_eq!(spectrum.sub_bass, 0.05);
        assert_eq!(spectrum.bass, 0.05);
        assert_eq!(spectrum.mids, 0.05);
        assert_eq!(spectrum.treble, 0.05);
        assert_eq!(spectrum.rms, 0.05);
        assert!(!spectrum.transient);
    }

    #[test]
    fn test_soft_mic_tap_amplification() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // A quiet microphone input of amplitude 0.02 at 100 Hz (a soft tap or voice)
        let tap = generate_sine(sample_rate, 100.0, 0.02, 1024);
        let spectrum = analyzer.analyze(&tap);

        // With AGC and Gamma curve, amplitude 0.02 must be visibly amplified (> 0.40)
        assert!(
            spectrum.bass > 0.40,
            "Expected bass > 0.40 for soft mic tap, got {}",
            spectrum.bass
        );
        assert!(spectrum.bass > spectrum.treble);
    }

    #[test]
    fn test_bass_frequency_detection() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // 100 Hz is in the Bass range (60 - 250 Hz)
        let bass_wave = generate_sine(sample_rate, 100.0, 0.5, 1024);
        let spectrum = analyzer.analyze(&bass_wave);

        assert!(spectrum.bass > spectrum.treble);
        assert!(spectrum.bass > spectrum.mids);
    }

    #[test]
    fn test_treble_frequency_detection() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // 8000 Hz is in the Treble range (4000 - 20000 Hz)
        let treble_wave = generate_sine(sample_rate, 8000.0, 0.5, 1024);
        let spectrum = analyzer.analyze(&treble_wave);

        assert!(spectrum.treble > spectrum.bass);
        assert!(spectrum.treble > spectrum.sub_bass);
    }

    #[test]
    fn test_transient_detection_on_sudden_hit() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // Frame 1: quiet silence
        let silence = vec![0.0f32; 1024];
        let _ = analyzer.analyze(&silence);

        // Frame 2: sudden mic strike / clap
        let hit = generate_sine(sample_rate, 150.0, 0.08, 1024);
        let spectrum = analyzer.analyze(&hit);

        assert!(spectrum.transient, "Expected transient hit to be true");
    }

    #[test]
    fn test_tempo_and_beat_progression() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // Feed periodic 100 Hz bass kicks every ~0.5s (approx 120 BPM)
        // 1 frame = 1024 samples = 0.0213s. 0.5s approx 23 frames.
        let mut beats_detected = 0;
        let mut downbeats_detected = 0;

        for frame_idx in 0..120 {
            let is_kick_frame = frame_idx % 23 == 0;
            let samples = if is_kick_frame {
                generate_sine(sample_rate, 80.0, 0.8, 1024)
            } else {
                generate_sine(sample_rate, 80.0, 0.02, 1024)
            };
            let spec = analyzer.analyze(&samples);
            if spec.beat {
                beats_detected += 1;
            }
            if spec.downbeat {
                downbeats_detected += 1;
            }
        }

        assert!(beats_detected >= 3, "Expected at least 3 beats detected, got {}", beats_detected);
        assert!(downbeats_detected >= 1, "Expected at least 1 downbeat detected, got {}", downbeats_detected);
        assert!(analyzer.estimated_bpm >= 80.0 && analyzer.estimated_bpm <= 160.0);
    }

    #[test]
    fn test_vocal_presence_detection() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // Vocal formant simulation: strong 1200 Hz tone (vocal formant range)
        for _ in 0..15 {
            let vocal_wave = generate_sine(sample_rate, 1200.0, 0.4, 1024);
            let spec = analyzer.analyze(&vocal_wave);
            if spec.is_vocal {
                assert!(spec.vocal_energy > 0.0);
            }
        }

        // At frame 15, vocal hysteresis should be engaged
        let vocal_wave = generate_sine(sample_rate, 1200.0, 0.4, 1024);
        let spec = analyzer.analyze(&vocal_wave);
        assert!(spec.is_vocal, "Expected vocal presence to be detected");
    }

    #[test]
    fn test_silence_gating_suppression() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // Send 25 frames of pure silence (> 0.5s)
        let silence = vec![0.0f32; 1024];
        let mut last_spec = AudioSpectrum::default();
        for _ in 0..25 {
            last_spec = analyzer.analyze(&silence);
        }

        // Silence gate should suppress beats and vocal detection
        assert!(!last_spec.beat);
        assert!(!last_spec.downbeat);
        assert!(!last_spec.is_vocal);
        assert_eq!(last_spec.vocal_energy, 0.0);
    }

    #[test]
    fn test_nan_and_inf_resilience() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // Feed poisoned vector with NaN, +Inf, -Inf
        let mut poisoned = vec![0.1f32; 1024];
        poisoned[10] = f32::NAN;
        poisoned[20] = f32::INFINITY;
        poisoned[30] = f32::NEG_INFINITY;

        let spec = analyzer.analyze(&poisoned);
        assert!(spec.bass.is_finite());
        assert!(spec.sub_bass.is_finite());
        assert!(spec.mids.is_finite());
        assert!(spec.treble.is_finite());
        assert!(spec.rms.is_finite());
        assert!(spec.bpm.is_finite());
        assert!(spec.beat_phase.is_finite());
        assert!(spec.vocal_energy.is_finite());

        // Subsequent normal frame should recover and remain finite
        let normal = generate_sine(sample_rate, 100.0, 0.5, 1024);
        let spec2 = analyzer.analyze(&normal);
        assert!(spec2.bass.is_finite());
        assert!(spec2.rms.is_finite());
        assert!(spec2.bpm.is_finite());
    }

    #[test]
    fn test_metronome_mid_frequency_clicks_with_silence() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // 90 BPM metronome: 0.6667s between clicks -> ~31 frames per beat.
        // Click is a 1600 Hz woodblock/beep with pure silence between clicks (zero bass).
        let frames_per_beat = 31usize;
        let silence = vec![0.0f32; 1024];
        let click = generate_sine(sample_rate, 1600.0, 0.45, 1024);

        let mut beats_detected = 0;
        let mut downbeats_detected = 0;

        for frame_idx in 0..(frames_per_beat * 9) {
            let samples = if frame_idx % frames_per_beat == 0 {
                &click
            } else {
                &silence
            };
            let spec = analyzer.analyze(samples);
            if spec.beat {
                beats_detected += 1;
            }
            if spec.downbeat {
                downbeats_detected += 1;
            }
        }

        assert!(
            beats_detected >= 7,
            "Expected metronome beats >= 7, got {}",
            beats_detected
        );
        assert!(
            downbeats_detected >= 2,
            "Expected metronome downbeats >= 2, got {}",
            downbeats_detected
        );
        assert!(
            (analyzer.estimated_bpm - 90.0).abs() <= 12.0,
            "Expected BPM near 90.0, got {}",
            analyzer.estimated_bpm
        );
    }

    #[test]
    fn test_accented_bar_downbeat_alignment() {
        let sample_rate = 48000.0;
        let mut analyzer = SpectrumAnalyzer::new(sample_rate, 1024, 0.05);

        // 120 BPM (23 frames/beat), but beat 2 (index % 4 == 2) is the accented downbeat
        let frames_per_beat = 23usize;
        let silence = vec![0.0f32; 1024];
        let soft_click = generate_sine(sample_rate, 1200.0, 0.12, 1024);
        let accent_click = generate_sine(sample_rate, 1800.0, 0.85, 1024);

        let mut last_downbeat_beat_mod = None;
        let mut beat_num = 0usize;

        for frame_idx in 0..(frames_per_beat * 16) {
            let is_click = frame_idx % frames_per_beat == 0;
            let samples = if is_click {
                let is_accent = (beat_num % 4) == 2;
                beat_num += 1;
                if is_accent {
                    &accent_click
                } else {
                    &soft_click
                }
            } else {
                &silence
            };
            let spec = analyzer.analyze(samples);
            if is_click && spec.downbeat {
                last_downbeat_beat_mod = Some((beat_num - 1) % 4);
            }
        }

        assert_eq!(
            last_downbeat_beat_mod,
            Some(2),
            "Expected downbeat to align to the accented beat index 2"
        );
    }
}
