# Concept 7: Kinetic Spiderweb & Resonance Harp (Tactile Elastic Lattice)

## 1. Aesthetic Vision
An intricate, mathematically organic **spiderweb and geometric silk membrane** suspended across the screen against a dark, moody architectural void or moonlit canopy. 

The web is composed of hundreds of interconnected elastic silk filaments bearing hundreds of crystalline, spherical **morning dew drops**. Each dew drop functions as an optical prism, refracting background colors, desktop lighting, and casting sharp caustic glints. 

The system operates as a **physical acoustic instrument**: pulling, striking, or vibrating web strands generates true mass-spring physical wave propagation, behaving like a mystical, glowing laser harp.

---

## 2. Event-to-Effect Mapping

```mermaid
graph LR
    subgraph Inputs
        L[Lock Screen] -->|Dynamic Web Weave| W[Elastic Silk Lattice]
        K[Keystroke] -->|String Pluck & Dew Ricochet| W
        BS[Backspace] -->|Tension Mute & Vibration Arrest| W
        FAIL[Auth Failed] -->|Resonant Shatter & Frost Shards| W
        SUCC[Auth Succeeded] -->|Consonant Golden Dissolution| W
        M[Mouse Move] -->|Elastic Pull & Whip Snap| W
        A[Audio Bass/Kick] -->|Anchor Point Acoustic Wave| W
    end
```

### Complete Event Matrix

| Event | Visual & Simulation Reaction | Audio / Haptic Metaphor |
| :--- | :--- | :--- |
| **Lock Screen Entry (`onLock`)** | Fine geometric silk filaments dynamically weave themselves across the screen from anchor points; dew drops condense rapidly on thread intersections. | Delicate high-tension silk stretch, crystal dew condensation chiming. |
| **Deep Idle / Sleep (`onIdle`)** | The web sways gently in ambient drafts; dew drops glimmer softly as moonlight shifts; periodic relaxation waves travel across radial threads. | Ethereal aeolian harp wind hum. |
| **Wake / Touch (`onWake`)** | A single dew drop rolls down the primary structural silk line, striking cross-nodes with sparkling harmonic chimes. | Pure crystal glass ping. |
| **Password Keystroke (`onKeyStroke`)** | **Harp String Pluck & Droplet Fling**: Each keystroke violently plucks a specific silk strand at a distinct pitch and geometric angle. The vibrating strand oscillates visibly with high-frequency wave motion, flinging gleaming dew drops that collide and ricochet off neighboring strands. Rapid typing triggers a breathtaking, polyphonic kinetic symphony of sound and light. | Crisp acoustic harp string pluck, pitch mapped harmonically to keystrokes. |
| **Backspace / Delete (`onBackspace`)** | **Harmonic Dampener (Mute)**: Instantly dampens vibrating strands with an elastic clamp, arresting oscillations with a tactile acoustic thud. | Muted string palm-slap. |
| **Wrong Password (`onAuthFailed`)** | **Resonant Shatter**: A discordant, destructive resonant shockwave shatters the web's structural equilibrium: hundreds of frozen dew crystals shatter into glittering shards; silk strands snap under extreme tension and whip backward before auto-repairing. | Harsh dissonant glass shatter and snapped-string whip crack. |
| **Correct Password (`onAuthSucceeded`)** | **Consonant Golden Dissolution**: The entire web vibrates at a pure, triumphant consonant chord; strands transform into glowing golden threads of light that untether from anchors and sweep gracefully away, revealing the desktop. | Lush resonant cello chord ascending into golden silence. |
| **Mouse Hover & Drag** | Users can click and **drag any silk strand**, stretching it with genuine elastic spring tension. Releasing snaps the strand back with realistic rebound, launching dewdrops on parabolic physics trajectories. | Tactile rubberized string pull and whip snap. |
| **Audio Beat (Kick / Sub-bass)** | Sub-bass pulses travel through screen boundary anchors, setting up visible standing wave nodes (vibration antinodes) along the main radial threads. | Deep acoustic body resonance. |
| **Audio Treble & Mids** | High synthesizer notes and strings make individual spiral threads ring and emit micro-prismatic flashes. | Shimmering glass harmonica vibration. |
| **Microphone Input** | Speaking into the mic vibrates the entire web lattice as if it were the ultra-sensitive physical diaphragm of an acoustic microphone. | Voice-to-membrane acoustic vibration. |

---

## 3. Technical Simulation Architecture

### 1. Analytic Polar Lattice & Traveling Elastic Impulse Waves
The web lattice is rendered in `engine/shaders/harp.frag` as an $O(1)$ analytic polar signed-distance field (20 jittered radial spokes and 32 progressive orb-weaver capture rings) with gravity-consistent catenary sag, multi-octave ambient wind sway, and up to 6 active traveling elastic impulse wave packets (`u_wave0..5`) driven by droplet recoil and impact events.

### 2. Stateful Droplet Physics & Polar Spatial Grid (`80×32`)
`engine/KineticSpiderwebHarp.qml` simulates up to 420 physical dew droplets across radial spokes, capture spirals, and free-falling teardrop trajectories (`u_fall0..15`):
* **Stick-Slip & Branching**: Pinned beads grow via slow diffusive condensation and depin under gravity, wind, or acoustic/pluck vibration; sliding drops route across radial-spiral knots using angle-correlated branching and pool or detach at catenary minima.
* **3D Volume & Momentum Coalescence**: Swept zero-tunneling collision detection merges touching drops conserving 3D volume ($r_{\text{new}} = (r_1^3 + r_2^3)^{1/3}$) and mass-weighted momentum, emitting downward elastic impulse waves.
* **Polar Spatial Grid Packing**: Active on-web drops are packed into an `80×32` RGBA `ImageData` texture (`u_drop_grid`: 20 spokes × 4 slots × 32 rings) for $O(1)$ fragment-shader neighborhood lookups.

### 3. Physical String Harmonic Wave Equation
Plucked silk strands simulate transverse standing-wave harmonics:
$$y(x, t) = \sum_{n=1}^{2} A_n \sin\left(\frac{n\pi x}{L}\right) \sin(\omega_n t + \phi_n)$$
* High-frequency harmonic phases are pre-wrapped in 64-bit JS (`u_harm_phase1`, `u_harm_phase2`) to guarantee drift-free `float32` precision over multi-hour runtimes.

### 4. Dew Drop Optical Prism Shader
Each dewdrop is rendered as a dielectric sphere with Schlick Fresnel rim reflection ($R_0 = 0.02$, exponent $5$), internal caustic crescent dispersion, Blinn-Phong specular highlights, and inverted backdrop refraction with analytical RGB chromatic dispersion.
