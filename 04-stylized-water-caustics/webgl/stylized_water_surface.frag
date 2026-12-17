#version 300 es
// Gussform — Stylized Water Surface Fragment Shader (WebGL2)
// Beer-Lambert shallow-to-deep color absorption, Schlick Fresnel sheen,
// stylized crisp sun specular glints, and atmospheric horizon haze.
// License: Royalty-Free Commercial (see LICENSE.txt)

precision highp float;

in vec3 v_world_pos;
in vec3 v_world_normal;
in float v_water_depth;
in float v_wave_height;

uniform vec3 u_camera_pos;
uniform vec3 u_sun_dir;
uniform vec3 u_shallow_color;
uniform vec3 u_mid_color;
uniform vec3 u_deep_color;
uniform vec3 u_sky_reflect_color;
uniform vec3 u_sun_spec_color;
uniform vec3 u_fog_color;
uniform float u_depth_absorption;
uniform float u_mid_blend_depth;
uniform float u_fresnel_power;
uniform float u_fresnel_strength;
uniform float u_spec_sharpness;
uniform float u_spec_strength;
uniform float u_wave_amplitude;
uniform float u_fog_start;
uniform float u_fog_end;

out vec4 outColor;

void main() {
    float depth = max(v_water_depth, 0.0);

    // Beer-Lambert absorption across shallow -> mid -> deep ramp
    float absorb = 1.0 - exp(-depth * u_depth_absorption);
    float midT = clamp(depth / max(u_mid_blend_depth, 0.001), 0.0, 1.0);
    vec3 tint = mix(u_shallow_color, u_mid_color, smoothstep(0.0, 1.0, midT));
    tint = mix(tint, u_deep_color, smoothstep(0.22, 1.0, absorb));

    // Subtle sunlit subsurface scatter on raised wave crests
    float crest = smoothstep(0.0, max(u_wave_amplitude, 0.001), v_wave_height);
    tint += u_shallow_color * crest * 0.16;

    // Schlick Fresnel reflection
    vec3 n = normalize(v_world_normal);
    vec3 v = normalize(u_camera_pos - v_world_pos);
    float ndotv = clamp(dot(n, v), 0.0, 1.0);
    float fresnel = pow(1.0 - ndotv, u_fresnel_power) * u_fresnel_strength;
    vec3 col = mix(tint, u_sky_reflect_color, clamp(fresnel, 0.0, 0.82));

    // Stylized sun specular sparkle
    vec3 l = normalize(u_sun_dir);
    vec3 h = normalize(l + v);
    float specRaw = pow(max(dot(n, h), 0.0), u_spec_sharpness);
    float specCrisp = smoothstep(0.16, 0.58, specRaw) * 0.65 + specRaw * 0.35;
    col += u_sun_spec_color * specCrisp * u_spec_strength;

    // Gentle distance haze blending into horizon
    float dist = length(u_camera_pos - v_world_pos);
    float fogT = smoothstep(u_fog_start, u_fog_end, dist);
    col = mix(col, u_fog_color, fogT);

    // Translucent shallows so Voronoi caustics shine through, opaque in deep water
    float alpha = mix(0.14, 0.94, clamp(absorb * 0.98 + fresnel * 0.30, 0.0, 1.0));
    alpha = max(alpha, specCrisp * 0.65);
    alpha = mix(alpha, 1.0, fogT * 0.92);

    outColor = vec4(col, clamp(alpha, 0.0, 1.0));
}
