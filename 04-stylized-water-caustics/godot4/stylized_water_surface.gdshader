// Gussform — Stylized Water Surface Shader (Godot 4)
// Gerstner/sine multi-wave vertex displacement, analytical normals,
// Beer-Lambert shallow-to-deep absorption, Schlick Fresnel sheen, and sun glints.
// License: Royalty-Free Commercial (see LICENSE.txt)

shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, diffuse_burley, specular_schlick_ggx;

group_uniforms Colors;
uniform vec4 shallow_color : source_color = vec4(0.282, 0.659, 0.627, 0.72);
uniform vec4 mid_color : source_color = vec4(0.090, 0.420, 0.471, 0.88);
uniform vec4 deep_color : source_color = vec4(0.047, 0.200, 0.251, 0.98);
uniform vec3 sky_reflect_color : source_color = vec3(0.812, 0.878, 0.871);
uniform vec3 sun_specular_color : source_color = vec3(0.996, 0.976, 0.910);

group_uniforms DepthAbsorption;
uniform float depth_absorption : hint_range(0.05, 3.0) = 0.65;
uniform float mid_blend_depth : hint_range(0.2, 8.0) = 1.8;
uniform float refraction_strength : hint_range(0.0, 0.08) = 0.018;

group_uniforms Waves;
uniform float wave_amplitude : hint_range(0.0, 0.6) = 0.14;
uniform float wave_frequency : hint_range(0.2, 4.0) = 1.15;
uniform float wave_speed : hint_range(0.0, 4.0) = 1.25;
uniform float wave_steepness : hint_range(0.0, 0.85) = 0.38;

group_uniforms FresnelAndSpecular;
uniform float fresnel_power : hint_range(1.0, 8.0) = 3.5;
uniform float fresnel_strength : hint_range(0.0, 1.0) = 0.55;
uniform float specular_sharpness : hint_range(16.0, 256.0) = 110.0;
uniform float specular_strength : hint_range(0.0, 2.5) = 1.15;
uniform vec3 sun_direction = vec3(0.55, 0.72, 0.42);
uniform float roughness_val : hint_range(0.0, 1.0) = 0.08;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;

varying vec3 v_world_pos;
varying float v_wave_height;

vec3 gerstner_wave(vec2 pos, vec2 dir, float steepness, float freq, float amp, float phase, inout vec3 tangent, inout vec3 binormal) {
	vec2 d = normalize(dir);
	float f = dot(d, pos) * freq + phase;
	float s = sin(f);
	float c = cos(f);
	float q = steepness;

	tangent += vec3(
		-d.x * d.x * (q * s),
		d.x * (amp * freq * c),
		-d.x * d.y * (q * s)
	);
	binormal += vec3(
		-d.x * d.y * (q * s),
		d.y * (amp * freq * c),
		-d.y * d.y * (q * s)
	);

	return vec3(d.x * (q * amp * c), amp * s, d.y * (q * amp * c));
}

void vertex() {
	vec3 world_base = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * wave_speed;

	vec3 tangent = vec3(1.0, 0.0, 0.0);
	vec3 binormal = vec3(0.0, 0.0, 1.0);
	vec3 disp = vec3(0.0);

	disp += gerstner_wave(world_base.xz, vec2(1.0, 0.35), wave_steepness, wave_frequency, wave_amplitude * 0.55, t, tangent, binormal);
	disp += gerstner_wave(world_base.xz, vec2(-0.42, 0.91), wave_steepness * 0.75, wave_frequency * 1.48, wave_amplitude * 0.30, t * 1.28, tangent, binormal);
	disp += gerstner_wave(world_base.xz, vec2(0.28, -0.96), wave_steepness * 0.5, wave_frequency * 2.35, wave_amplitude * 0.15, t * 1.72, tangent, binormal);

	VERTEX += disp;
	NORMAL = normalize(cross(binormal, tangent));
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wave_height = disp.y;
}

void fragment() {
	// Reconstruct linear water depth from scene depth buffer
	float raw_depth = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw_depth);
	vec4 view_pos = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view_pos.xyz /= view_pos.w;
	float scene_depth = -view_pos.z;
	float surface_depth = -VERTEX.z;
	float water_depth = max(scene_depth - surface_depth, 0.0);

	// Beer-Lambert absorption across shallow -> mid -> deep ramp
	float absorb = 1.0 - exp(-water_depth * depth_absorption);
	float mid_t = clamp(water_depth / max(mid_blend_depth, 0.001), 0.0, 1.0);
	vec3 water_tint = mix(shallow_color.rgb, mid_color.rgb, smoothstep(0.0, 1.0, mid_t));
	water_tint = mix(water_tint, deep_color.rgb, smoothstep(0.25, 1.0, absorb));

	// Subtle screen-space refraction weighted by shallow depth
	vec2 refract_uv = clamp(SCREEN_UV + NORMAL.xz * refraction_strength * clamp(water_depth * 0.5, 0.0, 1.0), 0.001, 0.999);
	vec3 seabed_col = texture(screen_texture, refract_uv).rgb;
	float opacity = mix(shallow_color.a, deep_color.a, clamp(absorb * 1.15, 0.0, 1.0));
	vec3 base_col = mix(seabed_col * mix(vec3(1.0), shallow_color.rgb * 1.35, 0.45), water_tint, opacity);

	// Schlick Fresnel reflection
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float ndotv = clamp(dot(n, v), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, fresnel_power) * fresnel_strength;
	base_col = mix(base_col, sky_reflect_color, clamp(fresnel, 0.0, 0.85));

	// Stylized sun specular glint
	vec3 l = normalize((VIEW_MATRIX * vec4(normalize(sun_direction), 0.0)).xyz);
	vec3 h = normalize(l + v);
	float spec_raw = pow(max(dot(n, h), 0.0), specular_sharpness);
	float spec_crisp = smoothstep(0.18, 0.62, spec_raw) * 0.65 + spec_raw * 0.35;
	vec3 glint = sun_specular_color * spec_crisp * specular_strength;

	// Subtle sunlit scatter on raised wave crests
	float crest_scatter = smoothstep(0.0, max(wave_amplitude, 0.001), v_wave_height) * 0.14;
	base_col += shallow_color.rgb * crest_scatter;

	ALBEDO = base_col + glint;
	ROUGHNESS = roughness_val;
	SPECULAR = 0.25;
	ALPHA = 1.0;
}
