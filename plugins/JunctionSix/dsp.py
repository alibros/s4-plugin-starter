# SPDX-License-Identifier: GPL-3.0-only
"""Euclidean sequencer for the original JunctionSix voice graph."""
from pathlib import Path
from s4kit.pd import Patch
from performance import clock

NAMES = ("Kick", "Snare", "Closed", "Open", "Rim", "Metal")
NOTES = (36, 38, 42, 46, 37, 51)


def performance(p):
    # Both states on the first USER button trigger a single queued fill.
    # A request is consumed just once, on the next quarter boundary.
    midi = p.obj("notein")
    keys = p.obj("route 36 38 42 46 37 51 60", p.obj("pack f f", midi, (midi, 1)))
    for i in range(6):
        p.send(f"hit-{i}", (p.obj("moses 1", (keys, i)), 1))
    ask = p.obj("t b", p.obj("change 0", p.receive("Fill")))
    p.wire((p.obj("moses 1", (keys, 6)), 1), ask)
    request = p.msg(1, p.obj("spigot", ask, p.receive("playing")))
    stop = p.msg(0, p.obj("sel 0", p.receive("playing")))
    tick = p.obj("t f f", p.receive("tick"))
    down = p.obj("t b b", p.obj("sel 0", p.obj("mod 4", (tick, 1))))
    pending = p.obj("f 0", (down, 1), request)
    p.wire(p.msg(0, down), pending, 1)
    p.wire(stop, pending, 1)
    p.send("armed", pending, stop)
    p.send("step", tick)
    # Map the four Sound settings onto the old Color, Punch and Space inputs.
    voice = p.receive("Sound")
    for name, values in (("Color", (56, 62, 74, 35)), ("Punch", (35, 68, 42, 29)),
                         ("Space", (15, 16, 36, 60))):
        a, b, c, d = values
        p.send(name, p.expr(f"if($f1<1,{a},if($f1<2,{b},if($f1<3,{c},{d})))", voice))
    # The legacy synthesis graph reads these local voice controls.
    load = p.obj("loadbang")
    for i in range(6):
        for name, value in (("Decay", 100), ("Tone", -1), ("Level", 100), ("Pan", 201),
                            ("Tune", 0), ("active", 1)):
            p.send(f"{name}-{i}", p.msg(value, load))


def lane(number, name):
    p = Patch(name.lower() + "-cycle")
    pair = p.receive(("Drums", "Hats", "Perc")[number // 2])
    # The first 16 choices link the pair. The remaining two groups shorten
    # one voice at a time against a 16-step partner.
    solo = "31-$f1" if number % 2 else "16"
    first = "16" if number % 2 else "46-$f1"
    length = p.expr(f"if($f1<16,16-$f1,if($f1<31,{solo},{first}))", pair)
    hits = p.receive(name)
    shift = p.receive(name + "Rot")
    step = p.obj("t f f f", p.receive("step"))
    delay = p.expr("(int($f1)%2)*$f2*.112*$f3", (step, 2), p.receive("Swing"), p.receive("sixteenth-ms"))
    phase = p.expr("(int($f1)+16*int($f2)-int($f3))%int($f2)", (step, 1), length, shift)
    pulse = p.expr("if((int($f1)*int(min($f2,$f3)))%int($f3)<min($f2,$f3),"
                   "if($f1==0,118,if(int($f1)%4==0,103,83)),0)", phase, hits, length)
    # Each quarter can be decorated once. A zero count always mutes the lane.
    fill = ("$f1==0", "$f1>=1", "$f1!=2", "$f1==2", "$f1==1", "$f1==3")[number]
    accent = p.expr(f"if($f3>0 && $f2 && ({fill}),{(110, 107, 78, 74, 86, 80)[number]},0)",
                    p.obj("mod 4", step), p.receive("armed"), hits)
    # The hot input is always the tick, never a turn of the encoder.
    cached = p.obj("f 0", None, pulse)
    order = p.obj("t b f", accent)
    p.wire(order, cached)
    velocity = p.obj("max", cached, (order, 1))
    audible = (p.obj("moses 1", velocity), 1)
    p.send(f"grid-{number}", audible)
    queue = p.obj("pipe 0", audible, delay)
    p.wire(p.msg("clear", p.obj("sel 0", p.receive("playing"))), queue)
    p.send(f"hit-{number}", p.obj("spigot", queue, p.obj("> 0", hits)))
    return p


def audio(p):
    clock(p)
    performance(p)
    for i, name in enumerate(NAMES):
        p.insert(lane(i, name))
    # Original isolated JunctionSix synthesis, effects, panning and kit data.
    p.lines.extend(Path(__file__).with_name("voices.pd").read_text().splitlines())
    p.node("restore", "pd voices")
