shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_bark_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_bark_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 bark_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec2 uv_scale = vec2(2.0, 4.0);

varying float v_local_y;

void vertex() {
	v_local_y = VERTEX.y;
}

void fragment() {
	vec2 buv = UV * uv_scale;
	vec3 alb = texture(tex_bark_alb, buv).rgb * bark_tint.rgb;
	// Subtle mossy root-flare darkening & greening near ground base
	float root_moss = 1.0 - smoothstep(0.0, 1.4, v_local_y);
	alb = mix(alb, vec3(0.16, 0.28, 0.12), root_moss * 0.42);

	ALBEDO = alb;
	NORMAL_MAP = texture(tex_bark_nrm, buv).rgb;
	NORMAL_MAP_DEPTH = 1.35;
	ROUGHNESS = 0.90;
	SPECULAR = 0.22;
}
