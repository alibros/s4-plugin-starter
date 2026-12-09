/* SPDX-License-Identifier: GPL-3.0-only */

uniform vec2 resolution;
uniform float time, amplitude, energy, param1, param2;
in vec2 uv;
out vec4 color;

void main() {
    float drive = clamp(param1 / 100.0, 0.0, 1.0);
    float dry = clamp(param2 / 100.0, 0.0, 1.0);
    float heat = clamp(amplitude + 0.38 * energy, 0.0, 1.0);
    vec2 pt = vec2((uv.x - .5) * resolution.x / resolution.y, uv.y - .5);
    float sweep = sin(pt.x * 5.5 - time * (1.5 + drive));
    float trace = .25 * tanh(sweep * (1.0 + 3.0 * drive)) * (.6 + .4 * heat);
    float signal = 1.0 - smoothstep(.007, .026, abs(pt.y - trace));
    float dryLine = 1.0 - smoothstep(.004, .012, abs(pt.y - .15 * sweep));
    float grid = 1.0 - smoothstep(.009, .025, min(abs(pt.y), abs(pt.x)));
    vec3 base = vec3(.035, .041, .045) + grid * .06;
    vec3 phosphor = mix(vec3(.40, .80, .70), vec3(.97, .51, .25), drive);
    color = vec4(base + phosphor * signal * (.87 - .57 * dry + .35 * heat)
                 + vec3(.29, .43, .46) * dryLine * dry, 1.0);
}
