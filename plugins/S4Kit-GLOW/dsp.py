# SPDX-License-Identifier: GPL-3.0-only

"""Stereo insert. Parameter receivers are already registered by the builder."""


def audio(p):
    inputs = p.obj("adc~ 1 2")
    drive = p.ramp(p.expr("$f1*0.01", p.receive("Drive")))
    curve = p.ramp(p.receive("Curve"))
    active = p.ramp(p.obj("== 0", p.receive("Bypass")), 20)
    outputs = []
    for channel, label in enumerate(("Dry", "Dry-right")):
        wet = p.ramp(p.expr("1-$f1*0.01", p.receive(label)))
        source = (inputs, channel)
        gained = p.expr("$v1*(1.0+5.0*$v2)", source, drive, signal=True)
        rounded = p.expr("tanh($v1)", gained, signal=True)
        folded = p.expr("sin($v1)", gained, signal=True)
        shaped = p.expr("$v1+($v2-$v1)*$v3", rounded, folded, curve, signal=True)
        outputs.append(p.expr(
            "$v1+($v2-$v1)*$v3*$v4*$v5", source, shaped, wet, active, drive, signal=True,
        ))
    p.obj("dac~ 1 2", *outputs)
