# Author a USER plug-in

Start with a working device. GLOW reads a stereo signal and writes processed stereo. LAMP receives MIDI or generates notes in MATERIAL. Both register controls, expose front-panel actions and have their own audio-reactive GLSL screen.

~~~sh
python3 -m s4kit new effect GLASS-Clip --name "GLASS - Clip" --creator "Your name"
python3 -m s4kit build --plugin GLASS-Clip --out build/glass-1
~~~

## Source and device files

| Source in `plugins/GLASS-Clip/` | Installed in `PLUGINS/GLASS-Clip.torsoplugin/` |
| --- | --- |
| `device.json` | `metadata.json` with `name`, `creator`, `description` and `main_plugin_file` |
| `dsp.py` exposing `audio(p)`, or a raw `audio.pd` | `GLASS-Clip.pd` |
| `picture.glsl` (optional) | `GLASS-Clip.glsl` |

Use the exact same stem and case for the folder, Pd file and shader. The builder takes care of naming these. Keep a stable stem for in-place updates. The stem can contain ASCII letters, digits, underscores and dashes. Both the folder stem and short display name are useful when looking up the device in the picker. [Upstream bundle format](https://github.com/oneslywriter/s4tools/blob/36c076fccbc59dc6df4e5dccbdbd5523718930af/device/user-plugins/README.md)

## Audio graph

Edit `dsp.py` for maintainable source. The `audio(p)` function adds objects to a [small Pd canvas writer](../s4kit/pd.py). `p.obj("lop~ 2000", signal, cutoff)` connects successive inputs to successive inlets. A node ID selects outlet 0. A pair such as `(source, 1)` selects outlet 1. Use `None` for an unconnected inlet, `p.wire(source, target, inlet)` for an explicit cord and `p.expr(formula, ..., signal=True)` for `expr~`. The first example is a simple stereo gain stage after adding a `Level` knob with a 0–100 range.

~~~python
def audio(p):
    source = p.obj("adc~ 1 2")
    gain = p.ramp(p.expr("$f1*0.01", p.receive("Level")))
    left = p.obj("*~", source, gain)
    right = p.obj("*~", (source, 1), gain)
    p.obj("dac~ 1 2", left, right)
~~~

An insert reads `[adc~ 1 2]` and writes `[dac~ 1 2]`. An instrument can use `[notein]`, its own sound source and the same stereo output. Start with a small, audible graph. Use vanilla Pd objects. Use a `$0-` prefix for buses, arrays and delay lines that belong to one instance. The writer’s `p.receive` and `p.send` use that namespace. Raw Pd uses `\$0` in file syntax and escapes commas and message variables. Keep track of Pd inlet order. A cold inlet changes a stored value. A hot inlet typically produces the output, so use `[trigger]` to set cold inputs before firing the hot one.

For a raw Pd workflow, open the built `<stem>.pd` in desktop Pure Data, save the source as `audio.pd` in the source directory, and move the Python generator somewhere outside that directory. Keep the panel registrations inside the raw patch and keep `device.json` in agreement for saved presets. Mid-graph GUI work is useful for inspection. Pick the raw patch or the generator as the maintained audio source.

## Knobs and buttons

Here is a minimal declaration for a stereo effect.

~~~json
{
  "name": "GLASS - Clip",
  "creator": "Your name",
  "description": "Stereo clipping with dry blend.",
  "kind": "effect",
  "params": [
    {"label": "Drive", "min": 0, "max": 100, "default": 45, "unit": "pct"},
    {"label": "Dry", "min": 0, "max": 100, "default": 25, "display": "percent"}
  ],
  "actions": [
    {"label": "Curve", "states": ["Round", "Fold"], "default": 0},
    {"label": "Bypass", "states": ["Active", "Bypassed"], "default": 0}
  ]
}
~~~

- The default index is the position in the appropriate array, starting at zero. Set `"index": 8` to address knob 9. This lets you keep existing assignments when adding a new control. Sixteen parameter indices and eight action indices are reserved in the native file. Test the actions you intend to expose on the physical panel.
- Knobs 1–8 are on the first page and 9–16 on the second. Press the selected device button again to switch pages. Param index 0 is `param1` in a project or shader. Action index 0 is `action1` and triangle. Action index 1 is `action2` and square.
- A numeric knob takes `min`, `max`, `default`, optional `step` (1 by default) and optional `unit`. A choice knob takes `states` and a numeric default index. Use single-word symbols such as `LowPass` for labels and states that enter the Pd messages.
- Use whole-number BPM and percent settings. A numeric range of 0–100 stores percentage points. Multiply by .01 once at the DSP boundary. Use `"display": "percent"` with integer 0–100 to send literal percent labels. Dry 0 is fully wet and Dry 100 is the input signal. With a Wet mix control the direction is reversed.
- For generated patches, `p.receive("Dry")` samples the left value and `p.receive("Dry-right")` the right. A shared parameter can use the left side. Use both sides for controls intended to affect L and R independently. The generated panel initializes both channels, rounds to the step and clamps the range. Smooth audible parameter changes with a small ramp appropriate to the effect.
- Make an effect’s Bypass available on a physical action button. For stereo, use the actual incoming L and R signals at unity when bypassed. Crossfade over a short ramp and listen for clicks. If there is a delay tail, define what happens when Bypass is pressed or released.

### Direct Pd registration

On load, declare each field as a **list** on `_torso_param`. For example, send `list Drive index 0`, `list Drive min 0`, `list Drive max 100`, `list Drive step 1`, `list Drive unit pct` and `list Drive default 45`. Receive `[r Drive_values] → [unpack f f]`. For choices, use `list Section states Call Answer` with `index` and `default`. Actions send `list Bypass index 1`, `list Bypass states Active Bypassed` and `list Bypass default 0` to `_torso_action` and receive a float on `[r Bypass]`. Use matching labels in `device.json` and save sensible values for each scene. The loader may send minima or reuse values from another patch when a USER slot is picked. [Upstream parameter messages](https://github.com/oneslywriter/s4tools/blob/36c076fccbc59dc6df4e5dccbdbd5523718930af/device/user-plugins/README.md#the-format)

## Transport, clock and MIDI

- Route `[_playhead]` messages with `[r _playhead] → [list trim] → [route playing] → [change]`. The observed state is a list beginning `playing` with 0 or 1. Deduplicate it so repeated Play messages preserve the beat counter. Release envelopes and stop scheduling on Stop.
- Use a **whole-number BPM** fallback. To follow project tempo, map a spare track WAVE to **Beat**. The quarter-note square rises once per quarter. [The clock helper](../s4kit/clock.py) measures consecutive rising intervals, publishes whole-number effective tempo and resumes the saved BPM after 2.65 seconds without edges or when stopped. It adjusts local time between edges. A design that needs bar-accurate phase or hard sync needs its own phase realignment. The displayed fallback knob can differ from the measured audio tempo. [Set up the WAVE route](projects.md#clock-route)
- Route MIDI to the intended track’s input channel. Handle zero velocity, retriggering, note stealing and a note released after a different one has already taken over. LAMP uses a one-voice `[poly]` for Keys, and Auto plays while the transport runs. Test MIDI when stopped as well as during transport.
- For multi-voice or multi-part generation, choose a tonal plan before building a score. Derive bass, lead and answers from the same harmony. Deliberately place rests, pickups and changes of register. Test the actual pitches and notes from the running patch and listen across scene changes.

## Graphics

A USER fragment has `in vec2 uv` and `out vec4 color`. Use `uniform vec2 resolution`, `uniform float time, amplitude, energy` and `param1` through `param16` where needed. The host supplies its version preamble. Write the fragment without a `#version` line. Adjust horizontal coordinates for the wide viewport, as in this trace shader.

~~~glsl
uniform vec2 resolution;
uniform float time, amplitude, energy, param1;
in vec2 uv;
out vec4 color;

void main() {
    float drive = clamp(param1 / 100.0, 0.0, 1.0);
    float x = (uv.x - .5) * resolution.x / resolution.y;
    float motion = sin(5.0 * x - time) * (.05 + .23 * drive);
    float width = .014 + .04 * clamp(amplitude + .3 * energy, 0.0, 1.0);
    float line = 1.0 - smoothstep(.004, width, abs(uv.y - .5 - motion));
    color = vec4(vec3(.035, .042, .050) + line * vec3(.65, .83, .75), 1.0);
}
~~~

Knob uniforms arrive in declared units. Normalize to your intended visual domain once. Keep a readable idle state and choose audio and control effects that remain visible when played. Time animates idle motion. Pulse a visual accent from the audio level. For a pattern display with precise beat position, use a deliberate timing input and check what the host supplies. Render the **shipped** fragment with fixed audio and varied knobs, then fixed knobs and varied audio, then two times with audio held still. [Screen check commands](testing.md#screen-previews)

## Change an existing plug-in

1. Find the exact saved `plugin_path` and bundle version. Preserve the matching Pd, shader and metadata before editing a live version. Compare against the earlier release to identify local changes.
2. Keep public indices, labels, ranges, units and action meanings for compatible updates. Add controls at unused indices. If an interface changes, translate the associated scene values, modulator mappings and macros in every affected project. Explicitly save defaults for added controls.
3. Keep the complete directory stem for an in-place update. If renaming, stage the new bundle, translate full paths in every referenced project and verify that they point to the copied bundle before retiring the old one. Existing saves use both `/data/PLUGINS/` and `/tmp/S-4/browser/PLUGINS/USER/` path families.
4. Compare the old and new sound at the same level and with the same preset. For graphics-only work, compare audio and metadata hashes so you can stage the new shader by itself. [Scoped transfer](install.md#install-on-the-s-4)

Keep feedback bounded and leave headroom. A project has multiple instances and may have several running shaders. For a load-time problem, prove the smallest patch in a fresh project, add the production pieces in order, and time cold and repeat loads. Short tables and simple shaders give you a baseline for memory and startup. [Tests and troubleshooting](testing.md)
