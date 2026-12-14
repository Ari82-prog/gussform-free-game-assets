// Gussform — PS1 4x4 Bayer Ordered Dither & Color Quantization (Godot 4)
// Attach to a full-screen ColorRect inside a CanvasLayer.
// © 2026 Gussform — Royalty-Free Commercial License

shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 virtual_resolution = vec2(320.0, 240.0);
uniform float color_steps : hint_range(4.0, 32.0, 1.0) = 16.0;
uniform float dither_strength : hint_range(0.0, 1.5, 0.05) = 0.85;
uniform float gamma_lift : hint_range(0.7, 1.4, 0.05) = 1.0;

float bayer4x4(vec2 pixel_pos) {
    int x = int(mod(pixel_pos.x, 4.0));
    int y = int(mod(pixel_pos.y, 4.0));
    int idx = y * 4 + x;

    const float MATRIX[16] = float[16](
         0.0,  8.0,  2.0, 10.0,
        12.0,  4.0, 14.0,  6.0,
         3.0, 11.0,  1.0,  9.0,
        15.0,  7.0, 13.0,  5.0
    );
    return (MATRIX[idx] / 16.0) - 0.5;
}

void fragment() {
    // Snap UVs onto virtual low-resolution PS1 framebuffer grid
    vec2 snapped_uv = (floor(SCREEN_UV * virtual_resolution) + 0.5) / virtual_resolution;
    vec3 col = texture(screen_texture, snapped_uv).rgb;

    // Apply subtle gamma response before ordered dithering
    col = pow(max(col, vec3(0.0)), vec3(gamma_lift));

    // 4x4 Bayer ordered threshold in virtual pixel coordinates
    vec2 v_pixel = floor(SCREEN_UV * virtual_resolution);
    float threshold = bayer4x4(v_pixel) * (dither_strength / max(color_steps, 1.0));

    // Quantize per-channel color depth (31.0 = authentic 15-bit RGB555)
    vec3 dithered = clamp(col + vec3(threshold), 0.0, 1.0);
    vec3 quantized = floor(dithered * color_steps + 0.5) / color_steps;

    COLOR = vec4(quantized, 1.0);
}
