# SPDX-License-Identifier: GPL-3.0-only

"""Exercise the compiled starter, optionally including the packaged DSP."""

from array import array
import json
import math
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

from s4kit.audition import render_scene
from s4kit.host import BLOCK, Engine, RATE, silence
from s4kit.release import build, read_release, validate
from s4kit.source import Device, ROOT

GLOW = "S4Kit-GLOW"
LAMP = "S4Kit-LAMP"


def bundle(stage, stem):
    return stage / "PLUGINS" / (stem + ".torsoplugin") / (stem + ".pd")


class StarterTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        work = TemporaryDirectory(prefix="s4-tests-")
        cls.addClassCleanup(work.cleanup)
        cls.root = Path(work.name)
        cls.release = build(cls.root / "example", None, None)
        cls.stage = cls.root / "example" / "stage"

    def test_release_reproducible_and_references_resolve(self):
        second = build(self.root / "repeat", "SIGNAL CLASS", None)
        self.assertEqual(self.release.read_bytes(), second.read_bytes())
        files = read_release(self.release)
        self.assertEqual(files, read_release(self.stage))
        self.assertEqual(validate(files), (2, 1))
        files.pop("PLUGINS/S4Kit-LAMP.torsoplugin/S4Kit-LAMP.pd")
        with self.assertRaisesRegex(ValueError, "Pd canvas"):
            validate(files)

    def test_verify_unpacked_plugin_folder(self):
        packaged = bundle(self.stage, GLOW).parent
        expected = {name: content for name, content in read_release(self.release).items()
                    if name.startswith(f"PLUGINS/{packaged.name}/")}
        with TemporaryDirectory(dir=self.root) as folder:
            unpacked = Path(folder) / packaged.name
            shutil.copytree(packaged, unpacked)
            (unpacked / ".DS_Store").write_bytes(b"desktop metadata")
            self.assertEqual(read_release(unpacked), expected)
            self.assertEqual(validate(read_release(unpacked)), (1, 0))

    def test_scoped_transfer_and_restore(self):
        volume = self.root / "fake-volume"
        (volume / "PROJECTS").mkdir(parents=True)
        backup = self.root / "before.zip"
        (volume / "SAMPLES").mkdir()
        sentinel = volume / "SAMPLES" / "keep.wav"
        sentinel.write_bytes(b"unrelated")
        old_path = bundle(volume, GLOW)
        old_path.parent.mkdir(parents=True)
        old_path.write_bytes(b"previous audio")
        helper = [sys.executable, "-B", str(ROOT / "tools" / "transfer.py"), str(volume), "--fixture"]
        plan = ["--stage", str(self.stage), "--enable"]
        preview = subprocess.run([*helper, *plan], check=True, capture_output=True, text=True)
        self.assertIn("REPLACE PLUGINS/S4Kit-GLOW", preview.stdout)
        self.assertEqual(old_path.read_bytes(), b"previous audio")
        self.assertFalse((volume / "__torso_experimental_mode__").exists())
        subprocess.run([*helper, *plan, "--apply", str(backup)], check=True, capture_output=True)
        self.assertEqual(old_path.read_bytes(), bundle(self.stage, GLOW).read_bytes())
        self.assertTrue((volume / "__torso_experimental_mode__").is_file())
        subprocess.run([*helper, "--restore", str(backup)], check=True, capture_output=True)
        self.assertEqual(old_path.read_bytes(), b"previous audio")
        self.assertEqual(sentinel.read_bytes(), b"unrelated")
        self.assertFalse(bundle(volume, LAMP).parent.exists())
        self.assertFalse((volume / "__torso_experimental_mode__").exists())

    @unittest.skipUnless(os.getenv("S4_LIBPD"), "Set S4_LIBPD to exercise real Pd audio.")
    def test_stereo_insert(self):
        engine = Engine(os.environ["S4_LIBPD"])
        with engine.open(bundle(self.stage, GLOW)) as fx:
            self.check_panel(fx, GLOW)
            src = array("f", (v for i in range(32 * BLOCK) for v in (
                .29 * math.sin(i * .23), .24 * math.cos(i * .19))))
            fx.pair("Drive", 79)
            fx.pair("Dry", 100, 0)
            driven = fx.process(src)
            self.assertEqual(driven[-256::2], src[-256::2])
            self.assertGreater(max(abs(a-b) for a, b in zip(driven[-255::2], src[-255::2])), .1)
            fx.button("Curve", 1)
            folded = fx.process(src)
            self.assertGreater(max(abs(a-b) for a, b in zip(driven[-255::2], folded[-255::2])), .025)
            fx.button("Bypass", 1)
            self.assertEqual(fx.process(src)[-256:], src[-256:])
            fx.check()

    @unittest.skipUnless(os.getenv("S4_LIBPD"), "Set S4_LIBPD to exercise real Pd audio.")
    def test_midi_clock_and_instance_isolation(self):
        engine = Engine(os.environ["S4_LIBPD"])
        block = silence(32 * BLOCK)
        with engine.open(bundle(self.stage, LAMP)) as a, engine.open(bundle(self.stage, LAMP)) as b:
            self.check_panel(a, LAMP)
            a.note(60, 113)
            self.assertGreater(max(map(abs, a.process(block))), .09)
            self.assertEqual(b.process(block), block)
            a.note(60, 0)
            self.assertLess(max(map(abs, a.process(block)[-128:])), 1e-5)
            tempo = a.bind("tempo", local=True)
            a.pair("BPM", 119.8)
            self.assertEqual(a.values[tempo][-1], 120)
            a.pair("BPM", 113)
            a.button("Mode", 1)
            a.play(True)
            self.assertGreater(max(map(abs, a.process(block))), .06)
            a.pair("Beat", 100)
            half_beat = silence(round(RATE / (4 * BLOCK)) * BLOCK)
            for _ in range(3):
                a.process(half_beat)
                a.pair("Beat", 0)
                a.process(half_beat)
                a.pair("Beat", 100)
            self.assertEqual(a.values[tempo][-1], 120)
            a.play(False)
            self.assertEqual(a.values[tempo][-1], 113)
            quiet = a.process(block)
            self.assertLess(max(map(abs, quiet[-128:])), 1e-5)
            a.check()
            b.check()

    @unittest.skipUnless(os.getenv("S4_LIBPD"), "Set S4_LIBPD to exercise real Pd audio.")
    def test_two_scenes_in_real_audio(self):
        files = read_release(self.release)
        project = json.loads(files["PROJECTS/SIGNAL CLASS.s4project/project.json"])
        engine = Engine(os.environ["S4_LIBPD"])
        call, answer = (render_scene(engine, self.stage, project, scene, 1) for scene in ("0", "1"))
        self.assertEqual(len(call), len(answer))
        for phrase in (call, answer):
            self.assertTrue(all(map(math.isfinite, phrase)))
            self.assertGreater(max(map(abs, phrase)), .06)
            self.assertLess(max(map(abs, phrase)), .9)
        self.assertGreater(sum(abs(a-b) for a, b in zip(call, answer)) / len(call), .01)

    def check_panel(self, instance, stem):
        device = Device.open(stem)
        for receiver, controls in (("_torso_param", device.params), ("_torso_action", device.actions)):
            expected = {(control.label, key): val for control in controls for key, val in control.fields()}
            self.assertEqual(instance.fields[receiver], expected)


if __name__ == "__main__":
    unittest.main()
