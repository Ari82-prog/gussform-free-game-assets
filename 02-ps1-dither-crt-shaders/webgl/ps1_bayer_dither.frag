#version 300 es
// Gussform — PS1 4x4 Bayer Ordered Dither & Color Quantization (WebGL2)
// © 2026 Gussform — Royalty-Free Commercial License

precision highp float;

in vec2 v_uv;
out vec4 outColor;

uniform sampler2D u_scene;
uniform vec2 u_virtual_res;
uniform float u_color_steps;
uniform float u_dither_strength;
uniform float u_gamma_lift;

float bayer4x4(vec2 pixelPos) {
    int x = int(mod(pixelPos.x, 4.0));
    int y = int(mod(pixelPos.y, 4.0));
    int idx = y * 4 + x;

    float m[16] = float[16](
         0.0,  8.0,  2.0, 10.0,
        12.0,  4.0, 14.0,  6.0,
         3.0, 11.0,  1.0,  9.0,
        15.0,  7.0, 13.0,  5.0
    );
    return (m[idx] / 16.0) - 0.5;
}

void main() {
    vec2 res = max(u_virtual_res, vec2(32.0));
    vec2 snappedUV = (floor(v_uv * res) + 0.5) / res;
    vec3 col = texture(u_scene, snappedUV).rgb;

    col = pow(max(col, vec3(0.0)), vec3(u_gamma_lift));

    vec2 vPixel = floor(v_uv * res);
    float steps = max(u_color_steps, 1.0);
    float threshold = bayer4x4(vPixel) * (u_dither_strength / steps);

    vec3 dithered = clamp(col + vec3(threshold), 0.0, 1.0);
    vec3 quantized = floor(dithered * steps + 0.5) / steps;

    outColor = vec4(quantized, 1.0);
}
