# S-4 USER Plug-in Starter

![Torso S-4 with GLOW’s black-and-white oscilloscope and drive curve in its display](docs/images/s4-hero.webp)

*Torso’s S-4 product image with a composited preview of GLOW’s monochrome display.* [Image credit and screen render](docs/images/hero.md)

A **USER plug-in** is a custom audio device you select in a Torso S-4 track slot. It can process stereo audio, play notes over MIDI, or generate a pattern. A patch can define its own knobs, buttons and screen graphics. The kit includes GLOW, a soft clipper for COLOR or SPACE, and LAMP, a playable pluck and pattern generator for MATERIAL. [GLOW source](plugins/S4Kit-GLOW) · [LAMP source](plugins/S4Kit-LAMP)

[How it works](#how-it-works) · [Support and safety](#support-and-safety) · [Quick start](#quick-start) · [Make a plug-in](#make-a-plug-in) · [Test and install](#test-and-install) · [Share a release](#share-a-release)

## How it works

**The stock S-4 OS already contains an experimental USER loader.** In USB Mass Storage mode, copy the plug-in to the user drive and create the empty mode marker once. After a restart, the marker enables USER in the slot menu. When you pick a bundle, the S-4 runs its Pure Data patch and uses the accompanying GLSL file for the picture. Installation is a file copy on the stock firmware followed by a restart. [s4tools USER format](https://github.com/oneslywriter/s4tools/blob/36c076fccbc59dc6df4e5dccbdbd5523718930af/device/user-plugins/README.md) · [Torso USB Mass Storage guide](https://docs.torsoelectronics.com/s4/system-management/usb-mass-storage-mode/)

~~~text
S-4 USB drive/
├── __torso_experimental_mode__
├── PLUGINS/
│   └── S4Kit-GLOW.torsoplugin/
│       ├── S4Kit-GLOW.pd       audio patch
│       ├── S4Kit-GLOW.glsl     optional screen shader
│       └── metadata.json      device name and audio entry point
└── PROJECTS/
    └── SIGNAL CLASS.s4project/
        └── project.json       optional performance project
~~~

The loader expects one `.torsoplugin` folder per device under `PLUGINS`. The patch and shader match the folder’s base name and case, and `metadata.json` names the patch to open. A project is optional. Add one to save which slots use your plug-in and how its controls are set across scenes. [Authoring format](docs/authoring.md#source-and-device-files)

## Support and safety

**Does Torso support it?** The USER loader is present in S-4 OS **2.2.0**, as documented and tested by s4tools. Torso documents USB Mass Storage and firmware updates. USER plug-in authoring is a community-documented experimental feature, with no published support or compatibility promise in the S-4 guide or 2.2.0 release notes. A future OS can change the loader. [s4tools hardware findings](https://github.com/oneslywriter/s4tools/blob/36c076fccbc59dc6df4e5dccbdbd5523718930af/plugins/README.md) · [Torso changelog](https://docs.torsoelectronics.com/s4/changelog/)

**Can it break my S-4?** The install writes ordinary user files, with no firmware flash step. The risks to plan for are loud or glitchy audio, a project that stalls or crashes, and files overwritten during transfer. Back up your projects, try a known build at low volume and eject the drive before restarting. Experimental mode carries no guarantee of recovery.

**How do I undo it?** If USB Mass Storage is available, remove the root marker and restart to turn USER mode off. Restore any files you replaced from your backup. If the S-4 will not start normally or expose the drive, use Torso’s recovery guidance. [Disable USER and roll back](docs/install.md#disable-user-mode) · [Torso Recovery Mode](https://docs.torsoelectronics.com/s4/system-management/recovery-mode/)

**Thanks to oneslywriter and s4tools** for documenting the USER workflow and sharing the v14 project schema. [s4tools](https://github.com/oneslywriter/s4tools) · [Third-party notices](THIRD_PARTY_NOTICES.md)

## Quick start

Open a terminal in this folder. The build runs offline with **Python 3.10+** and targets S-4 OS **2.2.0** and **v14** projects.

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

Build your edited plug-in and check the exact folder you’ll use on the S-4.

~~~sh
python3 -m s4kit build --plugin GLASS-Clip --out build/glass-1
python3 -m s4kit verify build/glass-1/stage/PLUGINS/GLASS-Clip.torsoplugin
~~~

Use that `.torsoplugin` folder in the library’s **Test your own plug-in** panel if you have access to it. For manual USB transfer, the build also makes `build/glass-1/release.zip`. Verification accepts the unpacked folder, the whole stage or the ZIP. [USB transfer](docs/install.md)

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

Include the intended slot, the S-4 OS version you tested and what to try first. [Contribution checklist](CONTRIBUTING.md)

### License

Copyright © 2026 S-4 USER Plug-in Starter contributors. The starter’s original code, documentation and examples are licensed under **GNU GPL version 3 only** (`GPL-3.0-only`). The bundled s4tools project schema is MIT-licensed. [GPLv3 license](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

You can modify the examples privately. If you distribute a plug-in derived from GPL-covered code, use GPLv3, keep the notices, identify your changes and make the matching editable source available to recipients. You can charge for a release under the same terms. Independently authored plug-ins can use a license suited to the code and assets they include. [GPLv3 terms, sections 2 and 4–6](LICENSE)
