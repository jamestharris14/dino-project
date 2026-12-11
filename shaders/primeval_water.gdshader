shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;

uniform bool is_waterfall = false;
uniform vec4 shallow_color : source_color = vec4(0.13, 0.58, 0.62, 0.78);
uniform vec4 deep_color : source_color = vec4(0.05, 0.26, 0.38, 0.90);
uniform vec4 foam_color : source_color = vec4(0.88, 0.97, 1.0, 0.95);

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (!is_waterfall) {
		VERTEX.y += sin(TIME * 1.8 + v_world_pos.x * 0.45 + v_world_pos.z * 0.35) * 0.04;
	}
}

void fragment() {
	if (is_waterfall) {
		float y_flow = UV.y * 14.0 - TIME * 9.0;
		float s1 = sin(UV.x * 26.0 + sin(y_flow * 0.7) * 1.8) * 0.5 + 0.5;
		float s2 = cos(UV.x * 48.0 - y_flow * 1.3) * 0.5 + 0.5;
		float foam_mask = clamp(smoothstep(0.32, 0.80, s1 * 0.6 + s2 * 0.45) + smoothstep(0.75, 1.0, UV.y) * 0.55, 0.0, 1.0);
		vec3 wf_col = mix(shallow_color.rgb, foam_color.rgb, foam_mask);
		ALBEDO = wf_col;
		ALPHA = clamp(0.76 + foam_mask * 0.22, 0.0, 0.98);
		ROUGHNESS = 0.22;
		EMISSION = wf_col * 0.16;
	} else {
		// Ultra-fast analytical dual-wave harmonics (replaces 6 expensive hash-noise calls per pixel!)
		vec2 p = v_world_pos.xz;
		float w1 = sin(p.x * 1.35 + p.y * 0.85 + TIME * 1.65);
		float w2 = cos(p.x * 0.75 - p.y * 1.55 + TIME * 1.25);
		float w3 = sin((p.x + p.y) * 2.4 - TIME * 2.1) * 0.5;
		float ripple = (w1 + w2 + w3) * 0.25 + 0.5;

		vec3 w_norm = normalize(vec3((w1 + w3) * 0.075, 1.0, (w2 - w3) * 0.075));
		NORMAL = normalize((VIEW_MATRIX * vec4(w_norm, 0.0)).xyz);

		float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		vec3 water_rgb = mix(shallow_color.rgb, deep_color.rgb, clamp(fresnel * 0.75 + ripple * 0.30, 0.0, 1.0));
		water_rgb = mix(water_rgb, foam_color.rgb, smoothstep(0.84, 0.98, ripple) * 0.22);

		ALBEDO = water_rgb;
		ALPHA = mix(shallow_color.a, deep_color.a, fresnel);
		ROUGHNESS = 0.09;
		METALLIC = 0.12;
		SPECULAR = 0.82;
	}
}
