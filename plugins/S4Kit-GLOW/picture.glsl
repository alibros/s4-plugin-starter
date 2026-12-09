/* SPDX-License-Identifier: GPL-3.0-only */

uniform vec2 resolution;
uniform float time, amplitude, energy, param1, param2;
in vec2 uv;
out vec4 color;

const float TAU = 6.2831853;

float stroke(float field, float width) {
    float pixel = max(fwidth(field), 0.0001);
    return 1.0 - smoothstep(width * pixel, (width + 0.9) * pixel, abs(field));
}

float inside(vec2 p) {
    return step(0.0, min(p.x, p.y)) * step(max(p.x, p.y), 1.0);
}

float grid(vec2 p, vec2 divisions) {
    vec2 cells = fract(p * divisions + 0.5) - 0.5;
    float vertical = 1.0 - smoothstep(0.0, 0.045, abs(cells.x));
    float horizontal = stroke(cells.y, 0.25);
    float axis = max(stroke(p.x - 0.5, 0.45), stroke(p.y - 0.5, 0.45));
    return 0.047 * max(vertical, horizontal) + 0.095 * axis;
}

// Default Round curve. The faint trace is the input and the white trace is the blend.
float round_output(float sample, float drive, float dry) {
    float shaped = tanh((1.0 + 5.0 * drive) * sample);
    return mix(sample, shaped, drive * (1.0 - dry));
}

void main() {
    float drive = clamp(param1 / 100.0, 0.0, 1.0);
    float dry = clamp(param2 / 100.0, 0.0, 1.0);
    float level = clamp(0.82 * amplitude + 0.32 * energy, 0.0, 1.0);
    vec2 scope = (uv - vec2(0.047, 0.18)) / vec2(0.598, 0.68);
    vec2 transfer = (uv - vec2(0.69, 0.18)) / vec2(0.263, 0.68);

    float phase = TAU * (1.7 * scope.x - 0.53 * time);
    float input_sample = (0.27 + 0.55 * level)
                       * (0.89 * sin(phase) + 0.11 * sin(2.0 * phase + 0.78));
    float output_sample = round_output(input_sample, drive, dry);
    float y_in = 0.5 + 0.46 * input_sample;
    float y_out = 0.5 + 0.46 * output_sample;
    float fill = step(min(y_in, y_out), scope.y) * step(scope.y, max(y_in, y_out));
    float scope_ink = grid(scope, vec2(12.0, 6.0)) + 0.075 * fill;
    scope_ink += (0.37 + 0.3 * dry) * stroke(scope.y - y_in, 0.58);
    scope_ink += (0.79 + 0.14 * level) * stroke(scope.y - y_out, 0.94);

    float x_in = 2.0 * transfer.x - 1.0;
    float y_transfer = 0.5 + 0.46 * round_output(x_in, drive, dry);
    float sample_marker_x = 0.5 + 0.5 * input_sample;
    float dot = 1.0 - smoothstep(3.0, 5.0,
        length((transfer - vec2(sample_marker_x, y_transfer)) * vec2(0.263, 0.68) * resolution));
    float transfer_ink = grid(transfer, vec2(6.0, 6.0));
    transfer_ink += 0.23 * stroke(transfer.y - (0.5 + 0.46 * x_in), 0.38);
    transfer_ink += 0.79 * stroke(transfer.y - y_transfer, 0.88) + 0.37 * dot;

    vec2 meter = (uv - vec2(0.047, 0.095)) / vec2(0.906, 0.026);
    float cell = step(0.17, fract(meter.x * 48.0));
    float lit = step(floor(meter.x * 48.0) / 48.0, level);
    float rails = stroke(uv.y - 0.885, 0.32) + stroke(uv.y - 0.157, 0.32);
    rails *= step(0.047, uv.x) * step(uv.x, 0.953);
    float divider = stroke(uv.x - 0.67, 0.37) * step(0.157, uv.y) * step(uv.y, 0.885);

    float ink = 0.026 + inside(scope) * scope_ink + inside(transfer) * transfer_ink;
    ink += (0.085 + 0.41 * lit) * inside(meter) * cell + 0.18 * (rails + divider);
    color = vec4(vec3(clamp(ink, 0.0, 1.0)), 1.0);
}
