# S-4 USER Plug-in Starter

Create stereo effects, playable instruments and four-track performances for the Torso S-4. Start with editable vanilla Pure Data patches, GLSL screens and a native demo project. Work in the terminal or with the coding agent of your choice.

Build offline with **Python 3.10+**. The examples target **S-4 OS 2.2.0** and **v14** projects.

[Quick start](#quick-start) · [Make a plug-in](#make-a-plug-in) · [Test and install](#test-and-install) · [Share a release](#share-a-release)

| [GLOW – Soft Clip](plugins/S4Kit-GLOW) | [LAMP – Pluck](plugins/S4Kit-LAMP) |
| --- | --- |
| ![GLOW’s amber and blue traces bend and brighten as Drive and signal level change](docs/images/glow.webp) | ![LAMP’s amber bars pulse as Decay, Tone and signal level change](docs/images/lamp.webp) |
| Stereo saturation for COLOR or SPACE, with independent left/right Dry and a square-button Bypass. | A MATERIAL instrument with MIDI input and a clocked Auto mode. |

The previews are rendered from the GLSL that ships with the examples. [Render your own screen](docs/testing.md#screen-previews)

**Thanks to oneslywriter and s4tools** for documenting the experimental USER plug-in workflow and sharing the v14 project schema used here. [s4tools](https://github.com/oneslywriter/s4tools) · [Upstream USER format](https://github.com/oneslywriter/s4tools/blob/36c076fccbc59dc6df4e5dccbdbd5523718930af/device/user-plugins/README.md) · [Third-party notices](THIRD_PARTY_NOTICES.md)

## Quick start

Open a terminal in this folder and build the demo.

~~~sh
python3 -m s4kit build
python3 -m s4kit verify build/demo/release.zip
~~~

- `build/demo/release.zip` packages the two plug-ins and the native **SIGNAL CLASS** project. [Demo project recipe](<projects/SIGNAL CLASS.json>)
- `build/demo/stage/` contains the same files unpacked for USB transfer.

For another build, pass `--out build/demo-2` and verify the ZIP at that path.

## Make a plug-in

### With a coding agent

Open this folder in your agent and give it a musical brief. Copy and adapt this one.

> Read `AGENTS.md` and `docs/authoring.md`. Create a stereo effect called GLASS that turns a short chorus into shimmering grain. Give it whole-number Dry and a square-button Bypass. Show me an audio audition and a screen preview that responds to a knob and the signal level. Deliver the editable source and a verified USB-ready ZIP.

For a performance, describe what each of the four tracks should do, which scenes to include and which controls you want to play. [Agent instructions](AGENTS.md) · [More prompt examples](docs/agent-prompts.md) · [Four-track project guide](docs/projects.md)

### From the terminal

Start from the working effect template.

~~~sh
python3 -m s4kit new effect GLASS-Clip --name "GLASS - Clip" --creator "Your name"
~~~

Edit the files in `plugins/GLASS-Clip/`.

| File | What you change |
| --- | --- |
| `device.json` | Device name, knobs and button actions |
| `dsp.py` | The sound and its response to controls |
| `picture.glsl` | The on-screen graphics |

Use `new instrument` in place of `new effect` to start from LAMP. To work directly in Pure Data, replace `dsp.py` with an editable `audio.pd` patch. Keep the plug-in folder name stable so saved projects can find it. [Authoring guide](docs/authoring.md)

Build and verify your edited plug-in.

~~~sh
python3 -m s4kit build --plugin GLASS-Clip --out build/glass-1
python3 -m s4kit verify build/glass-1/release.zip
~~~

## Test and install

| Desktop task | Extra requirements | Guide |
| --- | --- | --- |
| Full v14 project validation | The pinned `jsonschema` test dependency | [Schema checks](docs/testing.md#set-up-full-desktop-testing) |
| Audio audition and MIDI tests | A multi-instance `libpd` and a WAV player. The bootstrap needs a C compiler and Make. | [Audio test setup](docs/testing.md#set-up-full-desktop-testing) |
| Render a screen preview | macOS and Xcode Command Line Tools for the included OpenGL 3.2 renderer | [Screen previews](docs/testing.md#screen-previews) |

Use these steps to play the demo on your S-4.

1. Connect a USB data cable and enter USB Mass Storage mode. Follow the installation guide to enable the experimental USER loader and copy the files in `build/demo/stage/`. It covers the macOS transfer helper, manual copy and rollback. [USB transfer and backup](docs/install.md)
2. Eject and restart the S-4 as described in the guide. Open **SIGNAL CLASS** and press **Play**. Tracks 1–3 play the pluck, bass and answer. Recall scene two for a different arrangement. Play along on track 4 using MIDI channel 4.
3. Try GLOW’s Bypass on square in track 1’s COLOR slot. Try LAMP’s Keys/Auto on triangle or Octave on square in MATERIAL. [Hardware checks](docs/testing.md#hardware-pass)

## Share a release

Use a clean Git checkout of the exact commit you’re sharing.

~~~sh
python3 -m s4kit build --out build/share
python3 -m s4kit verify build/share/release.zip
git archive --format=zip --prefix=s4-plugin-starter/ --output=build/share/source.zip HEAD
~~~

Share `release.zip` and `source.zip` together. The source ZIP contains the editable patches, shaders, project recipes, build scripts and notices needed to rebuild that version.

### License

Copyright © 2026 S-4 USER Plug-in Starter contributors. The starter’s original code, documentation and examples are licensed under **GNU GPL version 3 only** (`GPL-3.0-only`). The bundled s4tools project schema is MIT-licensed. [GPLv3 license](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

You can modify the examples privately. If you distribute a plug-in derived from GPL-covered code, use GPLv3, keep the notices, identify your changes and make the matching editable source available to recipients. You can charge for a release under the same terms. Independently authored plug-ins can use a license suited to the code and assets they include. [GPLv3 terms, sections 2 and 4–6](LICENSE)
