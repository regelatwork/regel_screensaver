import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "./engine"

ApplicationWindow {
    id: root
    visible: true
    width: 1360
    height: 768
    title: "Regel Screensaver & Wallpaper - Interactive Developer Harness"
    color: "#05070a"

    readonly property bool hasEngine: typeof engineCore !== "undefined" && engineCore !== null

    // --- State Properties bound to native Rust regel-engine ---
    property real simTime: hasEngine ? engineCore.simTime : 0.0
    property real keystrokeEnergy: hasEngine ? engineCore.keystrokeEnergy : 0.0
    property real shockwaveIntensity: hasEngine ? engineCore.shockwaveIntensity : 0.0
    property real vortexSpeed: hasEngine ? engineCore.vortexSpeed : 1.0
    property real subBass: hasEngine ? engineCore.subBass : 0.08
    property real bass: hasEngine ? engineCore.bass : 0.12
    property real mids: hasEngine ? engineCore.mids : 0.05
    property real treble: hasEngine ? engineCore.treble : 0.05
    property point pointerPos: hasEngine ? engineCore.pointerPos : Qt.point(0.5, 0.5)
    property point pointerVel: hasEngine ? engineCore.pointerVel : Qt.point(0.0, 0.0)
    property point pointerMomentum: hasEngine ? engineCore.pointerMomentum : Qt.point(0.0, 0.0)
    property point ambientDrift: hasEngine ? engineCore.ambientDrift : Qt.point(0.0, 0.0)
    property point beatCenter: hasEngine ? engineCore.beatCenter : Qt.point(0.5, 0.5)
    property point keystrokePos: hasEngine ? engineCore.keystrokePos : Qt.point(0.5, 0.5)
    property point keystrokeDir: hasEngine ? engineCore.keystrokeDir : Qt.point(0.0, 1.0)
    property string sessionState: hasEngine ? engineCore.sessionState : "Active"

    property int selectedConcept: 1
    property bool lockscreenMode: false
    property int wallpaperModeCycle: 0

    // Concept 1 Palettes (Fluid Abyss)
    readonly property var fluidPalettes: [
        { name: "Cyber Neon (Default)",        bg: "#02040a", dye1: "#00d4ff", dye2: "#ff007f", dye3: "#ffaa00" },
        { name: "Bioluminescent Abyssal",      bg: "#01080e", dye1: "#00ffa3", dye2: "#00c8ff", dye3: "#a855f7" },
        { name: "Solar Flare / Magma",         bg: "#0d0402", dye1: "#ff9900", dye2: "#ff2200", dye3: "#ffffff" },
        { name: "Quicksilver Metal",           bg: "#08080a", dye1: "#e2e8f0", dye2: "#94a3b8", dye3: "#38bdf8" },
        { name: "Nordic Aurora",               bg: "#020712", dye1: "#10b981", dye2: "#06b6d4", dye3: "#ec4899" }
    ]

    // Concept 2 Palettes (Living Petri Dish)
    readonly property var petriPalettes: [
        { name: "Deep Sea Abyssal (Cyan/Emerald)",   bg: "#01080e", dye1: "#00d4ff", dye2: "#00ffa3", dye3: "#a855f7" },
        { name: "Bioluminescent Phytoplankton",      bg: "#020d10", dye1: "#00ffa3", dye2: "#ffcc00", dye3: "#00e5ff" },
        { name: "Solar Extremophile (Thermal Vent)", bg: "#0d0402", dye1: "#ff5500", dye2: "#ffcc00", dye3: "#ff0044" },
        { name: "Ethereal Ghost Amoeba",             bg: "#080a0f", dye1: "#e2e8f0", dye2: "#38bdf8", dye3: "#818cf8" },
        { name: "Coral Reef UV Excitation",          bg: "#0a0212", dye1: "#ec4899", dye2: "#a3e635", dye3: "#06b6d4" }
    ]

    // Concept 3 Palettes (The Tranquil Sanctuary - Koi Pond)
    readonly property var koiPalettes: [
        { name: "Spring Sakura (Aqua & Cherry Blossom)",    bg: "#083344", dye1: "#64748b", dye2: "#e0f2fe", dye3: "#f472b6" },
        { name: "Kyoto Moss Garden (Jade & Granite)",       bg: "#052e16", dye1: "#475569", dye2: "#bbf7d0", dye3: "#f59e0b" },
        { name: "Twilight Fireflies (Midnight & Gold)",      bg: "#0f172a", dye1: "#334155", dye2: "#93c5fd", dye3: "#fbbf24" },
        { name: "Autumn Maple (Deep Tea & Fallen Red)",     bg: "#1c1917", dye1: "#57534e", dye2: "#fed7aa", dye3: "#ef4444" },
        { name: "Sumi-e Monochrome (Zen Charcoal & Pearl)", bg: "#09090b", dye1: "#27272a", dye2: "#f4f4f5", dye3: "#e4e4e7" }
    ]

    // Concept 4 Palettes (Cosmic Gravitational Sandbox)
    readonly property var cosmicPalettes: [
        { name: "Sagittarius A* (Supermassive Singularity)", bg: "#0f172a", dye1: "#38bdf8", dye2: "#f97316", dye3: "#a855f7" },
        { name: "M87* (Supergiant Elliptical Shadow)",       bg: "#18181b", dye1: "#fef08a", dye2: "#ea580c", dye3: "#6366f1" },
        { name: "Cygnus X-1 (Stellar Microquasar)",          bg: "#030712", dye1: "#67e8f9", dye2: "#2563eb", dye3: "#ec4899" },
        { name: "Magnetar SGR 1806-20 (Ultra-Magnetic)",     bg: "#042f2e", dye1: "#a7f3d0", dye2: "#059669", dye3: "#f43f5e" },
        { name: "Gargantua (Kerr Extreme Horizon)",          bg: "#09090b", dye1: "#ffffff", dye2: "#eab308", dye3: "#8b5cf6" },
        { name: "Blazar 3C 273 (Relativistic Jet Alignment)", bg: "#1e1b4b", dye1: "#f472b6", dye2: "#fb923c", dye3: "#38bdf8" }
    ]

    // Concept 5 Palettes (Procedural Synthwave Megacity)
    readonly property var cityPalettes: [
        { name: "Neo-Tokyo Outrun (Cyber Cyan & Hot Magenta)", bg: "#180c2e", dye1: "#06b6d4", dye2: "#ec4899", dye3: "#8b5cf6" },
        { name: "Blade Runner 2049 (Amber Smog & Deep Cyan)",  bg: "#1c1917", dye1: "#38bdf8", dye2: "#f59e0b", dye3: "#ea580c" },
        { name: "Matrix Phosphor (Terminal Emerald & Mint)",    bg: "#022c22", dye1: "#34d399", dye2: "#10b981", dye3: "#059669" },
        { name: "Syndicate Blood (Crimson Hazard & Gold)",     bg: "#1a050b", dye1: "#ef4444", dye2: "#facc15", dye3: "#dc2626" },
        { name: "Retrowave Sunset (Electric Purple & Coral)",  bg: "#2e1065", dye1: "#a855f7", dye2: "#fb923c", dye3: "#f43f5e" }
    ]

    // Concept 6 Palettes (Real-Time Ephemeris Biome)
    readonly property var biomePalettes: [
        { name: "Yakushima Ancient Forest (Ghibli Emerald & Gold)", sky: "#0f172a", dye1: "#15803d", dye2: "#fde047", dye3: "#facc15" },
        { name: "Sakura Spring Dawn (Cherry Blossom & Lavender)",   sky: "#1e1b4b", dye1: "#f472b6", dye2: "#fda4af", dye3: "#f43f5e" },
        { name: "Autumn Koyo Harvest (Crimson Maple & Amber)",      sky: "#1c1917", dye1: "#dc2626", dye2: "#f97316", dye3: "#fbbf24" },
        { name: "Alpine Winter Twilight (Cobalt Frost & Snow)",     sky: "#020617", dye1: "#38bdf8", dye2: "#e0f2fe", dye3: "#67e8f9" },
        { name: "Midnight Bioluminescence (Obsidian & Jade)",       sky: "#030712", dye1: "#10b981", dye2: "#a7f3d0", dye3: "#34d399" }
    ]

    // Concept 7 Palettes (Kinetic Spiderweb & Resonance Harp)
    readonly property var harpPalettes: [
        { name: "Moonlit Gossamer (Silver & Diamond Dew)",  bg: "#050814", dye1: "#e2e8f0", dye2: "#67e8f9", dye3: "#38bdf8" },
        { name: "Golden Laser Harp (Amber & Topaz Dew)",    bg: "#0c0a00", dye1: "#fef08a", dye2: "#facc15", dye3: "#f59e0b" },
        { name: "Bioluminescent Abyssal (Emerald & Jade)",  bg: "#022c22", dye1: "#a7f3d0", dye2: "#34d399", dye3: "#10b981" },
        { name: "Electric Synapse (Magenta & Violet)",      bg: "#18021a", dye1: "#f472b6", dye2: "#ec4899", dye3: "#a855f7" },
        { name: "Frost Crystal Web (Ice Blue & Rime)",      bg: "#021220", dye1: "#f0f9ff", dye2: "#bae6fd", dye3: "#7dd3fc" }
    ]

    // Concept 8 Palettes (The Analog Telemetry Console)
    readonly property var consolePalettes: [
        { name: "Vintage Laboratory (Warm Cream)",          bg: "#18191e", dye1: "#f5f0e6", dye2: "#252730", dye3: "#0f2814" },
        { name: "Tektronix Phosphor 1974 (Classic CRT)",    bg: "#14171a", dye1: "#e2e8f0", dye2: "#1e293b", dye3: "#051f0d" },
        { name: "Nagra IV-S (Brushed Aluminium & Dark)",    bg: "#0d0e12", dye1: "#cbd5e1", dye2: "#334155", dye3: "#1e1b4b" },
        { name: "Soviet Cold-War Bunker (Hammered Sage)",   bg: "#1b211d", dye1: "#e8ecd7", dye2: "#2d382e", dye3: "#0f2010" },
        { name: "Cyberpunk Deck (Obsidian & Amber)",        bg: "#0a0a0f", dye1: "#fed7aa", dye2: "#1f1d2b", dye3: "#261304" }
    ]

    // Concept 9 Palettes (The Embossed Glyph Matrix — 13 Procedural Substrates & Medallion Crafts)
    readonly property var glyphPalettes: [
        { name: "Song Celadon & Kintsugi Porcelain (Default)",   bg: "#0a241c", dye1: "#e6f2ec", dye2: "#d4af37", dye3: "#52b788" },
        { name: "Tenmoku Oil-Spot Ceramic",                      bg: "#0e0a0d", dye1: "#2c2220", dye2: "#d6944b", dye3: "#4ea8de" },
        { name: "Carrara Marble & Rose Gold",                    bg: "#2a2124", dye1: "#fdf2e9", dye2: "#e07a5f", dye3: "#f4a261" },
        { name: "Lapislazuli & Pyrite Seals",                    bg: "#0d1b2a", dye1: "#e0e1dd", dye2: "#e5b05c", dye3: "#415a77" },
        { name: "Volcanic Obsidian & Prismatic Foil",            bg: "#090a0e", dye1: "#1c2430", dye2: "#66fcf1", dye3: "#c77dff" },
        { name: "Cybernetic Bismuth Monolith",                   bg: "#14181c", dye1: "#f0f3f5", dye2: "#ffb703", dye3: "#00b4d8" },
        { name: "Hammered Platinum & Starlight Diamond",         bg: "#11141b", dye1: "#f5f8fc", dye2: "#e2e8f0", dye3: "#67e8f9" },
        { name: "Abalone Shell & Fire Opal Nacre",               bg: "#041c1e", dye1: "#1a6b78", dye2: "#2dd4bf", dye3: "#a78bfa" },
        { name: "Tiger-Flame Maple Lutherie",                    bg: "#3b1f0e", dye1: "#f5dca4", dye2: "#d98a36", dye3: "#f6c270" },
        { name: "Burl Walnut & French Polish",                   bg: "#1d100a", dye1: "#6b3822", dye2: "#e2b15b", dye3: "#b87a4b" },
        { name: "Shou Sugi Ban Charred Cedar",                   bg: "#0f0c0b", dye1: "#7a4424", dye2: "#e8b04b", dye3: "#c96d3b" },
        { name: "Workshop Pine & Holo Stickers",                 bg: "#5e472f", dye1: "#c9ad86", dye2: "#d9a05b", dye3: "#8a6d4b" },
        { name: "Weathered Silver Driftwood",                    bg: "#3c3b38", dye1: "#a6a298", dye2: "#9e8c74", dye3: "#7d858c" }
    ]

    property int selectedPalette: 0
    readonly property var currentPalettes: selectedConcept === 9 ? glyphPalettes : (selectedConcept === 8 ? consolePalettes : (selectedConcept === 7 ? harpPalettes : (selectedConcept === 6 ? biomePalettes : (selectedConcept === 5 ? cityPalettes : (selectedConcept === 4 ? cosmicPalettes : (selectedConcept === 3 ? koiPalettes : (selectedConcept === 2 ? petriPalettes : fluidPalettes)))))))
    property color activeBg: currentPalettes[selectedPalette % currentPalettes.length].bg
    property color activeDye1: currentPalettes[selectedPalette % currentPalettes.length].dye1
    property color activeDye2: currentPalettes[selectedPalette % currentPalettes.length].dye2
    property color activeDye3: currentPalettes[selectedPalette % currentPalettes.length].dye3
    property bool petriCircularAperture: true

    // Neural audio rhythm & vocal choreography
    readonly property bool isLiveAudioActive: (typeof liveAudio !== "undefined") && ((typeof radAudioLive !== "undefined" && radAudioLive.checked) || (typeof radAudioMic !== "undefined" && radAudioMic.checked))
    property real bpm: isLiveAudioActive ? liveAudio.bpm : ((typeof sldBpm !== "undefined") ? sldBpm.value : 124.0)
    property bool beat: isLiveAudioActive ? liveAudio.beat : ((typeof chkBeat !== "undefined") ? chkBeat.checked : (root.bass > 0.6))
    property bool downbeat: isLiveAudioActive ? liveAudio.downbeat : ((typeof chkDownbeat !== "undefined") ? chkDownbeat.checked : (root.subBass > 0.7))
    property real beatPhase: isLiveAudioActive ? liveAudio.beatPhase : ((root.simTime * (root.bpm / 60.0)) % 1.0)
    property bool isVocal: isLiveAudioActive ? liveAudio.isVocal : ((typeof chkVocal !== "undefined") ? chkVocal.checked : (root.mids > 0.45))
    property real vocalEnergy: isLiveAudioActive ? liveAudio.vocalEnergy : ((typeof sldVocalEnergy !== "undefined") ? sldVocalEnergy.value : (root.mids * 0.8))
    property bool transientHit: isLiveAudioActive ? (liveAudio.transient || root.shockwaveIntensity > 0.4) : (root.shockwaveIntensity > 0.4)

    function updateAudioParams() {
        if (typeof liveAudio !== "undefined" && typeof liveAudio.setSensitivity === "function") {
            let gain = (typeof sldGain !== "undefined") ? sldGain.value : 4.0
            let gamma = (typeof sldGamma !== "undefined") ? sldGamma.value : 0.45
            let autoGain = (typeof chkAutoGain !== "undefined") ? chkAutoGain.checked : true
            liveAudio.setSensitivity(gain, gamma, autoGain)
        }
    }

    // Simulation Frame Loop (60 Hz) driving Rust EngineCore
    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            if (radAudioBeat.checked && hasEngine) {
                // Synthesize rhythmic beat pulse and forward to Rust engine
                let beatPhase = (root.simTime * 2.0) % 1.0
                let b = (beatPhase < 0.1) ? 0.85 : Math.max(0.08, root.bass * 0.92)
                let sb = (beatPhase < 0.1) ? 0.70 : Math.max(0.05, root.subBass * 0.94)
                engineCore.setAudio(sb, b, 0.05, 0.05, (b + sb) * 0.5, beatPhase < 0.1)
            }

            if (hasEngine) {
                engineCore.tick(0.016)
            }
        }
    }

    // Global Key Steering for Oceanic Currents
    Item {
        anchors.fill: parent
        focus: true

        Keys.onPressed: (event) => {
            let handled = false
            if (event.key === Qt.Key_Up) {
                if (hasEngine) engineCore.steerCurrent(0.0, -0.08)
                handled = true
            } else if (event.key === Qt.Key_Down) {
                if (hasEngine) engineCore.steerCurrent(0.0, 0.08)
                handled = true
            } else if (event.key === Qt.Key_Left) {
                if (hasEngine) engineCore.steerCurrent(-0.08, 0.0)
                handled = true
            } else if (event.key === Qt.Key_Right) {
                if (hasEngine) engineCore.steerCurrent(0.08, 0.0)
                handled = true
            }
            if (handled) {
                event.accepted = true
            }
        }
    }

    // --- Background Simulation Canvas ---
    Item {
        id: canvasArea
        anchors.fill: parent

        // Concept 1: Liquid Neon Abyss GPU Shader Simulation
        LiquidNeonAbyss {
            anchors.fill: parent
            visible: root.selectedConcept === 1
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            keystrokePos: root.keystrokePos
            keystrokeDir: root.keystrokeDir
            beatCenter: root.beatCenter
            ambientDrift: root.ambientDrift
            colorBg: root.activeBg
            colorDye1: root.activeDye1
            colorDye2: root.activeDye2
            colorDye3: root.activeDye3
        }

        // Concept 2: The Living Petri Dish (Lenia & Continuous Artificial Life)
        LivingPetriDish {
            anchors.fill: parent
            visible: root.selectedConcept === 2
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            keystrokePos: root.keystrokePos
            keystrokeDir: root.keystrokeDir
            beatCenter: root.beatCenter
            ambientDrift: root.ambientDrift
            colorBg: root.activeBg
            colorMembrane: root.activeDye1
            colorOrganelle: root.activeDye2
            colorGlow: root.activeDye3
            apertureMode: root.petriCircularAperture ? 1.0 : 0.0
        }

        // Concept 3: The Tranquil Sanctuary (Caustic Koi Pond & Boid Ecosystem)
        TranquilKoiSanctuary {
            anchors.fill: parent
            visible: root.selectedConcept === 3
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            keystrokePos: root.keystrokePos
            keystrokeDir: root.keystrokeDir
            beatCenter: root.beatCenter
            ambientDrift: root.ambientDrift
            colorWater: root.activeBg
            colorPebbles: root.activeDye1
            colorCaustics: root.activeDye2
            colorAccent: root.activeDye3
            waterClarity: 1.0
        }

        // Concept 4: Cosmic Gravitational Sandbox (Black Hole & Relativistic Jets)
        CosmicGravitationalSandbox {
            id: cosmicSandbox
            anchors.fill: parent
            visible: root.selectedConcept === 4
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            keystrokePos: root.keystrokePos
            keystrokeDir: root.keystrokeDir
            beatCenter: root.beatCenter
            ambientDrift: root.ambientDrift
            lensStrength: 1.0
            onHyperspaceJumped: (objName, objIdx) => {
                if (root.selectedConcept === 4) {
                    root.selectedPalette = objIdx % root.currentPalettes.length
                    cmbPalette.currentIndex = root.selectedPalette
                }
            }
        }

        // Concept 5: Procedural Synthwave Megacity (Cyberpunk Skyline & Raymarched Highway)
        SynthwaveMegacity {
            id: citySandbox
            anchors.fill: parent
            visible: root.selectedConcept === 5
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            keystrokePos: root.keystrokePos
            keystrokeDir: root.keystrokeDir
            beatCenter: root.beatCenter
            ambientDrift: root.ambientDrift
            colorSky: root.activeBg
            colorNeon1: root.activeDye1
            colorNeon2: root.activeDye2
            colorGrid: root.activeDye3
            searchlightPower: (typeof sldDroneLight !== "undefined") ? sldDroneLight.value : 1.0
            rainDensity: (typeof chkRain !== "undefined" && chkRain.checked) ? 0.75 : 0.0
            fogDensity: (typeof sldSmog !== "undefined") ? sldSmog.value : 0.85
        }

        // Concept 6: Real-Time Ephemeris Biome (Ghibli Weather Terrarium)
        RealtimeEphemerisBiome {
            id: biomeSandbox
            anchors.fill: parent
            visible: root.selectedConcept === 6
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            keystrokePos: root.keystrokePos
            keystrokeDir: root.keystrokeDir
            beatCenter: root.beatCenter
            ambientDrift: root.ambientDrift
            colorSky: root.activeBg
            colorFoliage: root.activeDye1
            colorSunMoon: root.activeDye2
            colorWisp: root.activeDye3
            syncToSystemClock: (typeof chkClockSync !== "undefined") ? chkClockSync.checked : true
            solarTime: (typeof chkClockSync !== "undefined" && chkClockSync.checked) ? biomeSandbox.solarTime : ((typeof sldSolarTime !== "undefined") ? sldSolarTime.value : 14.5)
            weatherMode: (typeof cmbWeather !== "undefined") ? cmbWeather.currentIndex : 0.0
            lunarPhase: (typeof sldMoonPhase !== "undefined") ? sldMoonPhase.value : 0.5
            fogDensity: (typeof sldValleyFog !== "undefined") ? sldValleyFog.value : 0.5
        }

        // Concept 7: Kinetic Spiderweb & Resonance Harp (Tactile Elastic Lattice)
        KineticSpiderwebHarp {
            id: harpSandbox
            anchors.fill: parent
            visible: root.selectedConcept === 7
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            keystrokePos: root.keystrokePos
            keystrokeDir: root.keystrokeDir
            beatCenter: root.beatCenter
            ambientDrift: root.ambientDrift
            colorVoid: root.activeBg
            colorSilk: root.activeDye1
            colorDew: root.activeDye2
            colorResonance: root.activeDye3
            tension: (typeof sldTension !== "undefined") ? sldTension.value : 1.0
            dewDensity: (typeof sldDewDensity !== "undefined") ? sldDewDensity.value : 0.75
            chromaticDispersion: (typeof sldDispersion !== "undefined") ? sldDispersion.value : 0.85
            condensationRate: (typeof sldCondensation !== "undefined") ? sldCondensation.value : 0.35
            silkFriction: (typeof sldSilkFriction !== "undefined") ? sldSilkFriction.value : 0.65
            vibrationSensitivity: (typeof sldVibSensitivity !== "undefined") ? sldVibSensitivity.value : 0.55
        }

        // Concept 8: The Analog Telemetry Console (Ballistic Galvanometers & Phosphor CRT)
        AnalogTelemetryConsole {
            id: consoleSandbox
            anchors.fill: parent
            visible: root.selectedConcept === 8
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            rms: Math.max(root.bass, Math.max(root.mids, root.treble)) * 0.9
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            colorChassis: root.activeBg
            colorDial: root.activeDye1
            colorBezel: root.activeDye2
            colorScope: root.activeDye3
            colorNeedle: "#d9381e"
            colorAccent: "#38bdf8"
        }

        // Concept 9: The Embossed Glyph Matrix (Bas-Relief & Shifting Materials)
        EmbossedGlyphMatrix {
            id: glyphSandbox
            anchors.fill: parent
            visible: root.selectedConcept === 9
            simTime: root.simTime
            keystrokeEnergy: root.keystrokeEnergy
            shockwaveIntensity: root.shockwaveIntensity
            vortexSpeed: root.vortexSpeed
            bass: root.bass
            mids: root.mids
            treble: root.treble
            bpm: root.bpm
            beat: root.beat
            downbeat: root.downbeat
            beatPhase: root.beatPhase
            isVocal: root.isVocal
            vocalEnergy: root.vocalEnergy
            transientHit: root.transientHit
            pointerPos: root.pointerPos
            pointerVel: root.pointerVel
            scrollSpeed: (typeof sldGlyphScroll !== "undefined") ? sldGlyphScroll.value : 1.2
            embossDepth: (typeof sldGlyphEmboss !== "undefined") ? sldGlyphEmboss.value : 1.0
            glitterDensity: (typeof sldGlyphGlitter !== "undefined") ? sldGlyphGlitter.value : 0.85
            iridescenceStrength: (typeof sldGlyphIrid !== "undefined") ? sldGlyphIrid.value : 1.0
            holoStrength: (typeof sldGlyphHolo !== "undefined") ? sldGlyphHolo.value : 1.0
            glyphSpacing: (typeof sldGlyphSpacing !== "undefined") ? sldGlyphSpacing.value : 1.2
            glyphZoom: (typeof sldGlyphZoom !== "undefined") ? sldGlyphZoom.value : 1.0
            holoMode: (typeof sldGlyphHoloMode !== "undefined") ? sldGlyphHoloMode.value : 1.0
            autoCycleThemes: (typeof chkGlyphAutoCycle !== "undefined") ? chkGlyphAutoCycle.checked : false
            cycleInterval: (typeof sldGlyphCycleInterval !== "undefined") ? sldGlyphCycleInterval.value : 24.0
            paletteIndex: root.selectedPalette
            engineBridge: (typeof engineCore !== "undefined") ? engineCore : null
            colorStone: root.activeBg
            colorPorcelain: root.activeDye1
            colorGold: root.activeDye2
            colorSheen: root.activeDye3
            colorVoid: "#020907"
        }

        // Pointer Reactive Cursor Halo
        Rectangle {
            x: root.pointerPos.x * canvasArea.width - width / 2
            y: root.pointerPos.y * canvasArea.height - height / 2
            width: 38 + root.mids * 40
            height: width
            radius: width / 2
            color: "transparent"
            border.color: root.activeDye1
            border.width: 2
            opacity: 0.8
        }

        // Interactive MouseArea forwarding input directly to Rust engine
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            property real lastX: 0.5
            property real lastY: 0.5

            onPositionChanged: (mouse) => {
                let curX = mouse.x / canvasArea.width
                let curY = mouse.y / canvasArea.height
                let dx = curX - lastX
                let dy = curY - lastY
                lastX = curX
                lastY = curY

                if (hasEngine) {
                    engineCore.pointerMove(curX, curY, dx, dy)
                }
                if (root.selectedConcept === 7 && typeof harpSandbox !== "undefined") {
                    let speed = Math.sqrt(dx * dx + dy * dy)
                    if (speed > 0.008) {
                        harpSandbox.pluck(curX, curY, Math.min(1.0, speed * 25.0))
                    }
                }
            }
            onPressed: (mouse) => {
                let curX = mouse.x / canvasArea.width
                let curY = mouse.y / canvasArea.height
                if (hasEngine) {
                    engineCore.pointerClick(curX, curY, mouse.button)
                }
                if (root.selectedConcept === 7 && typeof harpSandbox !== "undefined") {
                    harpSandbox.pluck(curX, curY, 0.85)
                }
            }
        }
    }

    // --- Floating Developer Control HUD ---
    Rectangle {
        id: hudPanel
        width: 380
        anchors {
            top: parent.top
            right: parent.right
            bottom: parent.bottom
            margins: 16
        }
        color: Qt.rgba(0.07, 0.10, 0.15, 0.94)
        radius: 12
        border.color: Qt.rgba(0.25, 0.35, 0.5, 0.5)
        border.width: 1

        ScrollView {
            anchors.fill: parent
            anchors.margins: 16

            ColumnLayout {
                width: parent.width - 20
                spacing: 12

                Text {
                    text: "Regel Developer HUD"
                    color: "#00d4ff"
                    font.bold: true
                    font.pixelSize: 18
                }

                // Concept Selector
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Concept:"; color: "#94a3b8"; font.bold: true }
                    ComboBox {
                        id: cmbConcept
                        Layout.fillWidth: true
                        model: [
                            "1: Liquid Neon Abyss",
                            "2: The Living Petri Dish (Lenia)",
                            "3: The Tranquil Sanctuary (Koi Pond)",
                            "4: Cosmic Gravitational Sandbox (Black Hole)",
                            "5: Procedural Synthwave Megacity (Cyberpunk Skyline)",
                            "6: Real-Time Ephemeris Biome (Ghibli Weather Terrarium)",
                            "7: Kinetic Spiderweb Harp (Elastic Lattice & Dewdrops)",
                            "8: The Analog Telemetry Console (Ballistic VU & CRT)",
                            "9: The Embossed Glyph Matrix (Bas-Relief & Textures)"
                        ]
                        currentIndex: root.selectedConcept - 1
                        onActivated: (idx) => {
                            root.selectedConcept = idx + 1
                            root.selectedPalette = 0
                            cmbPalette.currentIndex = 0
                        }
                    }
                }

                // Palette Selector
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Palette:"; color: "#94a3b8"; font.bold: true }
                    ComboBox {
                        id: cmbPalette
                        Layout.fillWidth: true
                        model: {
                            let names = []
                            for (let i = 0; i < root.currentPalettes.length; i++) {
                                names.push(root.currentPalettes[i].name)
                            }
                            return names
                        }
                        currentIndex: root.selectedPalette
                        onActivated: (idx) => {
                            root.selectedPalette = idx
                            if (root.selectedConcept === 4 && typeof cosmicSandbox !== "undefined") {
                                cosmicSandbox.setAstronomicalObject(idx)
                            }
                        }
                    }
                }

                // Concept 2 Microscope Slide Aperture Toggle
                RowLayout {
                    Layout.fillWidth: true
                    visible: root.selectedConcept === 2
                    Text { text: "Microscope Slide Aperture:"; color: "#cbd5e1" }
                    Switch {
                        checked: root.petriCircularAperture
                        onToggled: root.petriCircularAperture = checked
                    }
                }

                // Concept 4 Hyperspace Jump & Anti-Ghosting Controls
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    visible: root.selectedConcept === 4

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Hyperspace Navigation:"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            width: lblSec.width + 14
                            height: 20
                            radius: 10
                            color: (typeof cosmicSandbox !== "undefined" && cosmicSandbox.hyperspacePhase > 0.0) ? "#0284c7" : ((typeof cosmicSandbox !== "undefined" && cosmicSandbox.secondsRemaining <= 5) ? "#b91c1c" : "#1e293b")
                            border.color: (typeof cosmicSandbox !== "undefined" && cosmicSandbox.hyperspacePhase > 0.0) ? "#38bdf8" : ((typeof cosmicSandbox !== "undefined" && cosmicSandbox.secondsRemaining <= 5) ? "#f87171" : "#475569")
                            Text {
                                id: lblSec
                                anchors.centerIn: parent
                                text: (typeof cosmicSandbox !== "undefined" && cosmicSandbox.hyperspacePhase > 0.0) ? "WARPING..." : ("Jump in: " + (typeof cosmicSandbox !== "undefined" ? cosmicSandbox.secondsRemaining : 0) + "s")
                                color: "#ffffff"
                                font.bold: true
                                font.pixelSize: 10
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: typeof cosmicSandbox !== "undefined" ? ("Cam Offset: (" + cosmicSandbox.cameraOffset.x.toFixed(2) + ", " + cosmicSandbox.cameraOffset.y.toFixed(2) + ") | Tilt: " + (cosmicSandbox.diskTilt * 180 / Math.PI).toFixed(0) + "°") : ""
                            color: "#94a3b8"
                            font.pixelSize: 10
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Auto Jump (15-60s):"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Switch {
                            checked: typeof cosmicSandbox !== "undefined" ? cosmicSandbox.autoHyperspace : true
                            onToggled: {
                                if (typeof cosmicSandbox !== "undefined") {
                                    cosmicSandbox.autoHyperspace = checked
                                }
                            }
                        }
                    }

                    Button {
                        text: "🚀 Trigger Hyperspace Jump"
                        Layout.fillWidth: true
                        enabled: typeof cosmicSandbox !== "undefined" && cosmicSandbox.hyperspacePhase <= 0.01
                        onClicked: {
                            if (typeof cosmicSandbox !== "undefined") {
                                cosmicSandbox.triggerHyperspace()
                            }
                        }
                    }
                }

                // Concept 5 Synthwave Megacity Controls
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    visible: root.selectedConcept === 5

                    Text { text: "Metropolis Environmental Controls"; color: "#06b6d4"; font.bold: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Drone Searchlight: " + sldDroneLight.value.toFixed(1) + "x"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldDroneLight
                            from: 0.2
                            to: 3.0
                            value: 1.2
                            stepSize: 0.1
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Cyber Smog / Fog: " + sldSmog.value.toFixed(2); color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldSmog
                            from: 0.1
                            to: 1.5
                            value: 0.85
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Volumetric Rain & Lens Condensation:"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Switch {
                            id: chkRain
                            checked: true
                        }
                    }
                }

                // Concept 6 Real-Time Ephemeris Biome Controls
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    visible: root.selectedConcept === 6

                    Text { text: "Ephemeris & Terrarium Ingestion"; color: "#10b981"; font.bold: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Follow Local System Clock:"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Switch {
                            id: chkClockSync
                            checked: true
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        enabled: !chkClockSync.checked
                        opacity: chkClockSync.checked ? 0.5 : 1.0
                        Text {
                            text: "Solar Hour: " + (typeof sldSolarTime !== "undefined" ? sldSolarTime.value.toFixed(1) : "12.0") + "h"
                            color: "#cbd5e1"
                        }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldSolarTime
                            from: 0.0
                            to: 24.0
                            value: 14.5
                            stepSize: 0.5
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Weather:"; color: "#cbd5e1" }
                        ComboBox {
                            id: cmbWeather
                            Layout.fillWidth: true
                            model: ["0: Clear Golden Sky", "1: Spring Rain", "2: Alpine Snowfall", "3: Valley Mist"]
                            currentIndex: 0
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Lunar Phase: " + (sldMoonPhase.value === 0.0 || sldMoonPhase.value === 1.0 ? "New" : (sldMoonPhase.value === 0.5 ? "Full" : (sldMoonPhase.value < 0.5 ? "Waxing" : "Waning")))
                            color: "#cbd5e1"
                        }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldMoonPhase
                            from: 0.0
                            to: 1.0
                            value: 0.5
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Valley Fog / Mist: " + sldValleyFog.value.toFixed(2); color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldValleyFog
                            from: 0.0
                            to: 1.2
                            value: 0.5
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }
                }

                // Concept 7 Kinetic Spiderweb & Resonance Harp Controls
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    visible: root.selectedConcept === 7

                    Text { text: "Kinetic Silk Lattice & Acoustic Harp"; color: "#38bdf8"; font.bold: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Silk Tension: " + sldTension.value.toFixed(2) + "x"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldTension
                            from: 0.5
                            to: 2.0
                            value: 1.0
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Morning Dew Density: " + (sldDewDensity.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldDewDensity
                            from: 0.0
                            to: 1.0
                            value: 0.75
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Prismatic Dispersion: " + sldDispersion.value.toFixed(2); color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldDispersion
                            from: 0.0
                            to: 1.0
                            value: 0.85
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Condensation Rate: " + (sldCondensation.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldCondensation
                            from: 0.0
                            to: 1.0
                            value: 0.35
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Silk Friction: " + (sldSilkFriction.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldSilkFriction
                            from: 0.1
                            to: 1.0
                            value: 0.65
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Vibration Sensitivity: " + (sldVibSensitivity.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldVibSensitivity
                            from: 0.0
                            to: 1.0
                            value: 0.55
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Button {
                            text: "🎵 Pluck Radial Strand"
                            Layout.fillWidth: true
                            onClicked: {
                                if (typeof harpSandbox !== "undefined") {
                                    harpSandbox.pluck(0.5 + (Math.random() * 0.4 - 0.2), 0.5 + (Math.random() * 0.4 - 0.2), 1.0)
                                }
                            }
                        }
                    }
                }

                // Concept 8 Parameters (The Analog Telemetry Console)
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: root.selectedConcept === 8
                    spacing: 8

                    Text { text: "Concept 8 Parameters (Analog Console)"; color: "#38bdf8"; font.bold: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "BPM Readout: " + sldBpm.value.toFixed(0); color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldBpm
                            from: 60
                            to: 200
                            value: 124
                            stepSize: 1
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Vocal Energy: " + (sldVocalEnergy.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldVocalEnergy
                            from: 0.0
                            to: 1.0
                            value: 0.65
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: chkBeat
                            text: "Simulate Beat"
                            checked: true
                        }
                        CheckBox {
                            id: chkDownbeat
                            text: "Downbeat (Bar)"
                            checked: false
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: chkVocal
                            text: "Singing Vocal Active"
                            checked: true
                        }
                    }
                }

                // Concept 9 Parameters (The Embossed Glyph Matrix)
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: root.selectedConcept === 9
                    spacing: 8

                    Text { text: "Concept 9 Parameters (Embossed Glyph Matrix)"; color: "#38bdf8"; font.bold: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Scroll Speed (4×): " + sldGlyphScroll.value.toFixed(2); color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphScroll
                            from: 0.1
                            to: 8.0
                            value: 1.2
                            stepSize: 0.1
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Emboss Depth: " + sldGlyphEmboss.value.toFixed(1); color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphEmboss
                            from: 0.2
                            to: 2.5
                            value: 1.0
                            stepSize: 0.1
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Glitter Density: " + (sldGlyphGlitter.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphGlitter
                            from: 0.0
                            to: 2.0
                            value: 0.85
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Thin-Film Sheen: " + (sldGlyphIrid.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphIrid
                            from: 0.0
                            to: 2.0
                            value: 1.0
                            stepSize: 0.1
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Holo Sticker CD-Diffraction: " + (sldGlyphHolo.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphHolo
                            from: 0.0
                            to: 2.0
                            value: 1.0
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Hologram Sticker Density: " + (sldGlyphHoloMode.value * 100).toFixed(0) + "%"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphHoloMode
                            from: 0.0
                            to: 1.0
                            value: 1.0
                            stepSize: 0.05
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Glyph Spacing: " + sldGlyphSpacing.value.toFixed(2); color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphSpacing
                            from: 0.6
                            to: 2.5
                            value: 1.2
                            stepSize: 0.1
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Field Zoom Scale: " + sldGlyphZoom.value.toFixed(2) + "×"; color: "#cbd5e1" }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphZoom
                            from: 0.4
                            to: 2.5
                            value: 1.0
                            stepSize: 0.1
                            Layout.preferredWidth: 140
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        CheckBox {
                            id: chkGlyphAutoCycle
                            text: "Auto-Cycle Themes"
                            checked: true
                            contentItem: Text { text: chkGlyphAutoCycle.text; color: "#cbd5e1"; leftPadding: 24 }
                        }
                        Item { Layout.fillWidth: true }
                        Slider {
                            id: sldGlyphCycleInterval
                            visible: chkGlyphAutoCycle.checked
                            from: 5.0
                            to: 60.0
                            value: 24.0
                            stepSize: 1.0
                            Layout.preferredWidth: 110
                        }
                    }
                }

                // Mode Toggle
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: root.lockscreenMode ? "Lockscreen (Secure Random):" : "Wallpaper Mode:"; color: "#cbd5e1" }
                    Switch {
                        checked: root.lockscreenMode
                        onToggled: {
                            root.lockscreenMode = checked
                            if (hasEngine) engineCore.setLockscreenMode(checked)
                        }
                    }
                }

                // Wallpaper Cycling Mode Selector
                RowLayout {
                    Layout.fillWidth: true
                    visible: !root.lockscreenMode
                    Text { text: "Typing Mapping:"; color: "#94a3b8" }
                    ComboBox {
                        Layout.fillWidth: true
                        model: [
                            "0: Keyboard Layout Spatial",
                            "1: Phyllotaxis Golden Spiral",
                            "2: Character Hash Angle"
                        ]
                        currentIndex: root.wallpaperModeCycle
                        onActivated: (idx) => {
                            root.wallpaperModeCycle = idx
                            if (hasEngine) engineCore.setWallpaperCycleMode(idx)
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#1e293b" }

                // Keystroke & Password Simulation
                Text { text: "Interactive Keystroke Input"; color: "#f8fafc"; font.bold: true }

                TextField {
                    id: txtPasswordSim
                    Layout.fillWidth: true
                    placeholderText: "Type letters here (pushes fluid/nutrients)..."
                    echoMode: root.lockscreenMode ? TextInput.Password : TextInput.Normal
                    color: "#ffffff"
                    background: Rectangle { color: "#0f172a"; radius: 6; border.color: "#334155" }
                    onTextEdited: {
                        let text = txtPasswordSim.text
                        if (text.length > 0 && hasEngine) {
                            engineCore.triggerKeystroke(text.charAt(text.length - 1))
                        }
                    }
                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) {
                            if (hasEngine) engineCore.triggerBackspace()
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Button {
                        text: "Simulate Fail"
                        Layout.fillWidth: true
                        onClicked: {
                            if (hasEngine) engineCore.triggerAuthFail()
                            txtPasswordSim.text = ""
                        }
                    }
                    Button {
                        text: "Simulate Success"
                        Layout.fillWidth: true
                        onClicked: {
                            if (hasEngine) engineCore.triggerAuthSuccess()
                            txtPasswordSim.text = ""
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#1e293b" }

                // Audio Source Controls
                Text { text: "Audio Sources (PipeWire / FFT)"; color: "#f8fafc"; font.bold: true }

                ButtonGroup { id: audioSourceGroup }

                RadioButton {
                    id: radAudioBeat
                    text: "Simulated Beat Generator"
                    checked: true
                    ButtonGroup.group: audioSourceGroup
                    onToggled: if (checked && typeof liveAudio !== "undefined") liveAudio.stop()
                }

                RadioButton {
                    id: radAudioLive
                    text: "System Audio (Desktop Output)"
                    ButtonGroup.group: audioSourceGroup
                    onToggled: {
                        if (checked && typeof liveAudio !== "undefined") {
                            liveAudio.setSource("monitor")
                        }
                    }
                }

                RadioButton {
                    id: radAudioMic
                    text: "Microphone Input (Voice/Claps)"
                    ButtonGroup.group: audioSourceGroup
                    onToggled: {
                        if (checked && typeof liveAudio !== "undefined") {
                            liveAudio.setSource("mic")
                        }
                    }
                }

                // Automatic Gain Control (AGC) & Sensitivity Controls
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    CheckBox {
                        id: chkAutoGain
                        text: "Auto-Gain Control (AGC)"
                        checked: true
                        onToggled: root.updateAudioParams()
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Gain: " + sldGain.value.toFixed(1) + "x"; color: "#94a3b8"; Layout.preferredWidth: 80 }
                        Slider {
                            id: sldGain
                            from: 1.0
                            to: 10.0
                            value: 4.0
                            stepSize: 0.5
                            Layout.fillWidth: true
                            onMoved: root.updateAudioParams()
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Gamma: " + sldGamma.value.toFixed(2); color: "#94a3b8"; Layout.preferredWidth: 80 }
                        Slider {
                            id: sldGamma
                            from: 0.25
                            to: 1.00
                            value: 0.45
                            stepSize: 0.05
                            Layout.fillWidth: true
                            onMoved: root.updateAudioParams()
                        }
                    }
                }

                // Real-Time Audio Level Meters
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text { text: "Live Audio Spectrum"; color: "#94a3b8"; font.pixelSize: 11; font.bold: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "BASS"; color: "#38bdf8"; font.pixelSize: 10; Layout.preferredWidth: 38 }
                        Rectangle {
                            Layout.fillWidth: true
                            height: 8
                            color: "#0f172a"
                            radius: 4
                            Rectangle {
                                width: parent.width * Math.min(1.0, root.bass)
                                height: parent.height
                                radius: 4
                                color: root.bass > 0.75 ? "#ff0055" : (root.bass > 0.4 ? "#00ffaa" : "#00d4ff")
                            }
                        }
                        Text { text: (root.bass * 100).toFixed(0) + "%"; color: "#64748b"; font.pixelSize: 10; Layout.preferredWidth: 32 }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "MIDS"; color: "#a855f7"; font.pixelSize: 10; Layout.preferredWidth: 38 }
                        Rectangle {
                            Layout.fillWidth: true
                            height: 8
                            color: "#0f172a"
                            radius: 4
                            Rectangle {
                                width: parent.width * Math.min(1.0, root.mids)
                                height: parent.height
                                radius: 4
                                color: root.mids > 0.75 ? "#ff0055" : (root.mids > 0.4 ? "#a855f7" : "#818cf8")
                            }
                        }
                        Text { text: (root.mids * 100).toFixed(0) + "%"; color: "#64748b"; font.pixelSize: 10; Layout.preferredWidth: 32 }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "TREB"; color: "#f59e0b"; font.pixelSize: 10; Layout.preferredWidth: 38 }
                        Rectangle {
                            Layout.fillWidth: true
                            height: 8
                            color: "#0f172a"
                            radius: 4
                            Rectangle {
                                width: parent.width * Math.min(1.0, root.treble)
                                height: parent.height
                                radius: 4
                                color: root.treble > 0.75 ? "#ff0055" : (root.treble > 0.4 ? "#f59e0b" : "#fbbf24")
                            }
                        }
                        Text { text: (root.treble * 100).toFixed(0) + "%"; color: "#64748b"; font.pixelSize: 10; Layout.preferredWidth: 32 }
                    }
                }

                CheckBox {
                    id: chkWanderBeat
                    text: "Auto-Wander Beat Center"
                    checked: true
                    onToggled: {
                        if (hasEngine) engineCore.setWanderBeat(checked)
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#1e293b" }

                // Ambient Drift & Arrow Steering
                Text { text: "Current Steering (Use Arrow Keys)"; color: "#f8fafc"; font.bold: true }
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Drift: (" + root.ambientDrift.x.toFixed(2) + ", " + root.ambientDrift.y.toFixed(2) + ")"
                        color: "#00d4ff"
                        font.pixelSize: 12
                    }
                    Button {
                        text: "Reset Drift"
                        onClicked: {
                            if (hasEngine) engineCore.resetDrift()
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#1e293b" }

                // Live Metrics
                Text { text: "Telemetry & Performance"; color: "#f8fafc"; font.bold: true }
                Text { text: "Keystroke Energy: " + root.keystrokeEnergy.toFixed(3); color: "#e2e8f0"; font.pixelSize: 11 }
                Text { text: "Fluid Momentum: (" + root.pointerMomentum.x.toFixed(3) + ", " + root.pointerMomentum.y.toFixed(3) + ")"; color: "#e2e8f0"; font.pixelSize: 11 }
                Text { text: "Beat Center: (" + root.beatCenter.x.toFixed(2) + ", " + root.beatCenter.y.toFixed(2) + ")"; color: "#e2e8f0"; font.pixelSize: 11 }
                Text { text: "Sim Time: " + root.simTime.toFixed(1) + "s"; color: "#e2e8f0"; font.pixelSize: 11 }
                Text { text: "Session State: " + root.sessionState; color: "#e2e8f0"; font.pixelSize: 11 }
            }
        }
    }
}
