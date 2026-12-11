shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform bool is_pool = false;
uniform float flow_speed = 0.38;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * vnoise(p);
		p = p * 2.07 + vec2(13.1, 7.7);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Subtle convective magma surface undulation in pools, calm channel flow in streams
	if (is_pool) {
		float swell = sin(v_world_pos.x * 0.55 + TIME * 1.3) * cos(v_world_pos.z * 0.55 - TIME * 1.1) * 0.07;
		VERTEX.y += swell;
	}
}

void fragment() {
	vec2 flow_uv;
	float edge_cool = 0.0;

	if (is_pool) {
		vec2 centered = UV - vec2(0.5);
		float radial = length(centered) * 2.0;
		edge_cool = smoothstep(0.68, 0.98, radial);
		vec2 swirl = vec2(sin(TIME * 0.18 + radial * 2.4), cos(TIME * 0.15 - radial * 2.1)) * 0.22;
		flow_uv = v_world_pos.xz * 0.16 + swirl;
	} else {
		// UV.x = 0..1 across stream width; UV.y increases downhill along stream distance
		float bank_dist = min(UV.x, 1.0 - UV.x) * 2.0; // 0 at banks, 1 at stream center
		edge_cool = smoothstep(0.46, 0.04, bank_dist);
		// Center of the channel flows slightly faster than viscous banks (parabolic magma profile)
		float local_flow = TIME * flow_speed * mix(0.65, 1.05, bank_dist);
		flow_uv = vec2(UV.x * 2.2, UV.y - local_flow);
	}

	float warp = fbm(flow_uv * 1.4 + vec2(0.0, -TIME * 0.08));
	float magma_n = fbm(flow_uv * 2.6 + vec2(warp * 1.35, -warp * 0.85));
	float crack_n = vnoise(flow_uv * 6.5 + vec2(warp * 2.2));

	// Crust mask: dark cooling basalt slag rafts along banks/rims and drifting islands
	float crust = smoothstep(0.54, 0.24, magma_n + (1.0 - edge_cool) * 0.22 - edge_cool * 0.42);
	float incandescent_core = smoothstep(0.48, 0.86, magma_n * 0.72 + crack_n * 0.36) * (1.0 - edge_cool * 0.75);

	vec3 col_crust  = vec3(0.09, 0.05, 0.04);
	vec3 col_crimson = vec3(0.68, 0.11, 0.02);
	vec3 col_orange  = vec3(1.00, 0.36, 0.04);
	vec3 col_yellow  = vec3(1.00, 0.80, 0.22);

	vec3 molten_col = mix(col_crimson, col_orange, smoothstep(0.22, 0.65, magma_n));
	molten_col = mix(molten_col, col_yellow, incandescent_core);
	vec3 alb = mix(molten_col, col_crust, crust);

	ALBEDO = alb;
	ROUGHNESS = mix(0.28, 0.88, crust);
	SPECULAR = mix(0.55, 0.20, crust);

	float emit_strength = mix(2.9, 0.08, crust) + incandescent_core * 1.6;
	EMISSION = molten_col * emit_strength;
}
