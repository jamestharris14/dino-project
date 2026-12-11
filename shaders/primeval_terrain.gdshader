shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_grass_alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_grass_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_duff_alb  : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_duff_nrm  : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_sand_alb  : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_sand_nrm  : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_rock_alb  : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_rock_nrm  : hint_normal, filter_linear_mipmap, repeat_enable;

uniform float water_level = 0.25;

varying vec3 v_world_pos;
varying vec3 v_world_norm;
varying vec4 v_biome;
varying vec2 v_extra;
varying float v_cam_dist;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec2 rot_uv(vec2 uv) {
	return vec2(uv.x * 0.8139 - uv.y * 0.5810, uv.x * 0.5810 + uv.y * 0.8139);
}

vec3 sample_antitile_alb(sampler2D tex, vec2 xz, float scale, float macro_n) {
	vec3 near_s = texture(tex, xz * scale).rgb;
	vec3 far_s  = texture(tex, rot_uv(xz * (scale * 0.23))).rgb;
	return mix(near_s, far_s, 0.38 + 0.24 * macro_n);
}

// Organic height-dithered ecotone blend: soil/duff/sand/ash creeps into micro-hollows before overtaking grassy knolls!
float ecotone_splat(float weight, float detail_n) {
	if (weight <= 0.001) return 0.0;
	if (weight >= 0.999) return 1.0;
	return clamp(smoothstep(0.0, 1.0, weight + (detail_n - 0.5) * 0.38 * sin(weight * 3.14159)), 0.0, 1.0);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_cam_dist = length(CAMERA_POSITION_WORLD - v_world_pos);
	v_biome = COLOR;
	v_extra = UV;
}

void fragment() {
	vec2 xz = v_world_pos.xz;
	float n_macro = vnoise(xz * 0.026);
	float n_patch = vnoise(xz * 0.14 + vec2(n_macro * 2.2));
	float up_dot = clamp(v_world_norm.y, 0.0, 1.0);
	float cliff_mask = 1.0 - smoothstep(0.54, 0.82, up_dot);
	bool close_detail = (v_cam_dist < 46.0);

	float w_red  = ecotone_splat(clamp(v_biome.r, 0.0, 1.0), n_patch);
	float raw_volc = clamp(v_biome.g, 0.0, 1.0);
	float w_volc = ecotone_splat(raw_volc, n_patch);
	float w_grot = ecotone_splat(clamp(v_biome.b, 0.0, 1.0), n_patch);
	float w_coast = ecotone_splat(clamp(v_biome.a, 0.0, 1.0), n_patch);
	float trail_w = clamp(v_extra.x, 0.0, 1.0);
	// UV.y > 0 encodes Southern Alpine Snowpack weight; UV.y < 0 encodes Carved Lava-Channel Bank Heat!
	float raw_snow = clamp(v_extra.y, 0.0, 1.0);
	float w_snow = ecotone_splat(raw_snow, n_patch);
	float w_lava_bank = clamp(-v_extra.y, 0.0, 1.0);

	float shore_h = v_world_pos.y - water_level;
	float beach_factor = clamp(1.0 - smoothstep(0.15, 1.55 + w_coast * 3.4, shore_h), 0.0, 1.0) * (1.0 - w_volc * 0.80) * (1.0 - w_snow * 0.88);
	beach_factor = ecotone_splat(beach_factor, n_patch);
	float wet_zone = 1.0 - smoothstep(-0.15, 0.65, shore_h);

	vec3 final_alb = vec3(0.22, 0.36, 0.14);
	vec2 detail_n_xy = vec2(0.0);

	if (cliff_mask < 0.985) {
		vec3 flat_alb = sample_antitile_alb(tex_grass_alb, xz, 0.34, n_macro);
		// Subtle warm coastal jungle tint south, cool emerald meadow central, dry golden savanna heading north!
		vec3 grass_tint = mix(vec3(0.88, 0.97, 0.84), vec3(1.10, 1.06, 0.88), n_macro);
		grass_tint = mix(grass_tint, vec3(0.95, 1.08, 0.78), w_coast * 0.55);
		float dry_savanna = smoothstep(0.03, 0.48, raw_volc);
		grass_tint = mix(grass_tint, vec3(1.26, 1.06, 0.68), dry_savanna);
		// Subalpine frost-bitten silver-sage meadow transition approaching Frostpeak!
		float subalpine_frost = smoothstep(0.02, 0.46, raw_snow);
		grass_tint = mix(grass_tint, vec3(0.76, 0.90, 0.94), subalpine_frost);
		flat_alb *= grass_tint;

		if (close_detail) {
			detail_n_xy = texture(tex_grass_nrm, xz * 0.34).xy * 2.0 - 1.0;
		}

		float need_duff = max(max(w_red, w_grot), max(trail_w, dry_savanna * 0.65));
		if (need_duff > 0.01) {
			vec3 duff_alb = sample_antitile_alb(tex_duff_alb, xz, 0.36, n_macro);
			// Redwood needle & humus forest floor transition
			if (w_red > 0.01) {
				flat_alb = mix(flat_alb, duff_alb * vec3(1.04, 0.94, 0.86), w_red * 0.92);
				if (close_detail) {
					vec2 dn = texture(tex_duff_nrm, xz * 0.36).xy * 2.0 - 1.0;
					detail_n_xy = mix(detail_n_xy, dn, w_red);
				}
			}
			// Foothill scrubland earth transition before entering volcanic badlands!
			float foothill_earth = smoothstep(0.10, 0.52, w_volc) * (1.0 - smoothstep(0.52, 0.88, w_volc));
			if (foothill_earth > 0.01) {
				flat_alb = mix(flat_alb, duff_alb * vec3(0.92, 0.82, 0.68), foothill_earth * 0.82);
			}
			// Damp mossy cyan-tinted grotto floor transition
			if (w_grot > 0.01) {
				flat_alb = mix(flat_alb, duff_alb * vec3(0.46, 0.84, 0.96), w_grot);
			}
			if (trail_w > 0.01) {
				vec3 sand_tr = texture(tex_sand_alb, xz * 0.38).rgb;
				vec3 trail_alb = mix(duff_alb * vec3(1.12, 0.98, 0.84), sand_tr * vec3(0.68, 0.62, 0.54), 0.55);
				flat_alb = mix(flat_alb, trail_alb, trail_w * 0.85);
			}
		}

		// Deep Volcanic Ash -> Basalt Obsidian transition only in the upper half of w_volc
		float deep_volc = smoothstep(0.28, 0.86, w_volc);
		if (deep_volc > 0.01) {
			vec3 volc_rock = sample_antitile_alb(tex_rock_alb, xz, 0.24, n_macro) * vec3(0.37, 0.34, 0.33);
			flat_alb = mix(flat_alb, volc_rock, deep_volc);
		}

		if (beach_factor > 0.01) {
			vec3 sand_alb = sample_antitile_alb(tex_sand_alb, xz, 0.38, n_macro);
			sand_alb *= mix(vec3(1.0), vec3(0.54, 0.50, 0.44), wet_zone);
			flat_alb = mix(flat_alb, sand_alb, beach_factor);
			if (close_detail) {
				vec2 sn = texture(tex_sand_nrm, xz * 0.38).xy * 2.0 - 1.0;
				detail_n_xy = mix(detail_n_xy, sn, beach_factor);
			}
		}
		final_alb = flat_alb;
	}

	if (cliff_mask > 0.015) {
		float r_scale = 0.16;
		vec2 cliff_uv = (abs(v_world_norm.x) > abs(v_world_norm.z)) ? v_world_pos.zy : v_world_pos.xy;
		vec3 cliff_alb = texture(tex_rock_alb, cliff_uv * r_scale).rgb;
		float strata = sin(v_world_pos.y * 1.85 + n_macro * 3.5) * 0.5 + 0.5;
		cliff_alb *= mix(0.80, 1.18, strata);
		cliff_alb = mix(cliff_alb, cliff_alb * vec3(0.92, 0.84, 0.76), w_red * 0.45);
		cliff_alb = mix(cliff_alb, cliff_alb * vec3(0.42, 0.40, 0.42), smoothstep(0.25, 0.85, w_volc));
		// Frost-streaked cold alpine granite on steep snowy mountain crags
		cliff_alb = mix(cliff_alb, cliff_alb * vec3(0.74, 0.83, 0.94) + vec3(0.10, 0.13, 0.18), w_snow * 0.82);
		final_alb = mix(final_alb, cliff_alb, cliff_mask);

		if (close_detail) {
			vec2 cn = texture(tex_rock_nrm, cliff_uv * r_scale).xy * 2.0 - 1.0;
			detail_n_xy = mix(detail_n_xy, cn, cliff_mask);
		}
	}

	if (close_detail) {
		float fade_n = 1.0 - smoothstep(28.0, 46.0, v_cam_dist);
		vec3 wp = normalize(v_world_norm + vec3(detail_n_xy.x, 0.0, detail_n_xy.y) * (0.42 * fade_n));
		NORMAL = normalize((VIEW_MATRIX * vec4(wp, 0.0)).xyz);
	}

	// Crisp wind-drifted Alpine Snowpack blankets flat & moderate slopes while sheer granite cliffs shed snow!
	float snow_cover = w_snow * (1.0 - smoothstep(0.40, 0.84, cliff_mask));
	if (snow_cover > 0.01) {
		vec3 snow_alb = mix(vec3(0.82, 0.89, 0.97), vec3(0.96, 0.98, 1.00), n_patch * 0.65 + n_macro * 0.35);
		final_alb = mix(final_alb, snow_alb, snow_cover);
	}

	// Scorched obsidian basalt banks immediately bordering carved lava streams & magma pools
	if (w_lava_bank > 0.01) {
		final_alb = mix(final_alb, vec3(0.08, 0.06, 0.06), smoothstep(0.04, 0.78, w_lava_bank) * 0.88);
	}

	ALBEDO = final_alb;
	float base_rough = mix(0.88 - cliff_mask * 0.10 - trail_w * 0.08, 0.24, wet_zone * beach_factor);
	ROUGHNESS = mix(base_rough, 0.46, snow_cover);
	SPECULAR = mix(0.35, 0.48, snow_cover);

	vec3 emit = vec3(0.0);
	// Heat glow ONLY on carved rocky channel banks & pool rims immediately touching actual molten lava!
	if (w_lava_bank > 0.02) {
		float rim_heat = pow(w_lava_bank, 1.65) * (0.68 + 0.32 * n_patch);
		emit += vec3(1.0, 0.26, 0.03) * rim_heat * 2.65;
	}
	if (w_grot > 0.22) {
		float bv = smoothstep(0.76, 0.89, vnoise(xz * 0.68)) * w_grot;
		emit += vec3(0.18, 0.75, 0.98) * bv * 1.5;
	}
	EMISSION = emit;
}
