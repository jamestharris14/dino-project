shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 primary_color : source_color = vec4(0.26, 0.36, 0.24, 1.0);
uniform vec4 underbelly_color : source_color = vec4(0.68, 0.63, 0.50, 1.0);
uniform vec4 pattern_color : source_color = vec4(0.13, 0.17, 0.12, 1.0);
uniform vec4 biolum_color : source_color = vec4(0.20, 0.88, 0.95, 1.0);
uniform int pattern_type = 1; // 0=Countershaded, 1=Tiger Stripes, 2=Apex Rosettes, 3=Diamond Scales, 4=Ember Veins, 5=Reticulated Mosaic
uniform float pattern_intensity : hint_range(0.0, 1.0) = 0.82;
uniform float biolum_strength : hint_range(0.0, 4.0) = 0.0;
uniform float scale_roughness : hint_range(0.2, 0.95) = 0.64;
uniform float hide_wrinkle_relief : hint_range(0.2, 2.5) = 1.0;
uniform float hide_coord_scale : hint_range(0.3, 2.0) = 1.0;

varying vec3 body_pos;
varying vec3 view_pos_v;

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

vec3 hash3v(vec3 p) {
	return vec3(
		hash3(p),
		hash3(p + vec3(19.19, 7.31, 3.73)),
		hash3(p + vec3(5.17, 29.41, 13.97))
	);
}

float noise3(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash3(i + vec3(0,0,0)), hash3(i + vec3(1,0,0)), f.x),
			mix(hash3(i + vec3(0,1,0)), hash3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0,0,1)), hash3(i + vec3(1,0,1)), f.x),
			mix(hash3(i + vec3(0,1,1)), hash3(i + vec3(1,1,1)), f.x), f.y),
		f.z
	);
}

// Fast 3D Voronoi Cellular Distance (x = cell center distance, y = cell border gap d2 - d1)
vec2 voronoi3(vec3 x) {
	vec3 n = floor(x);
	vec3 f = fract(x);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int k = -1; k <= 1; k++) {
		for (int j = -1; j <= 1; j++) {
			for (int i = -1; i <= 1; i++) {
				vec3 g = vec3(float(i), float(j), float(k));
				vec3 o = hash3v(n + g);
				vec3 r = g + (0.14 + 0.72 * o) - f;
				float d = dot(r, r);
				if (d < d1) {
					d2 = d1;
					d1 = d;
				} else if (d < d2) {
					d2 = d;
				}
			}
		}
	}
	return vec2(sqrt(d1), sqrt(d2) - sqrt(d1));
}

void vertex() {
	// UV encodes rest-pose creature-space (forward_y, height_z + lateral_wrap) — 100% seamless across joints!
	if (abs(UV.x) + abs(UV.y) > 0.001) {
		body_pos = vec3(UV.x * 0.37 + UV.y * 0.61, UV.y, UV.x) * hide_coord_scale;
	} else {
		body_pos = VERTEX * hide_coord_scale;
	}
	view_pos_v = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float belly_mask = clamp(COLOR.r, 0.0, 1.0);
	float dorsal_mask = clamp(COLOR.g, 0.0, 1.0);
	float bio_mask = clamp(COLOR.b, 0.0, 1.0);

	// Multi-scale prehistoric reptilian polygonal pavement tubercles, gravity creases & skin mottling
	float micro_scales = noise3(body_pos * 40.0);
	float mid_pebbles = noise3(body_pos * 16.5);
	float poly_tubercle = smoothstep(0.03, 0.24, voronoi3(body_pos * 18.0).y);
	float wrinkle_band = sin(body_pos.z * 22.0 + body_pos.y * 9.0 + mid_pebbles * 4.4) * 0.5 + 0.5;
	float deep_crease = smoothstep(0.18, 0.82, wrinkle_band);
	float macro_mottle = noise3(body_pos * 3.8);

	// Natural countershading + dermal crevice ambient occlusion
	vec3 base_hide = mix(primary_color.rgb, underbelly_color.rgb, smoothstep(0.02, 0.90, belly_mask) * 0.90);
	float dermal_ao = mix(0.84, 1.05, poly_tubercle * 0.65 + deep_crease * 0.35);
	base_hide *= (0.88 + 0.18 * macro_mottle + 0.06 * (micro_scales - 0.5)) * mix(1.0, dermal_ao, clamp(hide_wrinkle_relief * 0.55, 0.2, 1.0));

	// 6 Inheritable Coat Pattern Genes (continuous across neck, torso, tail & limbs!)
	float pat = 0.0;
	if (pattern_type == 1) {
		// Tiger / Raptor vertical flank stripes
		float wave = sin(body_pos.z * 10.5 + body_pos.y * 3.8 + macro_mottle * 3.1);
		pat = smoothstep(0.30, 0.72, wave) * dorsal_mask * (1.0 - belly_mask * 0.9);
	} else if (pattern_type == 2) {
		// Leopard / Canopy Dappled Rosette spots
		float spots = noise3(body_pos * 7.2);
		float ring = 1.0 - smoothstep(0.02, 0.135, abs(spots - 0.57));
		pat = ring * dorsal_mask * (1.0 - belly_mask * 0.82);
	} else if (pattern_type == 3) {
		// Diamond dorsal ridge banding
		float d1 = abs(fract((body_pos.z + body_pos.y) * 3.2) - 0.5);
		float d2 = abs(fract((body_pos.z - body_pos.y) * 3.2) - 0.5);
		pat = smoothstep(0.25, 0.44, min(d1, d2) * 2.0) * dorsal_mask;
	} else if (pattern_type == 4) {
		// Mythic Volcanic / Bioluminescent Vein Filigree
		float vein = abs(noise3(body_pos * 6.2 + vec3(macro_mottle)) - 0.5);
		pat = (1.0 - smoothstep(0.01, 0.075, vein)) * dorsal_mask;
	} else if (pattern_type == 5) {
		// Reticulated Giraffe / Sauropod Polygonal Mosaic Patches + Pale Inter-Patch Channels!
		vec2 cell_v = voronoi3(body_pos * 2.55 + vec3(macro_mottle * 0.58, mid_pebbles * 0.22, macro_mottle * 0.42));
		float patch_interior = smoothstep(0.075, 0.21, cell_v.y);
		float secondary_dapple = 0.76 + 0.24 * noise3(body_pos * 8.5);
		pat = patch_interior * secondary_dapple * smoothstep(0.04, 0.62, dorsal_mask) * (1.0 - belly_mask * 0.86);
	}

	vec3 hide_rgb = mix(base_hide, pattern_color.rgb * (0.86 + 0.24 * macro_mottle), clamp(pat * pattern_intensity, 0.0, 1.0));

	// Screen-space derivative polygonal tubercle & wrinkle normal relief (zero texture memory!)
	float scale_height = poly_tubercle * 0.46 + micro_scales * 0.32 + deep_crease * 0.28 * (1.0 - dorsal_mask * 0.28);
	vec3 dpdx = dFdx(view_pos_v);
	vec3 dpdy = dFdy(view_pos_v);
	float dhdx = dFdx(scale_height);
	float dhdy = dFdy(scale_height);
	vec3 surf_grad = normalize(cross(dpdy, NORMAL)) * dhdx + normalize(cross(NORMAL, dpdx)) * dhdy;
	NORMAL = normalize(NORMAL - surf_grad * (0.021 * hide_wrinkle_relief));

	// Bioluminescent Mutation Glow along crests, frill eyespots, dorsal sails, venom sacs & pattern veins
	float pulse = 0.78 + 0.22 * sin(TIME * 2.8 + body_pos.z * 2.0);
	float active_bio = clamp(bio_mask * 0.78 + (pattern_type == 4 ? pat * 0.85 : pat * 0.24 * bio_mask), 0.0, 1.0);
	float glow = active_bio * biolum_strength * pulse;

	ALBEDO = mix(hide_rgb, biolum_color.rgb, clamp(glow * 0.45, 0.0, 0.85));
	ROUGHNESS = clamp(scale_roughness - poly_tubercle * 0.09 - micro_scales * 0.08 + (1.0 - deep_crease) * 0.06, 0.24, 0.92);
	SPECULAR = 0.38;
	RIM = 0.22;
	RIM_TINT = 0.55;
	EMISSION = biolum_color.rgb * glow;
}
