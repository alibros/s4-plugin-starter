# Build a four-track performance

Use the [SIGNAL CLASS recipe](<../projects/SIGNAL CLASS.json>) as an editable starting point. Each scene describes four tracks. You can leave a track blank with `{}`. Build from a recipe name, without the `.json` suffix.

~~~sh
python3 -m s4kit build --project "SIGNAL CLASS" --out build/signal-class-1
python3 -m s4kit verify build/signal-class-1/release.zip
~~~

The build includes the native `PROJECTS/SIGNAL CLASS.s4project/project.json` and every USER bundle it selects. The starter project generator creates sample-free v14 projects with instruments in MATERIAL and stereo inserts in COLOR and SPACE. It makes tracks 1–4 listen on MIDI channels 1–4 respectively. [Pinned v14 project schema](../reference/s4project.schema.json)

## Recipe

Save a new JSON file under `projects/`. The filename stem becomes the project name. Use the [demo](<../projects/SIGNAL CLASS.json>) for a two-scene example. Here is a minimal four-track template with one live MIDI part and one effect.

~~~json
{
  "tempo": 108,
  "level_db": [-10, -8, -13, -15],
  "pan": [-0.24, 0, 0.24, 0.1],
  "scenes": [
    [
      {
        "material": {
          "device": "S4Kit-LAMP",
          "params": {"Root": 60, "Tone": 2200},
          "actions": {"Mode": 0}
        },
        "color": {"device": "S4Kit-GLOW", "params": {"Drive": 54, "Dry": 25}}
      },
      {},
      {},
      {}
    ]
  ]
}
~~~

- `tempo` is the project’s starting BPM. `level_db` and `pan` are the four mixer levels and pans. Pan spans -1 through +1.
- `device` is the source stem under `plugins/`. `params` takes numbers in the unit you declared. `actions` uses numeric state indices. All omitted controls start from their declared defaults. State lists are zero-based.
- Use `"clock": true` on a timed device exposing **BPM** and **Beat**. The generator seeds its BPM from the project and routes that track’s modulator four. This works with both an instrument and a timed insert receiving the same quarter-note WAVE.
- Switch a generative instrument’s mode on in the saved scene if it should play when the user presses Play. In LAMP this is `"actions": {"Mode": 1}`. The example keeps track 4 in Keys so you can play over the other three tracks. Scenes are saved for manual recall.
- Treat each scene as a complete snapshot. For a tighter performance, write a listening goal for each scene, such as a bass dropout, lead answer or contrasting sustained layer. Give the arrangement a purposeful handoff, including when jumping directly to a later scene.

## Clock route

In a project recipe, `"clock": true` wires the Beat control for you. For a live project with existing modulation, select a spare WAVE source or use an existing identical clock. Set it to a straight **1/4 square at full amount**, positive unipolar mapping, and zero phase, offset, skew, fold and spread. Set the Beat knob to 0 as its base. Use `BPM` as your manual fallback. [Torso WAVE reference](https://docs.torsoelectronics.com/s4/modulation/modulator-reference/wave/)

| v14 field | Demo clock value |
| --- | --- |
| `track.modulator4.selected` | `0` for WAVE |
| `track.modulator4.wave.rate.value` | `7` for straight quarter |
| `track.modulator4.wave.shape.value` | `2` for square |
| `track.modulator4.wave.amount.value` | `1` |
| `track.modulator_mappings[slot].user.param8["3"]` | `{"value":1,"mode":1}` for LAMP’s Beat at physical knob 8 |

Source ID `"3"` represents modulator four. Choose the right one-based parameter name for a different Beat knob. Save and check each scene’s clock routing. The patch receives the modulated knob values. The computer test simulates those WAVE edges. Checking the real mapping and locking latency requires the S-4.

## Edit a project with its own assets or native devices

Start with a copy of the complete working `.s4project` folder and keep its previous version as a backup. Preserve its `version`, global slots, timing settings, modulator and macro routes, unknown fields and project-owned sample audio. The recipe builder is intended for authoring small sample-free projects from scratch. Use data edits against a copy and the v14 schema for an existing project.

| Location | Meaning |
| --- | --- |
| `data.scenes["0"].tracks` | First scene. Each scene holds four independent track snapshots. |
| `tracks[i][slot].selected` | The selected slot device. The starter uses `3` for MATERIAL USER, `1` for COLOR or SPACE USER. Other slots have their own enums. |
| `tracks[i][slot].user` | One bundle path, sixteen `{value, mode}` parameter records, eight `{value}` action records, and `array_data`. Keep explicit values that match the device’s public interface. |
| `data.global_slots.track_mappings[i]` | Global performance destinations for the track. Macro source IDs are zero-based. A destination names the slot, device, and one-based `paramN`. Preserve occupied routes. |
| `data.settings.midi_settings` | Track MIDI input channels. |

Look up native sample paths and device choices in the actual save. Verify that all referenced project assets and USER stems will be available after transfer. Check Keep Params and Keep Sample on native scenes when a recall differs from the saved settings. Use a physical test to check sample resolution and routing. [Schema](../reference/s4project.schema.json) · [Torso device navigation](https://docs.torsoelectronics.com/s4/devices/device-overview/device-slots-and-navigation/)

## Performance check

Start on scene one and listen to the phrase boundary, then recall scene two directly. Listen after Stop → Play, after a substantial tempo change, and after a save/reopen. Play MIDI on the intended channel while stopped. For a project with multiple instances of the same plug-in, exercise them in parallel and verify that changing one does not change the others. Render a short listening example and run the physical checks before relying on the set live. [Desktop and hardware checks](testing.md)
