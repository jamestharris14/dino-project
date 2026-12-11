shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D foliage_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 base_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float wind_strength = 0.16;
uniform float alpha_cut = 0.38;
uniform float fade_dist = 0.0;
uniform bool use_instance_custom = false;

varying vec4 v_inst_tint;
varying float v_tip_factor;

void vertex() {
	v_tip_factor = clamp(1.0 - UV.y, 0.0, 1.0);
	v_inst_tint = use_instance_custom ? INSTANCE_CUSTOM : base_tint;

	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float cam_dist = length(CAMERA_POSITION_WORLD - world_pos);

	// Smoothly sink/shrink ground clutter near outer draw distance so distant grass costs 0 pixel overdraw!
	if (fade_dist > 1.0) {
		float shrink = 1.0 - smoothstep(fade_dist * 0.74, fade_dist, cam_dist);
		VERTEX *= shrink;
	}

	// Only compute wind trig inside 60m where motion is visible
	if (cam_dist < 62.0 && wind_strength > 0.001) {
		float gust = sin(TIME * 2.0 + world_pos.x * 0.32 + world_pos.z * 0.26);
		float flex = v_tip_factor * v_tip_factor;
		VERTEX.x += gust * wind_strength * flex;
		VERTEX.z += gust * (wind_strength * 0.7) * flex;
	}

	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.58));
}

void fragment() {
	vec4 tex_c = texture(foliage_tex, UV);
	if (tex_c.a < alpha_cut) {
		discard;
	}

	vec3 tint_rgb = use_instance_custom ? (v_inst_tint.rgb * 2.1) : base_tint.rgb;
	vec3 col = tex_c.rgb * tint_rgb * mix(0.72, 1.16, v_tip_factor);

	ALBEDO = col;
	ROUGHNESS = 0.70;
	SPECULAR = 0.25;
	BACKLIGHT = col * vec3(0.58, 0.68, 0.30);

	if (use_instance_custom && v_inst_tint.a > 0.5) {
		EMISSION = vec3(0.10, 0.85, 0.95) * v_tip_factor * (v_inst_tint.a - 0.5) * 1.5;
	}
}
