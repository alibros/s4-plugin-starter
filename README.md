# S-4 USER Plug-in Starter

Build your own stereo effects, MIDI instruments and generative performances for the Torso S-4. Start with an editable Pure Data patch, a GLSL screen and a native four-track example. Give the same folder to any coding agent that can edit files and run terminal commands.

| GLOW · Stereo soft clip | LAMP · MIDI and generative pluck |
| --- | --- |
| ![Two traces bend and brighten as GLOW’s Drive and signal level change](docs/images/glow.webp) | ![LAMP’s amber bars pulse as Decay, Tone and signal level change](docs/images/lamp.webp) |

Both previews use the GLSL shipped with the examples. [Render your own screen](docs/testing.md#screen-previews)

**Thanks to oneslywriter and the s4tools project.** We found the S-4’s experimental USER plug-in workflow through their work. The starter includes their pinned v14 project schema. [s4tools](https://github.com/oneslywriter/s4tools) · [USER format reference](https://github.com/oneslywriter/s4tools/blob/36c076fccbc59dc6df4e5dccbdbd5523718930af/device/user-plugins/README.md) · [Third-party notices](THIRD_PARTY_NOTICES.md)

The starter targets **S-4 OS 2.2.0** and v14 projects. It builds vanilla Pure Data and GLSL USER bundles for the experimental loader. The build needs **Python 3.10 or newer** and runs offline. USB transfer and on-instrument testing need an S-4.

## Build the demo

Run these commands from the repository root.

~~~sh
python3 -m s4kit build
python3 -m s4kit verify build/demo/release.zip
~~~

The default build puts the USB-ready folders in `build/demo/stage/` and an identical file set in `build/demo/release.zip`. For another build, pass `--out build/demo-2` or another new output path.

| Example | What you can play or edit |
| --- | --- |
| [GLOW – Soft Clip](plugins/S4Kit-GLOW) | Stereo saturation for COLOR or SPACE. Drive and independent L/R Dry, with triangle for Curve and square for ramped Bypass. |
| [LAMP – Pluck](plugins/S4Kit-LAMP) | MIDI pluck for MATERIAL. Triangle selects Keys or Auto and square adds an octave. Auto uses the transport and follows quarter-note WAVE when routed. |
| [SIGNAL CLASS](<projects/SIGNAL CLASS.json>) | Two scenes with a pluck, bass and answer on tracks 1–3. Track 4 is reserved for MIDI on channel 4. Track 1 runs through GLOW. Press Play to hear the arranged parts. |

## Make something of your own

~~~sh
python3 -m s4kit new effect GLASS-Clip --name "GLASS - Clip" --creator "Your name"
python3 -m s4kit build --plugin GLASS-Clip --out build/glass-1
python3 -m s4kit verify build/glass-1/release.zip
~~~

Change `device.json` for the panel, `dsp.py` for sound and `picture.glsl` for graphics. You can also substitute an editable `audio.pd` patch. Use `new instrument` for a MIDI/generative starting point. Give each plug-in a stable stem so saved projects can find it.

Use this prompt in your coding agent.

> Read AGENTS.md, README.md and docs/authoring.md. Create a stereo effect called GLASS that turns a short chorus into shimmering grain. Give me whole-number Dry, controls that make audible changes, and a square Bypass. Show me the shipped shader responding to the sound and a knob, and give me an audition, editable sources, and a verified USB-ready release ZIP. Work locally through the preview.

For a four-track set, describe the track roles, MIDI channels, scene changes and which controls you want to perform. [More prompts](docs/agent-prompts.md) · [Project recipe](docs/projects.md)

## Requirements by task

| Task | What you need |
| --- | --- |
| Scaffold, build, pack and inspect | Python 3.10+. Git is useful for version control. |
| Check full project JSON | The pinned `jsonschema` version in [requirements-test.txt](requirements-test.txt), ideally in a venv. |
| Listen or run DSP tests | A multi-instance `libpd`, a C compiler and Make to build it, and an audio player for the exported WAV. Use the pinned [bootstrap script](tools/bootstrap_libpd.py) or your own compatible library. |
| Render screens | The included OpenGL 3.2 fixture uses macOS and the Xcode Command Line Tools. Other hosts can compile the fragment with a compatible GLSL tool or test on the S-4. |
| Install and test on the S-4 | OS 2.2.0, a USB data cable, USB Mass Storage mode, and the experimental USER loader. The automatic transfer tool uses macOS `diskutil`. Manual transfer works from a host that can mount the storage volume. |

- [Author sound, controls and graphics](docs/authoring.md)
- [Build a native performance](docs/projects.md)
- [Audition and test the actual package](docs/testing.md)
- [Install, swap and roll back](docs/install.md)

The standalone example has been rehearsed with real Pd audio and its shaders rendered on macOS. The physical test checklist covers the remaining checks for each new plug-in and set. [Test procedure and coverage](docs/testing.md)

## License and sharing

Copyright © 2026 S-4 USER Plug-in Starter contributors. The starter's original code, documentation, and examples are licensed under GNU GPL version 3 only (`GPL-3.0-only`). The s4tools project schema is available under MIT. [GPLv3 license](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

You can experiment and modify the examples privately. If you distribute a plug-in derived from GPL-covered code, distribute it under GPLv3 and make the matching editable source available to recipients. You can charge for it under the same terms. Independently authored plug-ins can use a license suited to the code and assets they include. [GPLv3 terms, sections 2 and 4–6](LICENSE)

To share a starter release, build it from a clean checkout of the commit you intend to share.

~~~sh
python3 -m s4kit build --out build/share
python3 -m s4kit verify build/share/release.zip
git archive --format=zip --prefix=s4-plugin-starter/ --output=build/share/source.zip HEAD
~~~

Share `release.zip` and `source.zip` together. The source ZIP contains the editable Pd sources, shaders, project recipes, build scripts and license notices required to rebuild that version. If you adapt a GPL example, keep its notices and identify your changes in the distributed source.
