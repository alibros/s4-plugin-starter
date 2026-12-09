# Test a packaged release

Run from the repository root. A build produces the USB-shaped `stage` and `release.zip`. Test the exact files you will hand off. If you change something after testing, rebuild into a fresh output directory and repeat the checks that depend on it.

## Offline checks

~~~sh
python3 -m s4kit build
python3 -m s4kit verify build/demo/release.zip
python3 -m unittest discover -s tests -v
~~~

The verifier checks the layout, metadata, saved USER references and project shape. Unittest also checks deterministic output and simulates an install/restore using a regular directory with an existing file and unrelated sample. DSP tests run when you supply `S4_LIBPD`.

## Set up full desktop testing

Use Python 3.10+, a C compiler and Make. On macOS, install Apple’s Xcode Command Line Tools if `cc` or `make` is missing. On Linux, the required command-line equivalents are a C compiler and Make. The bootstrap takes the official Pure Data 0.56-2 archive, checks its SHA-256 and builds the multi-instance libpd target. You can supply its pinned archive with `--archive /path/to/pure-data-0.56-2.tar.gz` for an offline test setup. Keep builds under `build/`. [Pure Data libpd Makefile](https://github.com/pure-data/pure-data/blob/0.56-2/libpd/Makefile)

~~~sh
python3 tools/bootstrap_libpd.py
export S4_LIBPD="$PWD/build/libpd/pure-data-0.56-2/libpd/libpd.dylib"
# On Linux, use libpd.so in the same directory.

python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-test.txt
.venv/bin/python -m s4kit verify build/demo/release.zip --schema
.venv/bin/python -m unittest discover -s tests -v
~~~

The native project is checked against the vendored Draft 2020-12 schema. The audio tests open shipped patches in separate, stereo libpd instances and pass the same types of control, action, MIDI and Play messages used by the USER interface. The tests exercise GLOW’s independent Dry, Curve and Bypass, and LAMP’s MIDI, tempo rounding, Auto, WAVE lock, Stop and independent state. The project test renders both scenes through their saved audible routes.

### Listen to the demo

~~~sh
python3 -m s4kit audition build/demo/release.zip --libpd "$S4_LIBPD" \
  --wav build/demo/signal-class.wav --bars 2
~~~

The sample-free rehearsal reads each scene from the release, opens one libpd instance per occupied USER slot, injects the saved whole-number BPM and the mapped quarter-note WAVE, and mixes the tracks into a stereo 48 kHz WAV. Optional `--bpm 126` supplies a faster simulated clock. Each scene starts from a newly opened set of graphs. For a seamless scene transition, performance macros, native devices, samples or routing latency, use the S-4. To rehearse a plug-in in isolation, use `Engine` with the audio file in `stage`.

~~~python
import os
from s4kit.host import Engine, RATE, silence
from s4kit.audition import write_wav
from pathlib import Path

bundle = Path("build/demo/stage/PLUGINS/S4Kit-LAMP.torsoplugin")
engine = Engine(os.environ["S4_LIBPD"])
with engine.open(bundle / "S4Kit-LAMP.pd") as instrument:
    instrument.pair("Decay", 400)
    instrument.note(60, 105)
    sample = instrument.process(silence(RATE))
    instrument.note(60, 0)
    instrument.check()
write_wav(Path("build/demo/midi-probe.wav"), sample)
~~~

For an effect, feed a stereo `array('f')` of interleaved PCM samples to `process`. Use 64-frame multiples. Try a distinct signal on each side and capture, measure or listen to wet, dry and bypass output. For a synth, use short and held notes at soft and loud velocities, repeat a note and stop transport mid-envelope. Adapt the tests in [tests/test_starter.py](../tests/test_starter.py) to assert what your new controls do.

## Screen previews

On a Mac with a graphics session, build the tiny renderer. It feeds the packaged shader the same named inputs and applies a GLSL 150 preamble. It writes a 960 × 315 PPM. Preview or convert that image with your image tools.

~~~sh
cc -std=c11 -O2 tools/render_shader.c -framework OpenGL -o build/render_shader
GLOW=build/demo/stage/PLUGINS/S4Kit-GLOW.torsoplugin/S4Kit-GLOW.glsl
LAMP=build/demo/stage/PLUGINS/S4Kit-LAMP.torsoplugin/S4Kit-LAMP.glsl

# time, amplitude, energy, then parameter values in public units
build/render_shader "$GLOW" build/demo/glow.ppm 0.33 0.7 0.4 45 25
build/render_shader "$LAMP" build/demo/lamp.ppm 0.33 0.7 0.4 0 60 2200 205 7 50 108 0

python3 tools/check_screen.py build/render_shader "$GLOW" --params 45 25 --vary 1 95
python3 tools/check_screen.py build/render_shader "$LAMP" \
  --params 0 60 2200 205 7 50 108 0 --vary 3 7500
~~~

The comparison changes time, audio and one knob independently and reports the mean RGB change. For a motion preview, render a sequence at successive times with the planned control and audio inputs. A local host without a graphics context can still run the package and Pd tests. Use a machine with an available OpenGL session or test the screen on the S-4 when the renderer reports a missing context.

## Hardware pass

1. Load the plug-in in the intended USER slot. Try each parameter page and action. Check that Dry reads 0–100 percent, BPM increments by whole numbers, and current knob values appear correctly on screen.
2. On a stereo effect, audition the two input channels, full Dry, wet, Bypass and Stop. Sweep feedback or resonance near its extremes at a sensible listening level. For an instrument, check MIDI channel, velocity, retriggering, note release and Auto with transport.
3. Load the native project from a cold start. Try the first scene, a direct jump, another recall, tempo changes and Stop → Play. Check that all referenced devices and samples load. Time cold and repeat project loads if startup matters.
4. Test the display with physical knob movement and actual audio, including in silence. Save, close and reopen the project. Keep any diagnostic log tied to the event you actually saw.

| Symptom | First check |
| --- | --- |
| Patch missing in picker | Unpacked folder depth, exact stem and case, metadata’s `main_plugin_file`, and experimental mode after reboot. |
| Old patch returns on selection | Use CLEAR + triangle while on the loaded USER page, then pick the new patch. |
| Wrong percentage, jumps or a silent setting | Public declaration, actual saved preset, integer step, control index, and the left/right values. For a dry mix, check the agreed wet/dry direction. |
| Clock free-runs or resets | Look at Play state deduplication, the Beat threshold and rising edges, the saved BPM and the exact per-scene WAVE route. |
| Blank or cropped screen | Compile the shipped shader, confirm its basename, `uv` orientation, aspect ratio and uniform units. |
| Project hangs or loading is slow | Isolate the smallest known patch with one track. Add the real DSP, screen and scenes separately. Time the load and look for matching project/Pd errors in a locally exported system log. |

The initial starter’s release, schema, real Pd audio, screen comparison and directory transfer were checked on Apple Silicon macOS. The S-4 checklist establishes physical behavior for any particular release you install.
