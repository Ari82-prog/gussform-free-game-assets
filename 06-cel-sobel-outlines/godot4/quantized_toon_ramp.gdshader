// Gussform — Quantized 3-Band Toon Ramp Shader (Godot 4 Spatial)
// 3-band quantized cel-shading with crisp shadow terminator, warm/cool hue-shifted
// shadow tinting, stepped Blinn-Phong specular, and view-dependent Fresnel rim light.
// Zero external textures required.
// License: Gussform Royalty-Free Commercial License.

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_toon, specular_toon;

group_uniforms surface_palette;
uniform vec3 albedo_color : source_color = vec3(0.851, 0.306, 0.204);
uniform vec3 shadow_tint_cool : source_color = vec3(0.180, 0.267, 0.400);
uniform vec3 midtone_tint_warm : source_color = vec3(0.902, 0.663, 0.302);
uniform vec3 rim_color : source_color = vec3(1.000, 0.965, 0.878);

group_uniforms cel_bands;
uniform float band1_threshold : hint_range(-0.5, 0.5, 0.01) = 0.12;
uniform float band2_threshold : hint_range(0.1, 0.9, 0.01) = 0.56;
uniform float terminator_softness : hint_range(0.002, 0.2, 0.002) = 0.025;
uniform float shadow_tint_mix : hint_range(0.0, 1.0, 0.01) = 0.62;
uniform float midtone_tint_mix : hint_range(0.0, 1.0, 0.01) = 0.22;

group_uniforms rim_and_specular;
uniform float rim_threshold : hint_range(0.1, 0.95, 0.01) = 0.58;
uniform float rim_power : hint_range(1.0, 8.0, 0.1) = 3.2;
uniform float rim_strength : hint_range(0.0, 1.5, 0.01) = 0.78;
uniform float specular_threshold : hint_range(0.5, 0.99, 0.005) = 0.86;
uniform float specular_strength : hint_range(0.0, 1.5, 0.01) = 0.45;

void fragment() {
	ALBEDO = albedo_color;
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
}

void light() {
	vec3 n = normalize(NORMAL);
	vec3 l = normalize(LIGHT);
	vec3 v = normalize(VIEW);

	float ndotl = dot(n, l);
	float atten_ndotl = ndotl * ATTENUATION;

	// 3-band quantized cel ramp (Deep Shadow -> Warm Midtone -> Sunlit Key)
	float soft = max(terminator_softness, 0.001);
	float mid_mask = smoothstep(band1_threshold - soft, band1_threshold + soft, atten_ndotl);
	float lit_mask = smoothstep(band2_threshold - soft, band2_threshold + soft, atten_ndotl);

	// Hue-shifted shadow & midtone colors instead of flat greyscale dimming
	vec3 deep_col = mix(ALBEDO * 0.34, ALBEDO * shadow_tint_cool * 1.15, shadow_tint_mix);
	vec3 mid_col  = mix(ALBEDO * 0.78, ALBEDO * mix(vec3(1.0), midtone_tint_warm, 0.55), midtone_tint_mix);
	vec3 lit_col  = ALBEDO * 1.06;

	vec3 cel_col = mix(deep_col, mid_col, mid_mask);
	cel_col = mix(cel_col, lit_col, lit_mask);

	// Hard-edged Blinn-Phong stylized specular highlight
	vec3 half_vec = normalize(l + v);
	float ndoth = max(dot(n, half_vec), 0.0);
	float spec_band = smoothstep(specular_threshold - soft, specular_threshold + soft, ndoth) * lit_mask;
	vec3 spec_contrib = rim_color * spec_band * specular_strength;

	// View-dependent Fresnel rim light gated toward the lit hemisphere
	float fresnel = pow(clamp(1.0 - max(dot(n, v), 0.0), 0.0, 1.0), rim_power);
	float rim_gate = smoothstep(-0.15, 0.35, ndotl);
	float rim_band = smoothstep(rim_threshold - soft * 1.5, rim_threshold + soft * 1.5, fresnel * rim_gate);
	vec3 rim_contrib = rim_color * rim_band * rim_strength * ATTENUATION;

	DIFFUSE_LIGHT += (cel_col + rim_contrib) * LIGHT_COLOR / PI;
	SPECULAR_LIGHT += spec_contrib * LIGHT_COLOR / PI;
}
