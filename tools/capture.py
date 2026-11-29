#!/usr/bin/python3
"""
Regel Headless Capture Engine & Visualizer Benchmarker
Renders authentic, pixel-perfect frames and animations directly from
Qt 6 RHI hardware shaders and Plasma widgets without requiring an active graphical desktop.
"""

import sys
import os
import shutil
import subprocess
import math
import argparse
import time

# Ensure system Python packages (PyQt6, PIL) are discoverable
for p in ["/usr/lib/python3/dist-packages", "/usr/local/lib/python3/dist-packages"]:
    if p not in sys.path and os.path.isdir(p):
        sys.path.insert(0, p)

def ensure_display():
    """Ensures a valid X11, Wayland, or Qt offscreen platform exists."""
    os.environ["QML_XHR_ALLOW_FILE_READ"] = "1"
    os.environ["PULSE_SERVER"] = "/dev/null"
    os.environ["CANBERRA_DRIVER"] = "null"
    os.environ["XDG_CONFIG_HOME"] = "/tmp/regel_config"
    os.environ["XDG_DATA_HOME"] = "/tmp/regel_data"
    os.environ["XDG_CACHE_HOME"] = "/tmp/regel_cache"
    os.makedirs("/tmp/regel_config", exist_ok=True)
    os.makedirs("/tmp/regel_data", exist_ok=True)
    os.makedirs("/tmp/regel_cache", exist_ok=True)

    if "WAYLAND_DISPLAY" not in os.environ and "DISPLAY" not in os.environ:
        os.environ["QT_QPA_PLATFORM"] = "offscreen"

ensure_display()

from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQuick import QQuickView
from PyQt6.QtCore import QUrl, QTimer, QEventLoop
from PIL import Image, ImageDraw

WORKSPACE_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
ENGINE_DIR = os.path.join(WORKSPACE_DIR, "engine")
PLASMOID_DIR = os.path.join(WORKSPACE_DIR, "plasmoid", "contents", "ui")

CONCEPTS = {
    1: {
        "name": "liquid_abyss",
        "title": "Liquid Neon Abyss",
        "snippet": """LiquidNeonAbyss {
            anchors.fill: parent
            simTime: parent.simTime
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            colorBg: "#050811"
            colorDye1: "#00ffd5"
            colorDye2: "#ff007f"
            colorDye3: "#7a5cff"
        }"""
    },
    2: {
        "name": "petri_dish",
        "title": "The Living Petri Dish",
        "snippet": """LivingPetriDish {
            anchors.fill: parent
            simTime: parent.simTime
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            apertureMode: 0.0
            colorBg: "#02040a"
            colorMembrane: "#00e5ff"
            colorOrganelle: "#ff0077"
            colorGlow: "#00ffaa"
        }"""
    },
    3: {
        "name": "koi_sanctuary",
        "title": "The Tranquil Sanctuary",
        "snippet": """TranquilKoiSanctuary {
            anchors.fill: parent
            simTime: parent.simTime
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            waterClarity: 1.2
            colorWater: "#0b233a"
            colorPebbles: "#050d18"
            colorCaustics: "#44ddff"
            colorAccent: "#ff5522"
        }"""
    },
    4: {
        "name": "cosmic_sandbox",
        "title": "Cosmic Gravitational Sandbox",
        "snippet": """CosmicGravitationalSandbox {
            anchors.fill: parent
            simTime: parent.simTime
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            lensStrength: 1.2
            autoHyperspace: false
            colorCore: "#38bdf8"
            colorDisk: "#f97316"
            colorJets: "#a855f7"
            colorNebula: "#0f172a"
        }"""
    },
    5: {
        "name": "synthwave_megacity",
        "title": "Procedural Synthwave Megacity",
        "snippet": """Palettes { id: cityPalettesRef }
        SynthwaveMegacity {
            anchors.fill: parent
            simTime: parent.simTime
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            rainDensity: 0.65
            fogDensity: 0.80
            colorSky: cityPalettesRef.cityPalettes[parent.paletteIdx % cityPalettesRef.cityPalettes.length].sky
            colorNeon1: cityPalettesRef.cityPalettes[parent.paletteIdx % cityPalettesRef.cityPalettes.length].neon1
            colorNeon2: cityPalettesRef.cityPalettes[parent.paletteIdx % cityPalettesRef.cityPalettes.length].neon2
            colorGrid: cityPalettesRef.cityPalettes[parent.paletteIdx % cityPalettesRef.cityPalettes.length].grid
        }"""
    },
    6: {
        "name": "ephemeris_biome",
        "title": "Real-Time Ephemeris Biome",
        "snippet": """Palettes { id: biomePalettesRef }
        RealtimeEphemerisBiome {
            anchors.fill: parent
            simTime: parent.simTime
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            weatherMode: 0.0
            syncToSystemClock: false
            colorSky: biomePalettesRef.biomePalettes[parent.paletteIdx % biomePalettesRef.biomePalettes.length].sky
            colorFoliage: biomePalettesRef.biomePalettes[parent.paletteIdx % biomePalettesRef.biomePalettes.length].foliage
            colorSunMoon: biomePalettesRef.biomePalettes[parent.paletteIdx % biomePalettesRef.biomePalettes.length].sunMoon
            colorWisp: biomePalettesRef.biomePalettes[parent.paletteIdx % biomePalettesRef.biomePalettes.length].wisp
        }"""
    },
    7: {
        "name": "resonance_harp",
        "title": "Kinetic Spiderweb & Resonance Harp",
        "snippet": """Palettes { id: harpPalettesRef }
        KineticSpiderwebHarp {
            anchors.fill: parent
            simTime: parent.simTime
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            dewDensity: 0.78
            tension: 1.0
            colorSilk: harpPalettesRef.harpPalettes[parent.paletteIdx % harpPalettesRef.harpPalettes.length].silk
            colorDew: harpPalettesRef.harpPalettes[parent.paletteIdx % harpPalettesRef.harpPalettes.length].dew
            colorResonance: harpPalettesRef.harpPalettes[parent.paletteIdx % harpPalettesRef.harpPalettes.length].resonance
            colorVoid: harpPalettesRef.harpPalettes[parent.paletteIdx % harpPalettesRef.harpPalettes.length].voidColor
        }"""
    },
    8: {
        "name": "analog_console",
        "title": "The Analog Telemetry Console",
        "snippet": """AnalogTelemetryConsole {
            anchors.fill: parent
            simTime: parent.simTime
            subBass: parent.subBass
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            rms: parent.rms
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            colorChassis: "#18191e"
            colorDial: "#f5f0e6"
            colorBezel: "#252730"
            colorScope: "#0f2814"
            colorNeedle: "#d9381e"
            colorAccent: "#38bdf8"
        }"""
    },
    9: {
        "name": "glyph_matrix",
        "title": "The Embossed Glyph Matrix",
        "snippet": """EmbossedGlyphMatrix {
            anchors.fill: parent
            simTime: parent.simTime
            bass: parent.bass
            mids: parent.mids
            treble: parent.treble
            bpm: parent.bpm
            beat: parent.beat
            downbeat: parent.downbeat
            beatPhase: parent.beatPhase
            isVocal: parent.isVocal
            vocalEnergy: parent.vocalEnergy
            transientHit: parent.transientHit
            pointerPos: Qt.point(0.5, 0.5)
            pointerVel: Qt.point(0.0, 0.0)
            scrollSpeed: 0.6
            embossDepth: 1.0
            autoCycleThemes: false
            cycleInterval: 0.01
            paletteIndex: parent.paletteIdx
        }"""
    },
}

def qimage_to_pil(qimg):
    """Converts a Qt QImage to a PIL Image."""
    qimg = qimg.convertToFormat(qimg.Format.Format_RGBA8888)
    w, h = qimg.width(), qimg.height()
    ptr = qimg.bits()
    ptr.setsize(h * w * 4)
    return Image.frombuffer("RGBA", (w, h), bytes(ptr), "raw", "RGBA", 0, 1)

class CaptureEngine:
    def __init__(self):
        self.app = QGuiApplication.instance() or QGuiApplication(["regel_capture"])
        self.view = QQuickView()
        self.view.setResizeMode(QQuickView.ResizeMode.SizeRootObjectToView)

    def wait(self, ms):
        loop = QEventLoop()
        QTimer.singleShot(ms, loop.quit)
        loop.exec()

    def grab_current_frame(self):
        qimg = self.view.grabWindow()
        if qimg.isNull():
            return None
        return qimage_to_pil(qimg)

    def capture_still(self, target="concept", concept_id=1, width=1280, height=720, warmup=3.0,
                      bass=0.7, mids=0.5, treble=0.6, palette_idx=0):
        self.view.setSource(QUrl())
        self.view.engine().clearComponentCache()
        self.view.resize(width, height)
        qml_path = self.build_qml(target, concept_id, width, height, warmup, bass, mids, treble, palette_idx)
        self.view.setSource(QUrl.fromLocalFile(qml_path))
        self.view.show()
        # Warmup delay for GPU RHI pipeline & physics convergence
        self.wait(int(warmup * 1000) if warmup < 1.0 else 750)
        img = self.grab_current_frame()
        return img

    def capture_animation(self, target="concept", concept_id=1, width=720, height=405,
                          duration=2.0, fps=30, warmup=2.5, audio_sim="beat"):
        self.view.resize(width, height)
        qml_path = self.build_qml(target, concept_id, width, height, warmup, 0.5, 0.4, 0.5)
        self.view.setSource(QUrl.fromLocalFile(qml_path))
        self.view.show()
        self.wait(300)

        root = self.view.rootObject()
        total_frames = max(1, int(round(duration * fps)))
        frames = []

        for f in range(total_frames):
            t = f / total_frames
            cur_sim = warmup + t * duration
            # Audio simulation curve
            if audio_sim == "none":
                b, m, tr = 0.0, 0.0, 0.0
            else:
                phase = t * 2 * math.pi
                b = max(0.12, min(1.0, 0.55 + 0.42 * math.sin(phase * 2)))
                m = max(0.12, min(1.0, 0.45 + 0.35 * math.cos(phase * 3)))
                tr = max(0.12, min(1.0, 0.5 + 0.35 * math.sin(phase * 4)))

            if root:
                root.setProperty("simTime", cur_sim)
                root.setProperty("subBass", min(1.0, b * 1.05))
                root.setProperty("bass", b)
                root.setProperty("mids", m)
                root.setProperty("treble", tr)
                root.setProperty("rms", max(b, m, tr) * 0.85)
                root.setProperty("beatPhase", (cur_sim * 2.0) % 1.0)
                root.setProperty("beat", False if audio_sim == "none" else (((cur_sim * 2.0) % 1.0) < 0.15))
                root.setProperty("downbeat", False if audio_sim == "none" else (((cur_sim * 0.5) % 1.0) < 0.15))
                root.setProperty("vocalEnergy", 0.0 if audio_sim == "none" else m * 0.9)
                root.setProperty("isVocal", False if audio_sim == "none" else (m > 0.4))
                root.setProperty("transientHit", False if audio_sim == "none" else (b > 0.8))

            self.wait(int(1000 / fps))
            frame_img = self.grab_current_frame()
            if frame_img:
                frames.append(frame_img)
            pct = int(((f + 1) / total_frames) * 100)
            sys.stdout.write(f"\rRecording frames: {f + 1}/{total_frames} ({pct}%)")
            sys.stdout.flush()

        print("")
        return frames

    def build_qml(self, target, concept_id, width, height, sim_time, bass, mids, treble, palette_idx=0):
        path = f"/tmp/RegelCap_{os.getpid()}_{target}_{concept_id}_{palette_idx}.qml"
        if target == "concept":
            conf = CONCEPTS.get(concept_id, CONCEPTS[1])
            qml = f"""import QtQuick
import "file://{ENGINE_DIR}"

Item {{
    width: {width}
    height: {height}
    property int paletteIdx: {palette_idx}
    property real simTime: {sim_time}
    property real subBass: {bass}
    property real bass: {bass}
    property real mids: {mids}
    property real treble: {treble}
    property real rms: {max(bass, mids, treble) * 0.9}
    property real bpm: 124.0
    property bool beat: true
    property bool downbeat: true
    property real beatPhase: 0.5
    property bool isVocal: true
    property real vocalEnergy: 0.65
    property bool transientHit: false

    Rectangle {{
        anchors.fill: parent
        color: "#050811"
    }}

    {conf['snippet']}
}}
"""
        elif target == "widget-desktop":
            qml = f"""import QtQuick
import org.kde.plasma.core as PlasmaCore
import "file://{PLASMOID_DIR}"
import "file://{ENGINE_DIR}"

Item {{
    width: {width}
    height: {height}

    Item {{
        id: mockPlasmoid
        property int activeConcept: {concept_id}
        property real simTime: {sim_time}
        property real subBass: {bass * 1.05}
        property real bass: {bass}
        property real mids: {mids}
        property real treble: {treble}
        property real rms: {max(bass, mids, treble) * 0.9}
        property real bpm: 124.0
        property bool beat: true
        property bool downbeat: true
        property real beatPhase: 0.5
        property bool isVocal: true
        property real vocalEnergy: 0.65
        property bool transientHit: false
        property real globalVortexSpeed: 0.8
        property bool isAudioLive: true
        property var conceptNames: [
            "1. Liquid Neon Abyss",
            "2. The Living Petri Dish",
            "3. The Tranquil Sanctuary",
            "4. Cosmic Gravitational Sandbox",
            "5. Procedural Synthwave Megacity",
            "6. Real-Time Ephemeris Biome",
            "7. Kinetic Spiderweb & Resonance Harp",
            "8. The Analog Telemetry Console",
            "9. The Embossed Glyph Matrix"
        ]
        Palettes {{ id: palettes }}
        property var currentFluidPalette: palettes.fluidPalettes[0]
        property var currentPetriPalette: palettes.petriPalettes[0]
        property bool petriAperture: false
        property var currentKoiPalette: palettes.koiPalettes[0]
        property real koiWaterClarity: 1.0
        property var currentCosmicPalette: palettes.cosmicPalettes[0]
        property real cosmicLensStrength: 1.0
        property bool cosmicAutoCycle: true
        property var currentCityPalette: palettes.cityPalettes[0]
        property real cityRainDensity: 0.65
        property real cityFogDensity: 0.85
        property var currentBiomePalette: palettes.biomePalettes[0]
        property real biomeWeatherMode: 0
        property bool biomeSyncClock: true
        property var currentHarpPalette: palettes.harpPalettes[0]
        property real harpDewDensity: 0.75
        property real harpTension: 1.0
        property real harpCondensationRate: 0.35
        property real harpSilkFriction: 0.65
        property real harpVibrationSensitivity: 0.55
        property real harpChromaticDispersion: 0.85
        property int harpBackdropMode: 1
        property int harpBackdropPreset: 0
        property string harpBackdropUrl: ""
        property real harpBackdropDim: 0.58
        property int harpBackdropConcept: 6
        property var currentConsolePalette: palettes.consolePalettes[0]
        property var currentGlyphPalette: palettes.glyphPalettes[0]
        property real glyphScrollSpeed: 1.2
        property real glyphEmbossDepth: 1.0
        property real glyphHoloStrength: 1.0
        property bool glyphAutoCycleThemes: true
        property real glyphCycleInterval: 24.0
        property int glyphTextSourceMode: 0
        property string glyphTextCommand: "/usr/games/fortune -s"
        property string glyphCustomText: "The moving finger writes; and, having writ, moves on."
        property int concept9PaletteIdx: 0
        function cycleConcept(d) {{}}
    }}

    FullRepresentation {{
        anchors.fill: parent
        plasmoidItem: mockPlasmoid
    }}
}}
"""
        elif target == "widget-panel":
            qml = f"""import QtQuick
import "file://{PLASMOID_DIR}"
import "file://{ENGINE_DIR}"

Item {{
    width: {width}
    height: {height}

    Rectangle {{
        anchors.fill: parent
        color: "#141720"
    }}

    CompactRepresentation {{
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height) * 0.9
        height: width
        plasmoidItem: QtObject {{
            property bool expanded: false
        }}
        bass: {bass}
        mids: {mids}
        treble: {treble}
        isAudioLive: true
    }}
}}
"""
        with open(path, "w") as f:
            f.write(qml)
        return path

def save_image_file(pil_img, output_path):
    os.makedirs(os.path.dirname(os.path.abspath(output_path)), exist_ok=True)
    if output_path.lower().endswith((".jpg", ".jpeg")) and pil_img.mode in ("RGBA", "LA", "P"):
        pil_img = pil_img.convert("RGB")
    pil_img.save(output_path, quality=92 if output_path.lower().endswith((".jpg", ".jpeg")) else None)
    size_kb = os.path.getsize(output_path) // 1024
    print(f"Saved authentic capture -> {output_path} ({size_kb} KB)")

def save_animation_file(frames, output_path, fps=30):
    os.makedirs(os.path.dirname(os.path.abspath(output_path)), exist_ok=True)
    if output_path.endswith(".mp4"):
        import tempfile
        print(f"Encoding MP4 video via ffmpeg -> {output_path}...")
        with tempfile.TemporaryDirectory() as tmpdir:
            for i, frame in enumerate(frames):
                frame.save(os.path.join(tmpdir, f"frame_{i:04d}.png"))
            cmd = [
                "ffmpeg", "-y", "-framerate", str(fps),
                "-i", os.path.join(tmpdir, "frame_%04d.png"),
                "-c:v", "libx264", "-pix_fmt", "yuv420p",
                "-crf", "18", output_path
            ]
            subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    else:
        if not output_path.endswith(".gif"):
            output_path += ".gif"
        print(f"Encoding looping animated GIF -> {output_path}...")
        p_frames = [f.convert("P", palette=Image.ADAPTIVE, colors=128) for f in frames]
        duration_ms = int(1000 / fps)
        p_frames[0].save(
            output_path,
            save_all=True,
            append_images=p_frames[1:],
            duration=duration_ms,
            loop=0,
            optimize=True
        )
    size_kb = os.path.getsize(output_path) // 1024
    print(f"Saved authentic animation -> {output_path} ({size_kb} KB)")

def generate_authentic_grid(engine, output="assets/screenshots/regel-archetypes-grid.jpg"):
    print("\n--- Generating Authentic 4x2 Showcase Grid (8 Archetypes) ---")
    specs = [
        (1, "01. Liquid Neon Abyss"),
        (2, "02. The Living Petri Dish"),
        (3, "03. The Tranquil Sanctuary"),
        (4, "04. Cosmic Gravitational Sandbox"),
        (5, "05. Procedural Synthwave Megacity"),
        (6, "06. Real-Time Ephemeris Biome"),
        (7, "07. Kinetic Spiderweb Harp"),
        (8, "08. Analog Telemetry Console"),
    ]
    captured = []
    for cid, title in specs:
        print(f"Capturing authentic render: Concept {cid} ({title})...")
        img = engine.capture_still(target="concept", concept_id=cid, width=960, height=540, warmup=3.5)
        # Ensure image is resized to 960x540 if high-DPI
        if img.size != (960, 540):
            img = img.resize((960, 540), Image.Resampling.LANCZOS)
        # Subtle title badge
        draw = ImageDraw.Draw(img)
        badge_w = len(title) * 9 + 28
        draw.rounded_rectangle([20, 20, 20 + badge_w, 52], radius=6,
                               fill=(5, 8, 17, 210), outline=(255, 255, 255, 70), width=1)
        draw.text((32, 28), title.upper(), fill=(255, 255, 255, 230))
        captured.append(img)

    tile_w, tile_h = 960, 540
    grid = Image.new("RGB", (tile_w * 4, tile_h * 2), (5, 8, 17))
    for idx, img in enumerate(captured):
        col = idx % 4
        row = idx // 4
        grid.paste(img, (col * tile_w, row * tile_h))

    # Grid divider borders
    draw_grid = ImageDraw.Draw(grid)
    for c in range(1, 4):
        draw_grid.line([(c * tile_w, 0), (c * tile_w, tile_h * 2)], fill=(30, 45, 70), width=2)
    draw_grid.line([(0, tile_h), (tile_w * 4, tile_h)], fill=(30, 45, 70), width=2)

    os.makedirs(os.path.dirname(os.path.abspath(output)), exist_ok=True)
    grid.save(output, quality=92)
    print(f"Successfully generated authentic 4x2 grid -> {output} ({os.path.getsize(output) // 1024} KB)")

def generate_all_showcase(engine):
    print("\n=======================================================")
    print("   Generating Full Suite of Authentic Capture Assets   ")
    print("=======================================================")

    # 1. Authentic 2x2 Archetype Grid
    generate_authentic_grid(engine, "assets/screenshots/regel-archetypes-grid.jpg")

    # 2. Authentic Desktop Widget with HUD
    print("\nCapturing Authentic Desktop Widget Preview...")
    widget_img = engine.capture_still(target="widget-desktop", concept_id=1, width=1280, height=720, warmup=3.0)
    if widget_img.size != (1280, 720):
        widget_img = widget_img.resize((1280, 720), Image.Resampling.LANCZOS)
    save_image_file(widget_img, "assets/screenshots/regel-widget-preview.jpg")

    # 3. Authentic Hero Banner (Wide concept 1 fluid canvas)
    print("\nCapturing Authentic Hero Banner...")
    hero_img = engine.capture_still(target="concept", concept_id=1, width=1920, height=1080, warmup=4.0, bass=0.85, mids=0.6, treble=0.75)
    if hero_img.size != (1920, 1080):
        hero_img = hero_img.resize((1920, 1080), Image.Resampling.LANCZOS)
    save_image_file(hero_img, "assets/screenshots/regel-hero-banner.jpg")

    # 4. Authentic Looping Animated GIF of Concept 1 Fluid Dynamics
    print("\nRecording Authentic Looping Fluid Dynamics GIF (30 frames, 30 FPS)...")
    anim_frames = engine.capture_animation(target="concept", concept_id=1, width=720, height=405, duration=1.5, fps=30, warmup=3.0)
    save_animation_file(anim_frames, "assets/screenshots/regel-live-equalizer.gif", fps=30)

    # 5. Authentic Concept 8 Analog Telemetry Console
    print("\nCapturing Authentic Concept 8 Analog Telemetry Console...")
    console_img = engine.capture_still(target="concept", concept_id=8, width=1280, height=720, warmup=2.5)
    if console_img.size != (1280, 720):
        console_img = console_img.resize((1280, 720), Image.Resampling.LANCZOS)
    save_image_file(console_img, "assets/screenshots/concept-8-analog-console.jpg")

    print("\n✅ All authentic capture assets generated successfully!")

def generate_glyph_substrates_grid(engine, output="assets/screenshots/concept-9-substrates-grid.jpg"):
    print("\nGenerating Authentic 3x2 Concept 9 Substrates & Medallions Showcase Grid...")
    showcase = [
        (0,  "01 • Song Celadon & Kintsugi (Wax Seals)",       3.2),
        (5,  "06 • Cybernetic Bismuth (Hopper + Holo)",       5.4),
        (7,  "08 • Abalone & Fire Opal Nacre (Iridescence)",  4.6),
        (8,  "09 • Tiger-Flame Maple (MOP Rosettes)",         6.1),
        (10, "11 • Shou Sugi Ban Charred Cedar (Holo)",       7.3),
        (12, "13 • Weathered Driftwood (Pyrography Brands)",  8.5),
    ]
    tile_w, tile_h = 960, 540
    captured = []
    for p_idx, title, sim_t in showcase:
        print(f"  -> Capturing Concept 9 Palette {p_idx}: {title}...")
        img = engine.capture_still(target="concept", concept_id=9, width=tile_w, height=tile_h, warmup=sim_t, palette_idx=p_idx)
        if img.size != (tile_w, tile_h):
            img = img.resize((tile_w, tile_h), Image.Resampling.LANCZOS)
        draw = ImageDraw.Draw(img)
        badge_w = len(title) * 8 + 32
        draw.rounded_rectangle([18, 18, 18 + badge_w, 50], radius=6,
                               fill=(5, 8, 17, 215), outline=(255, 255, 255, 75), width=1)
        draw.text((30, 27), title.upper(), fill=(255, 255, 255, 235))
        captured.append(img)

    grid = Image.new("RGB", (tile_w * 3, tile_h * 2), (5, 8, 17))
    for idx, img in enumerate(captured):
        col = idx % 3
        row = idx // 3
        grid.paste(img, (col * tile_w, row * tile_h))

    draw_grid = ImageDraw.Draw(grid)
    for c in range(1, 3):
        draw_grid.line([(c * tile_w, 0), (c * tile_w, tile_h * 2)], fill=(30, 45, 70), width=2)
    draw_grid.line([(0, tile_h), (tile_w * 3, tile_h)], fill=(30, 45, 70), width=2)

    os.makedirs(os.path.dirname(os.path.abspath(output)), exist_ok=True)
    grid.save(output, quality=92)
    print(f"Successfully generated authentic 3x2 Concept 9 grid -> {output} ({os.path.getsize(output) // 1024} KB)")

def main():
    parser = argparse.ArgumentParser(description="Regel Headless Capture Engine & Benchmarker")
    parser.add_argument("--target", choices=["concept", "widget-desktop", "widget-panel", "grid", "glyph-grid", "all"], default="concept",
                        help="Target element to capture")
    parser.add_argument("--concept", default="1", help="Concept ID (1-9)")
    parser.add_argument("--palette", type=int, default=0, help="Palette index (used by Concept 9)")
    parser.add_argument("--warmup", type=float, default=2.5, help="Simulation warmup time in seconds")
    parser.add_argument("--duration", type=float, default=0.0, help="Recording duration in seconds (0 for still image)")
    parser.add_argument("--fps", type=int, default=30, help="Frames per second for animation")
    parser.add_argument("--width", type=int, default=1280, help="Capture width in pixels")
    parser.add_argument("--height", type=int, default=720, help="Capture height in pixels")
    parser.add_argument("--audio-sim", choices=["pulse", "beat", "ambient", "none"], default="beat")
    parser.add_argument("--output", help="Output file path (.png, .jpg, .gif, .mp4)")

    args = parser.parse_args()

    engine = CaptureEngine()

    if args.target == "all":
        generate_all_showcase(engine)
        return

    if args.target == "grid":
        out = args.output or "assets/screenshots/regel-archetypes-grid.jpg"
        generate_authentic_grid(engine, out)
        return

    if args.target == "glyph-grid":
        out = args.output or "assets/screenshots/concept-9-substrates-grid.jpg"
        generate_glyph_substrates_grid(engine, out)
        os._exit(0)

    cid = 1
    try:
        cid = int(args.concept)
    except ValueError:
        pass

    out_file = args.output
    if not out_file:
        ext = ".gif" if args.duration > 0 else ".png"
        out_file = f"capture_{args.target}_{cid}{ext}"

    if args.duration > 0:
        frames = engine.capture_animation(
            target=args.target,
            concept_id=cid,
            width=args.width,
            height=args.height,
            duration=args.duration,
            fps=args.fps,
            warmup=args.warmup,
            audio_sim=args.audio_sim
        )
        save_animation_file(frames, out_file, fps=args.fps)
    else:
        img = engine.capture_still(
            target=args.target,
            concept_id=cid,
            width=args.width,
            height=args.height,
            warmup=args.warmup,
            palette_idx=args.palette
        )
        if img:
            save_image_file(img, out_file)

    os._exit(0)

if __name__ == "__main__":
    main()
