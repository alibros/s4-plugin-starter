# SPDX-License-Identifier: GPL-3.0-only

"""Check isolated time, audio and knob changes in a shipped fragment shader."""

import argparse
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


def difference(before, after):
    return sum(abs(a - b) for a, b in zip(before, after)) / len(before) / 255


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("renderer", type=Path)
    cli.add_argument("fragment", type=Path)
    cli.add_argument("--params", nargs="*", type=float, default=[])
    cli.add_argument("--vary", nargs=2, type=float, metavar=("KNOB", "VALUE"), required=True)
    args = cli.parse_args()
    knob, high = args.vary
    if len(args.params) > 16 or knob != int(knob) or not 1 <= knob <= 16:
        cli.error("Supply at most 16 params and vary one physical knob in 1..16.")
    defaults = args.params + [0] * (16 - len(args.params))
    changed = defaults.copy()
    changed[int(knob) - 1] = high
    inputs = {
        "base": (.33, 0, 0, *defaults),
        "time": (1.39, 0, 0, *defaults),
        "audio": (.33, .86, .60, *defaults),
        "knob": (.33, 0, 0, *changed),
    }
    with TemporaryDirectory(prefix="s4-screen-") as work:
        snapshots = {}
        for name, uniforms in inputs.items():
            output = Path(work) / (name + ".ppm")
            subprocess.run([str(args.renderer.resolve()), str(args.fragment), str(output),
                            *map(str, uniforms)], check=True)
            header = b"P6\n960 315\n255\n"
            frame = output.read_bytes()
            if not frame.startswith(header) or len(frame) != len(header) + 960 * 315 * 3:
                cli.exit(1, "Unexpected preview format.\n")
            snapshots[name] = frame[len(header):]
    scores = {name: difference(snapshots["base"], snapshots[name]) for name in ("time", "audio", "knob")}
    for name, change in scores.items():
        print(f"{name:<5} mean RGB change {change:.6f}")
    if min(scores.values()) < .0005:
        cli.exit(1, "A varied input caused too little visible change. Inspect the actual preview.\n")


if __name__ == "__main__":
    main()
