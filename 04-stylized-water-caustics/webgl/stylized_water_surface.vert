#version 300 es
// Gussform — Stylized Water Surface Vertex Shader (WebGL2)
// 3-wave Gerstner/sine displacement with analytical normal derivation.
// License: Royalty-Free Commercial (see LICENSE.txt)

precision highp float;

layout(location = 0) in vec3 a_position;
layout(location = 1) in float a_seabed_y;

uniform mat4 u_model;
uniform mat4 u_view;
uniform mat4 u_proj;
uniform float u_time;
uniform float u_wave_amplitude;
uniform float u_wave_frequency;
uniform float u_wave_speed;
uniform float u_wave_steepness;

out vec3 v_world_pos;
out vec3 v_world_normal;
out float v_water_depth;
out float v_wave_height;

vec3 gerstnerWave(
    vec2 pos, vec2 dir, float steepness, float freq, float amp, float phase,
    inout vec3 tangent, inout vec3 binormal
) {
    vec2 d = normalize(dir);
    float f = dot(d, pos) * freq + phase;
    float s = sin(f);
    float c = cos(f);

    tangent += vec3(
        -d.x * d.x * (steepness * s),
        d.x * (amp * freq * c),
        -d.x * d.y * (steepness * s)
    );
    binormal += vec3(
        -d.x * d.y * (steepness * s),
        d.y * (amp * freq * c),
        -d.y * d.y * (steepness * s)
    );
    return vec3(d.x * (steepness * amp * c), amp * s, d.y * (steepness * amp * c));
}

void main() {
    vec4 baseWorld = u_model * vec4(a_position, 1.0);
    float t = u_time * u_wave_speed;

    vec3 tangent = vec3(1.0, 0.0, 0.0);
    vec3 binormal = vec3(0.0, 0.0, 1.0);
    vec3 disp = vec3(0.0);

    disp += gerstnerWave(baseWorld.xz, vec2(1.0, 0.35), u_wave_steepness, u_wave_frequency, u_wave_amplitude * 0.55, t, tangent, binormal);
    disp += gerstnerWave(baseWorld.xz, vec2(-0.42, 0.91), u_wave_steepness * 0.75, u_wave_frequency * 1.48, u_wave_amplitude * 0.30, t * 1.28, tangent, binormal);
    disp += gerstnerWave(baseWorld.xz, vec2(0.28, -0.96), u_wave_steepness * 0.5, u_wave_frequency * 2.35, u_wave_amplitude * 0.15, t * 1.72, tangent, binormal);

    // Dampen waves gently in very shallow water so they lap cleanly at the shore
    float staticDepth = baseWorld.y - a_seabed_y;
    float shoreDamp = clamp(staticDepth * 1.35, 0.15, 1.0);
    disp *= shoreDamp;

    vec3 worldPos = baseWorld.xyz + disp;
    vec3 worldNormal = normalize(cross(binormal, tangent));
    worldNormal = normalize(mix(vec3(0.0, 1.0, 0.0), worldNormal, shoreDamp));

    v_world_pos = worldPos;
    v_world_normal = worldNormal;
    v_water_depth = worldPos.y - a_seabed_y;
    v_wave_height = disp.y;

    gl_Position = u_proj * u_view * vec4(worldPos, 1.0);
}
