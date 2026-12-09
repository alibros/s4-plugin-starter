/* SPDX-License-Identifier: GPL-3.0-only */

uniform vec2 resolution;
uniform float time, amplitude, energy, param1, param2, param3, param4, param6;
in vec2 uv;
out vec4 color;

void main() {
    vec2 pt = vec2((uv.x - .5) * resolution.x / resolution.y, uv.y - .5);
    float tone = clamp((param3 - 250.0) / 7250.0, 0.0, 1.0);
    float key = clamp((param2 - 24.0) / 60.0, 0.0, 1.0);
    float decay = clamp(param4 / 650.0, 0.0, 1.0);
    float loud = clamp(param6 / 100.0, 0.0, 1.0);
    float pulse = clamp(amplitude + energy * .5, 0.0, 1.0);
    float space = .075 + .047 * key;
    float column = floor(pt.x / space + .5);
    float xpos = pt.x - column * space;
    float wobble = sin(time * (1.5 + 2.0 * tone) - column * .58 + param1);
    float height = .12 + decay * .18 + (.05 + pulse * .09) * wobble;
    float tube = (1.0 - smoothstep(.01, .025, abs(xpos)))
               * (1.0 - smoothstep(height - .025, height, abs(pt.y)));
    float cap = (1.0 - smoothstep(.012, .020, abs(xpos)))
              * (1.0 - smoothstep(.004, .018, abs(abs(pt.y) - height)));
    float falloff = 1.0 - smoothstep(1.0, 1.48, abs(pt.x));
    vec3 amber = mix(vec3(.31, .57, .65), vec3(.98, .66, .32), tone);
    color = vec4(vec3(.031, .039, .045) + falloff * (
        amber * tube * (.23 + .38 * loud + .42 * pulse) + vec3(.50) * cap), 1.0);
}
