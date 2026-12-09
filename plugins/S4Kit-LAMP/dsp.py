# SPDX-License-Identifier: GPL-3.0-only

"""Monophonic pluck with envelopes, last-note-priority MIDI and an eighth-note score."""

from s4kit.clock import clock
from s4kit.pd import Patch

# Offsets from Root. A rest uses -1 and is discarded before pitch transposition.
PHRASES = (
    (0, -1, 7, -1, 3, -1, -1, 10),
    (-1, 12, -1, 10, -1, 7, 3, -1),
    (0, -1, -1, -1, 7, -1, -1, -1),
)


def sequencer(p):
    clock(p, bpm=108)
    ruler = Patch("sequencer")
    run = ruler.expr("$f1*$f2", ruler.receive("playing"))
    mode = ruler.obj("t b f", ruler.receive("Mode"))
    ruler.wire((mode, 1), run, 1)
    ruler.wire(mode, run)
    state = ruler.obj("change 0", run)
    ruler.send("run", state)

    start = ruler.obj("t f b", state)
    metro = ruler.obj("metro 277.778", start, ruler.expr("30000/$f1", ruler.receive("tempo")))
    counter = ruler.obj("f 0", metro)
    ruler.wire(ruler.msg(0, (start, 1)), counter, 1)
    next_step = ruler.obj("mod 8", ruler.obj("+ 1", counter))
    ruler.wire(next_step, counter, 1)
    section = ruler.obj("change -1", ruler.receive("Section"))
    ruler.wire(ruler.msg(0, section), counter, 1)
    index = ruler.expr("$f1+8*$f2", counter, section)

    pitches = [note for phrase in PHRASES for note in phrase]
    table = r"\$0-phrase"
    ruler.obj(f"array define {table} {len(pitches)}")
    ruler.obj(f"array set {table}", ruler.msg(" ".join(map(str, pitches)), ruler.obj("loadbang")))
    offset = ruler.obj("tabread " + table, index)
    notes = ruler.obj("moses 0", offset)
    pitch = ruler.expr("$f1+$f2", (notes, 1), ruler.receive("Root"))
    ruler.send("notes", ruler.obj("pack f 92", pitch))
    p.insert(ruler)


def midi(p):
    note = p.obj("notein")
    pair = p.obj("pack f f", note, (note, 1))
    keys = p.obj("spigot 1", pair, p.obj("== 0", p.receive("run")))
    incoming = p.obj("unpack f f", keys)
    voice = p.obj("poly 1 1", incoming, (incoming, 1))
    p.wire(p.msg("clear", p.obj("t b", p.receive("run"))), voice)
    p.send("notes", p.obj("pack f f", (voice, 1), (voice, 2)))


def audio(p):
    sequencer(p)
    midi(p)

    ordered = p.obj("t l l", p.receive("notes"))
    pitch = p.obj("unpack f", (ordered, 1))
    octave = p.expr("$f1+12*$f2", pitch, p.receive("Octave"))
    freq = p.obj("mtof", octave)
    fundamental = p.obj("osc~", freq)
    octave_wave = p.obj("osc~", p.obj("* 2", freq))
    upper_wave = p.obj("osc~", p.obj("* 3", freq))
    tone = p.receive("Tone")

    velocity = p.obj("unpack f f", ordered)
    on_off = p.obj("sel 0", (velocity, 1))
    strength = p.obj("/ 127", (on_off, 1))
    shape = p.obj("pack f f f", strength, p.receive("Attack"), p.receive("Decay"))
    envelope = p.obj("vline~", p.msg(r"stop \, \$1 \$2 \, 0 \$3 \$2", shape))
    release = p.msg(r"stop \, 0 20", on_off)
    p.wire(p.obj("sel 0", p.receive("run")), release)
    p.wire(release, envelope)
    level = p.ramp(p.expr(".44*$f1/100", p.receive("Level")))
    left = p.expr(".69*$v1+.24*$v2+.07*$v3", fundamental, octave_wave, upper_wave, signal=True)
    right = p.expr(".69*$v1+.15*$v2+.16*$v3", fundamental, octave_wave, upper_wave, signal=True)
    channels = [p.expr("$v1*$v2*$v3", p.obj("lop~ 2200", voice, tone),
                       envelope, level, signal=True) for voice in (left, right)]
    p.obj("dac~ 1 2", *channels)
