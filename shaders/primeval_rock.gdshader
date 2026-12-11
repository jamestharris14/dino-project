shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_rock_alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_rock_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_moss_alb : source_color, filter_linear_mipmap, repeat_enable;

uniform vec4 rock_tint : source_color = vec4(0.92, 0.90, 0.86, 1.0);
uniform float moss_amount = 0.65;
uniform float tex_scale = 0.36;
uniform float water_level = 0.25;

varying vec3 v_world_pos;
varying vec3 v_world_norm;
varying float v_cam_dist;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_cam_dist = length(CAMERA_POSITION_WORLD - v_world_pos);
}

void fragment() {
	// Fast dominant-axis planar projection instead of 6-tap full triplanar!
	vec3 an = abs(v_world_norm);
	vec2 r_uv = v_world_pos.xz;
	if (an.x > an.y && an.x > an.z) {
		r_uv = v_world_pos.zy;
	} else if (an.z > an.y) {
		r_uv = v_world_pos.xy;
	}
	r_uv *= tex_scale;

	vec3 alb = texture(tex_rock_alb, r_uv).rgb * rock_tint.rgb;

	float moss_mask = 0.0;
	if (moss_amount > 0.05 && v_world_norm.y > 0.50 && v_world_pos.z > -68.0) {
		float volc_suppress = smoothstep(-68.0, -48.0, v_world_pos.z);
		moss_mask = smoothstep(0.54, 0.82, v_world_norm.y) * moss_amount * volc_suppress;
		if (moss_mask > 0.02) {
			vec3 moss_col = texture(tex_moss_alb, v_world_pos.xz * 0.45).rgb * vec3(0.75, 1.08, 0.72);
			alb = mix(alb, moss_col, clamp(moss_mask, 0.0, 0.86));
		}
	}

	float wet = 1.0 - smoothstep(-0.1, 0.55, v_world_pos.y - water_level);
	alb *= mix(1.0, 0.52, wet);

	if (v_cam_dist < 46.0) {
		vec2 rn = texture(tex_rock_nrm, r_uv).xy * 2.0 - 1.0;
		float fade = 1.0 - smoothstep(28.0, 46.0, v_cam_dist);
		vec3 wp = normalize(v_world_norm + vec3(rn.x, rn.y * 0.5, rn.y) * (0.45 * fade));
		NORMAL = normalize((VIEW_MATRIX * vec4(wp, 0.0)).xyz);
	}

	ALBEDO = alb;
	ROUGHNESS = mix(mix(0.84, 0.92, moss_mask), 0.25, wet);
	SPECULAR = 0.40;
}
