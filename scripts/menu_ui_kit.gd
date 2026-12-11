extends RefCounted
class_name MenuUIKit

# ==============================================================================
# AAA EXPEDITION MENU THEME, PROCEDURAL VECTOR ICONOGRAPHY & ARCHITECTURAL BLADES
# ==============================================================================

const COL_BG_DEEP := Color(0.035, 0.052, 0.066, 0.95)
const COL_BG_GLASS := Color(0.048, 0.072, 0.090, 0.92)
const COL_BG_CARD := Color(0.068, 0.098, 0.118, 0.94)
const COL_BG_INPUT := Color(0.042, 0.062, 0.078, 0.96)

const COL_BORDER_SUBTLE := Color(0.23, 0.31, 0.35, 0.65)
const COL_BORDER_JADE := Color(0.32, 0.76, 0.64, 0.88)
const COL_BORDER_GOLD := Color(0.88, 0.70, 0.34, 0.96)

const COL_TEXT_PRIMARY := Color("#f4f1e8")
const COL_TEXT_GOLD := Color("#ecc26c")
const COL_TEXT_JADE := Color("#74e6c4")
const COL_TEXT_MUTED := Color("#93aba4")
const COL_TEXT_DIM := Color("#627873")

static var _cached_theme: Theme = null
static var _slider_knob_nrm: ImageTexture = null
static var _slider_knob_hov: ImageTexture = null
static var _title_scrim_shader: Shader = null
static var _loader_bg_shader: Shader = null

static func get_expedition_theme() -> Theme:
	if _cached_theme != null:
		return _cached_theme

	var th := Theme.new()

	# 1. Global Button Styles (Replaces all raw Godot default gray boxes)
	var btn_nrm := StyleBoxFlat.new()
	btn_nrm.bg_color = Color(0.075, 0.108, 0.130, 0.94)
	btn_nrm.border_color = Color(0.24, 0.34, 0.38, 0.78)
	btn_nrm.set_border_width_all(1)
	btn_nrm.border_width_left = 2
	btn_nrm.set_corner_radius_all(5)
	btn_nrm.content_margin_left = 14
	btn_nrm.content_margin_right = 14
	btn_nrm.content_margin_top = 7
	btn_nrm.content_margin_bottom = 7
	btn_nrm.shadow_color = Color(0.0, 0.0, 0.0, 0.28)
	btn_nrm.shadow_size = 3
	btn_nrm.shadow_offset = Vector2(0, 2)

	var btn_hov := StyleBoxFlat.new()
	btn_hov.bg_color = Color(0.115, 0.165, 0.192, 0.98)
	btn_hov.border_color = COL_BORDER_GOLD
	btn_hov.set_border_width_all(1)
	btn_hov.border_width_left = 3
	btn_hov.set_corner_radius_all(5)
	btn_hov.content_margin_left = 14
	btn_hov.content_margin_right = 14
	btn_hov.content_margin_top = 7
	btn_hov.content_margin_bottom = 7
	btn_hov.shadow_color = Color(0.0, 0.0, 0.0, 0.36)
	btn_hov.shadow_size = 4
	btn_hov.shadow_offset = Vector2(0, 2)

	var btn_prs := StyleBoxFlat.new()
	btn_prs.bg_color = Color(0.150, 0.215, 0.235, 1.0)
	btn_prs.border_color = Color(0.96, 0.80, 0.44, 1.0)
	btn_prs.set_border_width_all(1)
	btn_prs.border_width_left = 3
	btn_prs.set_corner_radius_all(5)
	btn_prs.content_margin_left = 14
	btn_prs.content_margin_right = 14
	btn_prs.content_margin_top = 8
	btn_prs.content_margin_bottom = 6

	var btn_dis := StyleBoxFlat.new()
	btn_dis.bg_color = Color(0.052, 0.072, 0.086, 0.62)
	btn_dis.border_color = Color(0.16, 0.22, 0.24, 0.45)
	btn_dis.set_border_width_all(1)
	btn_dis.set_corner_radius_all(5)
	btn_dis.content_margin_left = 14
	btn_dis.content_margin_right = 14
	btn_dis.content_margin_top = 7
	btn_dis.content_margin_bottom = 7

	var btn_foc := StyleBoxFlat.new()
	btn_foc.bg_color = Color(0, 0, 0, 0)
	btn_foc.border_color = Color(0.88, 0.70, 0.34, 0.55)
	btn_foc.set_border_width_all(1)
	btn_foc.set_corner_radius_all(5)

	th.set_stylebox("normal", "Button", btn_nrm)
	th.set_stylebox("hover", "Button", btn_hov)
	th.set_stylebox("pressed", "Button", btn_prs)
	th.set_stylebox("disabled", "Button", btn_dis)
	th.set_stylebox("focus", "Button", btn_foc)
	th.set_color("font_color", "Button", COL_TEXT_PRIMARY)
	th.set_color("font_hover_color", "Button", Color("#fff8e6"))
	th.set_color("font_pressed_color", "Button", COL_TEXT_GOLD)
	th.set_color("font_focus_color", "Button", COL_TEXT_PRIMARY)
	th.set_color("font_disabled_color", "Button", Color(0.46, 0.55, 0.54, 0.72))
	th.set_font_size("font_size", "Button", 14)

	# OptionButton inherits matching clean slate styling
	th.set_stylebox("normal", "OptionButton", btn_nrm)
	th.set_stylebox("hover", "OptionButton", btn_hov)
	th.set_stylebox("pressed", "OptionButton", btn_prs)
	th.set_stylebox("disabled", "OptionButton", btn_dis)
	th.set_stylebox("focus", "OptionButton", btn_foc)
	th.set_color("font_color", "OptionButton", COL_TEXT_PRIMARY)
	th.set_color("font_hover_color", "OptionButton", Color("#fff8e6"))

	# 2. LineEdit Styles
	var le_nrm := StyleBoxFlat.new()
	le_nrm.bg_color = COL_BG_INPUT
	le_nrm.border_color = Color(0.24, 0.35, 0.38, 0.82)
	le_nrm.set_border_width_all(1)
	le_nrm.set_corner_radius_all(5)
	le_nrm.content_margin_left = 12
	le_nrm.content_margin_right = 12
	le_nrm.content_margin_top = 6
	le_nrm.content_margin_bottom = 6

	var le_foc := le_nrm.duplicate() as StyleBoxFlat
	le_foc.border_color = COL_BORDER_GOLD
	th.set_stylebox("normal", "LineEdit", le_nrm)
	th.set_stylebox("focus", "LineEdit", le_foc)
	th.set_color("font_color", "LineEdit", COL_TEXT_PRIMARY)
	th.set_color("font_placeholder_color", "LineEdit", COL_TEXT_DIM)

	# 3. HSlider Styles (Smooth metallic-gold circular thumb + glowing fill track)
	_ensure_slider_knobs()
	var sl_track := StyleBoxFlat.new()
	sl_track.bg_color = Color(0.035, 0.052, 0.066, 0.96)
	sl_track.border_color = Color(0.20, 0.29, 0.33, 0.80)
	sl_track.set_border_width_all(1)
	sl_track.set_corner_radius_all(3)
	sl_track.content_margin_top = 3
	sl_track.content_margin_bottom = 3

	var sl_fill := StyleBoxFlat.new()
	sl_fill.bg_color = Color(0.32, 0.76, 0.64, 0.95)
	sl_fill.set_corner_radius_all(3)
	sl_fill.content_margin_top = 3
	sl_fill.content_margin_bottom = 3

	var sl_fill_hov := StyleBoxFlat.new()
	sl_fill_hov.bg_color = Color(0.88, 0.70, 0.34, 0.98)
	sl_fill_hov.set_corner_radius_all(3)
	sl_fill_hov.content_margin_top = 3
	sl_fill_hov.content_margin_bottom = 3

	th.set_stylebox("slider", "HSlider", sl_track)
	th.set_stylebox("grabber_area", "HSlider", sl_fill)
	th.set_stylebox("grabber_area_highlight", "HSlider", sl_fill_hov)
	th.set_icon("grabber", "HSlider", _slider_knob_nrm)
	th.set_icon("grabber_highlight", "HSlider", _slider_knob_hov)

	# 4. ProgressBar Styles (Sleek architectural loading & XP tracks)
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = Color(0.035, 0.055, 0.070, 0.96)
	pb_bg.border_color = Color(0.24, 0.34, 0.38, 0.80)
	pb_bg.set_border_width_all(1)
	pb_bg.set_corner_radius_all(3)

	var pb_fill := StyleBoxFlat.new()
	pb_fill.bg_color = Color(0.86, 0.68, 0.32, 0.96)
	pb_fill.border_color = Color(0.98, 0.88, 0.58, 0.95)
	pb_fill.set_border_width_all(1)
	pb_fill.set_corner_radius_all(3)

	th.set_stylebox("background", "ProgressBar", pb_bg)
	th.set_stylebox("fill", "ProgressBar", pb_fill)

	# 5. Slim Unobtrusive ScrollBars
	var sb_scroll := StyleBoxFlat.new()
	sb_scroll.bg_color = Color(0.03, 0.05, 0.06, 0.55)
	sb_scroll.set_corner_radius_all(3)
	sb_scroll.content_margin_left = 3
	sb_scroll.content_margin_right = 3

	var sb_grab := StyleBoxFlat.new()
	sb_grab.bg_color = Color(0.26, 0.40, 0.40, 0.80)
	sb_grab.set_corner_radius_all(3)

	var sb_grab_hov := StyleBoxFlat.new()
	sb_grab_hov.bg_color = COL_BORDER_GOLD
	sb_grab_hov.set_corner_radius_all(3)

	th.set_stylebox("scroll", "VScrollBar", sb_scroll)
	th.set_stylebox("grabber", "VScrollBar", sb_grab)
	th.set_stylebox("grabber_highlight", "VScrollBar", sb_grab_hov)
	th.set_stylebox("grabber_pressed", "VScrollBar", sb_grab_hov)

	_cached_theme = th
	return th

static func _ensure_slider_knobs() -> void:
	if _slider_knob_nrm != null:
		return
	_slider_knob_nrm = _make_knob_tex(Color(0.84, 0.94, 0.90, 1.0), Color(0.32, 0.78, 0.66, 1.0))
	_slider_knob_hov = _make_knob_tex(Color(1.0, 0.95, 0.80, 1.0), Color(0.94, 0.74, 0.34, 1.0))

static func _make_knob_tex(core_col: Color, ring_col: Color) -> ImageTexture:
	var sz := 18
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := Vector2(float(sz - 1) * 0.5, float(sz - 1) * 0.5)
	for y in range(sz):
		for x in range(sz):
			var d := Vector2(float(x), float(y)).distance_to(c)
			var col := Color(0, 0, 0, 0)
			if d <= 8.2:
				var edge_aa := clampf(8.2 - d, 0.0, 1.0)
				if d > 6.2:
					col = Color(0.04, 0.07, 0.09, 0.95 * edge_aa)
				elif d > 3.8:
					col = ring_col
				else:
					col = core_col
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

static func style_hero_button(btn: Button, gold_primary := true) -> void:
	var nrm := StyleBoxFlat.new()
	nrm.bg_color = Color(0.17, 0.14, 0.07, 0.96) if gold_primary else Color(0.08, 0.18, 0.15, 0.96)
	nrm.border_color = Color(0.90, 0.72, 0.34, 0.96) if gold_primary else Color(0.36, 0.84, 0.68, 0.94)
	nrm.set_border_width_all(1)
	nrm.border_width_left = 4
	nrm.set_corner_radius_all(5)
	nrm.content_margin_left = 18
	nrm.content_margin_right = 18
	nrm.content_margin_top = 9
	nrm.content_margin_bottom = 9
	nrm.shadow_color = Color(0.0, 0.0, 0.0, 0.38)
	nrm.shadow_size = 5
	nrm.shadow_offset = Vector2(0, 2)

	var hov := nrm.duplicate() as StyleBoxFlat
	hov.bg_color = Color(0.25, 0.20, 0.09, 1.0) if gold_primary else Color(0.12, 0.25, 0.21, 1.0)
	hov.border_color = Color(1.0, 0.85, 0.46, 1.0) if gold_primary else Color(0.56, 0.96, 0.80, 1.0)

	var prs := hov.duplicate() as StyleBoxFlat
	prs.bg_color = Color(0.30, 0.24, 0.11, 1.0) if gold_primary else Color(0.15, 0.30, 0.25, 1.0)

	btn.add_theme_stylebox_override("normal", nrm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", prs)
	btn.add_theme_color_override("font_color", Color("#fff5dc") if gold_primary else Color("#eafff5"))
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))

static func style_pill_option(btn: Button, active: bool, gold_accent := false) -> void:
	var nrm := StyleBoxFlat.new()
	if active:
		nrm.bg_color = Color(0.19, 0.15, 0.08, 0.97) if gold_accent else Color(0.10, 0.20, 0.18, 0.97)
		nrm.border_color = COL_BORDER_GOLD if gold_accent else COL_BORDER_JADE
		nrm.set_border_width_all(1)
		nrm.border_width_bottom = 2
	else:
		nrm.bg_color = Color(0.055, 0.078, 0.095, 0.90)
		nrm.border_color = Color(0.20, 0.27, 0.30, 0.65)
		nrm.set_border_width_all(1)
	nrm.set_corner_radius_all(4)
	nrm.content_margin_left = 12
	nrm.content_margin_right = 12
	nrm.content_margin_top = 6
	nrm.content_margin_bottom = 6

	var hov := nrm.duplicate() as StyleBoxFlat
	if not active:
		hov.bg_color = Color(0.095, 0.135, 0.160, 0.96)
		hov.border_color = Color(0.56, 0.66, 0.64, 0.85)

	btn.add_theme_stylebox_override("normal", nrm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", nrm)
	btn.add_theme_color_override("font_color", (COL_TEXT_GOLD if gold_accent else Color("#bffae2")) if active else COL_TEXT_MUTED)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff") if active else COL_TEXT_PRIMARY)
	btn.add_theme_font_size_override("font_size", 13)

static func make_glass_panel_style(bg := COL_BG_GLASS, border := COL_BORDER_SUBTLE, pad := 20, radius := 8, top_accent := false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	if top_accent:
		sb.border_width_top = 2
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	return sb

static func get_title_scrim_material() -> ShaderMaterial:
	if _title_scrim_shader == null:
		_title_scrim_shader = Shader.new()
		_title_scrim_shader.code = """
shader_type canvas_item;
uniform float drawer_dim : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV;
	// Smooth cubic left-to-right obsidian atmospheric gradient leaving right vista crystal clear
	float left_fade = 1.0 - smoothstep(0.06, 0.54, uv.x);
	left_fade = left_fade * left_fade * (3.0 - 2.0 * left_fade);
	float top_vig = (1.0 - smoothstep(0.0, 0.11, uv.y)) * 0.42;
	float bot_vig = smoothstep(0.86, 1.0, uv.y) * 0.68;
	float drawer_tint = smoothstep(0.24, 0.45, uv.x) * (1.0 - smoothstep(0.76, 0.98, uv.x)) * drawer_dim * 0.46;
	float alpha = clamp(max(left_fade * 0.90, max(top_vig, bot_vig)) + drawer_tint, 0.0, 0.94);
	vec3 col = mix(vec3(0.022, 0.038, 0.050), vec3(0.014, 0.024, 0.032), uv.y);
	COLOR = vec4(col, alpha);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = _title_scrim_shader
	return mat

static func get_loader_backdrop_material() -> ShaderMaterial:
	if _loader_bg_shader == null:
		_loader_bg_shader = Shader.new()
		_loader_bg_shader.code = """
shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	vec2 d = (uv - vec2(0.5, 0.44)) * vec2(1.35, 1.0);
	float rad = clamp(length(d), 0.0, 1.2);
	vec3 center_c = vec3(0.055, 0.092, 0.112);
	vec3 edge_c = vec3(0.018, 0.030, 0.040);
	vec3 col = mix(center_c, edge_c, smoothstep(0.0, 0.95, rad));
	// Subtle warm amber horizon glow near bottom progress bar
	float glow = exp(-pow((uv.y - 0.84) * 9.0, 2.0)) * (1.0 - abs(uv.x - 0.5) * 1.4);
	col += vec3(0.07, 0.05, 0.02) * max(glow, 0.0);
	COLOR = vec4(col, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = _loader_bg_shader
	return mat

# ==============================================================================
# ANTI-ALIASED VECTOR ICON DRAWING PRIMITIVES (Zero Font/Emoji Dependencies!)
# ==============================================================================
static func draw_vector_glyph(canvas: CanvasItem, kind: String, center: Vector2, radius: float, col: Color) -> void:
	var r := radius
	match kind:
		"play", "resume":
			var pts := PackedVector2Array([
				center + Vector2(-r * 0.45, -r * 0.62),
				center + Vector2(r * 0.68, 0.0),
				center + Vector2(-r * 0.45, r * 0.62),
			])
			canvas.draw_colored_polygon(pts, col)
			if kind == "resume":
				canvas.draw_arc(center, r * 0.98, 0.0, TAU, 28, Color(col.r, col.g, col.b, col.a * 0.45), 1.6, true)
		"compass":
			canvas.draw_arc(center, r * 0.88, 0.0, TAU, 28, Color(col.r, col.g, col.b, col.a * 0.65), 1.6, true)
			var north := PackedVector2Array([
				center + Vector2(0.0, -r * 0.72),
				center + Vector2(r * 0.24, 0.0),
				center + Vector2(-r * 0.24, 0.0),
			])
			var south := PackedVector2Array([
				center + Vector2(0.0, r * 0.72),
				center + Vector2(r * 0.24, 0.0),
				center + Vector2(-r * 0.24, 0.0),
			])
			canvas.draw_colored_polygon(north, col)
			canvas.draw_colored_polygon(south, Color(col.r, col.g, col.b, col.a * 0.42))
			canvas.draw_circle(center, 1.6, Color(0.04, 0.06, 0.08, 0.95))
		"load", "save":
			var rect_pts := PackedVector2Array([
				center + Vector2(-r * 0.78, -r * 0.58),
				center + Vector2(-r * 0.16, -r * 0.58),
				center + Vector2(r * 0.04, -r * 0.36),
				center + Vector2(r * 0.78, -r * 0.36),
				center + Vector2(r * 0.78, r * 0.64),
				center + Vector2(-r * 0.78, r * 0.64),
				center + Vector2(-r * 0.78, -r * 0.58),
			])
			canvas.draw_polyline(rect_pts, col, 1.8, true)
			var dir_y := -1.0 if kind == "load" else 1.0
			canvas.draw_line(center + Vector2(0, r * 0.42), center + Vector2(0, -r * 0.12), col, 1.8, true)
			var tip := center + Vector2(0, -r * 0.14 if dir_y < 0.0 else r * 0.44)
			canvas.draw_line(tip, tip + Vector2(-r * 0.26, -dir_y * r * 0.24), col, 1.8, true)
			canvas.draw_line(tip, tip + Vector2(r * 0.26, -dir_y * r * 0.24), col, 1.8, true)
		"settings", "controls":
			var ys := [-r * 0.52, 0.0, r * 0.52]
			var xs := [-r * 0.28, r * 0.32, -r * 0.10]
			for i in range(3):
				var y: float = ys[i]
				var kx: float = xs[i]
				canvas.draw_line(center + Vector2(-r * 0.78, y), center + Vector2(r * 0.78, y), Color(col.r, col.g, col.b, col.a * 0.55), 1.7, true)
				canvas.draw_circle(center + Vector2(kx, y), 2.7, col)
		"quit":
			canvas.draw_arc(center, r * 0.76, -PI * 0.28, PI * 1.28, 24, col, 1.9, true)
			canvas.draw_line(center + Vector2(0, -r * 0.86), center + Vector2(0, -r * 0.05), col, 2.0, true)
		"shield":
			var sh := PackedVector2Array([
				center + Vector2(0.0, -r * 0.86),
				center + Vector2(r * 0.72, -r * 0.54),
				center + Vector2(r * 0.62, r * 0.18),
				center + Vector2(0.0, r * 0.86),
				center + Vector2(-r * 0.62, r * 0.18),
				center + Vector2(-r * 0.72, -r * 0.54),
				center + Vector2(0.0, -r * 0.86),
			])
			canvas.draw_colored_polygon(sh.slice(0, 6), Color(col.r, col.g, col.b, col.a * 0.16))
			canvas.draw_polyline(sh, col, 1.9, true)
			canvas.draw_line(center + Vector2(-r * 0.28, r * 0.02), center + Vector2(-r * 0.05, r * 0.26), col, 2.0, true)
			canvas.draw_line(center + Vector2(-r * 0.05, r * 0.26), center + Vector2(r * 0.34, -r * 0.22), col, 2.0, true)
		"beacon":
			# Skyward beacon pillar + supply chest base
			canvas.draw_line(center + Vector2(0, r * 0.18), center + Vector2(0, -r * 0.86), col, 2.0, true)
			canvas.draw_arc(center + Vector2(0, -r * 0.58), r * 0.34, -PI * 0.85, -PI * 0.15, 14, Color(col.r, col.g, col.b, col.a * 0.7), 1.5, true)
			var box := PackedVector2Array([
				center + Vector2(-r * 0.62, r * 0.18),
				center + Vector2(r * 0.62, r * 0.18),
				center + Vector2(r * 0.62, r * 0.76),
				center + Vector2(-r * 0.62, r * 0.76),
				center + Vector2(-r * 0.62, r * 0.18),
			])
			canvas.draw_colored_polygon(box.slice(0, 4), Color(col.r, col.g, col.b, col.a * 0.18))
			canvas.draw_polyline(box, col, 1.8, true)
		"inventory":
			for gx in range(2):
				for gy in range(2):
					var p := center + Vector2((-0.66 + float(gx) * 0.78) * r, (-0.66 + float(gy) * 0.78) * r)
					var sz := Vector2(r * 0.54, r * 0.54)
					canvas.draw_rect(Rect2(p, sz), col, false, 1.7)
		"map":
			var mpts := PackedVector2Array([
				center + Vector2(-r * 0.78, -r * 0.52),
				center + Vector2(-r * 0.26, -r * 0.70),
				center + Vector2(r * 0.26, -r * 0.50),
				center + Vector2(r * 0.78, -r * 0.68),
				center + Vector2(r * 0.78, r * 0.54),
				center + Vector2(r * 0.26, r * 0.72),
				center + Vector2(-r * 0.26, r * 0.52),
				center + Vector2(-r * 0.78, r * 0.70),
				center + Vector2(-r * 0.78, -r * 0.52),
			])
			canvas.draw_polyline(mpts, col, 1.7, true)
			canvas.draw_line(center + Vector2(-r * 0.26, -r * 0.70), center + Vector2(-r * 0.26, r * 0.52), Color(col.r, col.g, col.b, col.a * 0.55), 1.3, true)
			canvas.draw_line(center + Vector2(r * 0.26, -r * 0.50), center + Vector2(r * 0.26, r * 0.72), Color(col.r, col.g, col.b, col.a * 0.55), 1.3, true)
		"title":
			var mtn := PackedVector2Array([
				center + Vector2(-r * 0.80, r * 0.58),
				center + Vector2(-r * 0.22, -r * 0.42),
				center + Vector2(r * 0.14, r * 0.16),
				center + Vector2(r * 0.46, -r * 0.24),
				center + Vector2(r * 0.82, r * 0.58),
				center + Vector2(-r * 0.80, r * 0.58),
			])
			canvas.draw_polyline(mtn, col, 1.8, true)
			canvas.draw_circle(center + Vector2(r * 0.46, -r * 0.62), r * 0.18, col)
		"display":
			canvas.draw_rect(Rect2(center - Vector2(r * 0.80, r * 0.58), Vector2(r * 1.60, r * 1.02)), col, false, 1.8)
			canvas.draw_line(center + Vector2(-r * 0.36, r * 0.68), center + Vector2(r * 0.36, r * 0.68), col, 1.8, true)
			canvas.draw_line(center + Vector2(0, r * 0.44), center + Vector2(0, r * 0.68), col, 1.8, true)
		"audio":
			var spk := PackedVector2Array([
				center + Vector2(-r * 0.72, -r * 0.28),
				center + Vector2(-r * 0.36, -r * 0.28),
				center + Vector2(r * 0.08, -r * 0.66),
				center + Vector2(r * 0.08, r * 0.66),
				center + Vector2(-r * 0.36, r * 0.28),
				center + Vector2(-r * 0.72, r * 0.28),
			])
			canvas.draw_colored_polygon(spk, col)
			canvas.draw_arc(center + Vector2(r * 0.12, 0), r * 0.36, -PI * 0.34, PI * 0.34, 12, col, 1.7, true)
			canvas.draw_arc(center + Vector2(r * 0.12, 0), r * 0.64, -PI * 0.36, PI * 0.36, 16, Color(col.r, col.g, col.b, col.a * 0.65), 1.6, true)
		"gameplay":
			# DNA double-helix / diamond crest
			var dm := PackedVector2Array([
				center + Vector2(0, -r * 0.80),
				center + Vector2(r * 0.72, 0),
				center + Vector2(0, r * 0.80),
				center + Vector2(-r * 0.72, 0),
				center + Vector2(0, -r * 0.80),
			])
			canvas.draw_polyline(dm, col, 1.8, true)
			canvas.draw_circle(center, r * 0.24, col)

class VectorIcon extends Control:
	var icon_kind := "play"
	var icon_color := Color("#ecc26c")

	func _init(p_kind := "play", p_col := Color("#ecc26c"), p_size := 22.0) -> void:
		icon_kind = p_kind
		icon_color = p_col
		custom_minimum_size = Vector2(p_size, p_size)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		MenuUIKit.draw_vector_glyph(self, icon_kind, size * 0.5, minf(size.x, size.y) * 0.44, icon_color)

# ==============================================================================
# BESPOKE CHIMERA CREST EMBLEM (Hexagonal Aegis + Primeval DNA Double-Helix)
# ==============================================================================
class ChimeraCrest extends Control:
	func _init(sz := 54.0) -> void:
		custom_minimum_size = Vector2(sz, sz)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.46
		var hex_out := PackedVector2Array()
		var hex_in := PackedVector2Array()
		for i in range(7):
			var ang := -PI * 0.5 + float(i % 6) * (TAU / 6.0)
			hex_out.append(c + Vector2(cos(ang), sin(ang)) * r)
			hex_in.append(c + Vector2(cos(ang), sin(ang)) * (r * 0.82))
		draw_colored_polygon(hex_out.slice(0, 6), Color(0.035, 0.060, 0.076, 0.94))
		draw_polyline(hex_out, COL_BORDER_GOLD, 2.0, true)
		draw_polyline(hex_in, Color(0.36, 0.80, 0.68, 0.50), 1.1, true)

		# Intertwining double-helix strands & apex rungs inside the hexagonal shield
		var strand_a := PackedVector2Array()
		var strand_b := PackedVector2Array()
		var steps := 16
		for s in range(steps + 1):
			var t := float(s) / float(steps)
			var y := lerpf(-r * 0.54, r * 0.54, t)
			var x_off := sin((t - 0.5) * PI * 1.65) * (r * 0.36)
			strand_a.append(c + Vector2(x_off, y))
			strand_b.append(c + Vector2(-x_off, y))
		for rg in [0.18, 0.50, 0.82]:
			var ry := lerpf(-r * 0.54, r * 0.54, rg)
			var rx := sin((rg - 0.5) * PI * 1.65) * (r * 0.36)
			draw_line(c + Vector2(-rx, ry), c + Vector2(rx, ry), Color(0.92, 0.76, 0.42, 0.62), 1.4, true)
		draw_polyline(strand_a, COL_TEXT_JADE, 2.1, true)
		draw_polyline(strand_b, COL_TEXT_GOLD, 2.1, true)
		draw_circle(c, 2.3, Color("#fff6dc"))

# ==============================================================================
# AAA CHAMFERED ARCHITECTURAL MENU NAVIGATION BLADE
# ==============================================================================
class NavBlade extends Button:
	var icon_kind := "play"
	var primary_text := "CONTINUE"
	var sub_text := ""
	var badge_text := ""
	var has_chevron := false
	var is_hero := false
	var is_danger := false
	var is_active_drawer := false
	var _hover_t := 0.0
	var _hovered := false

	func _init(p_icon: String, p_title: String, p_sub := "", p_chevron := false, p_hero := false, p_danger := false) -> void:
		icon_kind = p_icon
		primary_text = p_title
		sub_text = p_sub
		has_chevron = p_chevron
		is_hero = p_hero
		is_danger = p_danger
		flat = true
		text = ""
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		custom_minimum_size = Vector2(0, 62 if (p_hero or not p_sub.is_empty()) else 48)
		mouse_entered.connect(_on_hover_enter)
		mouse_exited.connect(_on_hover_exit)

	func set_blade_content(p_title: String, p_sub := "", p_badge := "") -> void:
		primary_text = p_title
		sub_text = p_sub
		badge_text = p_badge
		custom_minimum_size.y = 62 if (is_hero or not p_sub.is_empty()) else 48
		queue_redraw()

	func set_active_drawer(active: bool) -> void:
		if is_active_drawer != active:
			is_active_drawer = active
			queue_redraw()

	func _on_hover_enter() -> void:
		_hovered = true
		if not disabled:
			SoundFX.play_2d("ui_click", -18.0, 1.38)

	func _on_hover_exit() -> void:
		_hovered = false

	func _process(delta: float) -> void:
		var target := 1.0 if ((_hovered or is_active_drawer or has_focus()) and not disabled) else 0.0
		if not is_equal_approx(_hover_t, target):
			_hover_t = move_toward(_hover_t, target, delta * 9.5)
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 20.0 or h < 20.0:
			return
		var cham := 11.0
		var poly := PackedVector2Array([
			Vector2(0, 0),
			Vector2(w, 0),
			Vector2(w, h - cham),
			Vector2(w - cham, h),
			Vector2(0, h),
		])
		var outline := PackedVector2Array([
			Vector2(0, 0),
			Vector2(w, 0),
			Vector2(w, h - cham),
			Vector2(w - cham, h),
			Vector2(0, h),
			Vector2(0, 0),
		])

		var accent_base := Color(0.88, 0.42, 0.36) if is_danger else (COL_BORDER_GOLD if (is_hero or is_active_drawer) else COL_BORDER_JADE)
		var bg_rest := Color(0.08, 0.11, 0.13, 0.84) if not is_hero else Color(0.11, 0.13, 0.10, 0.92)
		var bg_hov := Color(0.16, 0.11, 0.11, 0.96) if is_danger else (Color(0.18, 0.16, 0.10, 0.97) if (is_hero or is_active_drawer) else Color(0.11, 0.17, 0.19, 0.96))
		if disabled:
			bg_rest = Color(0.045, 0.062, 0.075, 0.56)

		var bg_col := bg_rest.lerp(bg_hov, _hover_t)
		draw_colored_polygon(poly, bg_col)

		var border_rest := Color(0.22, 0.30, 0.33, 0.52) if not is_hero else Color(0.62, 0.52, 0.28, 0.72)
		if disabled:
			border_rest = Color(0.16, 0.20, 0.22, 0.35)
		var border_col := border_rest.lerp(accent_base, _hover_t * 0.92)
		draw_polyline(outline, border_col, 1.3, true)

		# Left architectural accent bar
		var bar_w := lerpf(3.0 if is_hero else 2.5, 5.0, _hover_t)
		var bar_col := Color(0.24, 0.34, 0.36, 0.45) if disabled else (accent_base if (is_hero or is_active_drawer) else Color(0.32, 0.52, 0.50, 0.75).lerp(accent_base, _hover_t))
		draw_rect(Rect2(Vector2.ZERO, Vector2(bar_w, h)), bar_col, true)

		var slide_x := _hover_t * 5.0
		var ic_col := Color(0.42, 0.50, 0.50, 0.55) if disabled else (COL_TEXT_GOLD if is_hero else COL_TEXT_MUTED.lerp(accent_base.lightened(0.22), _hover_t))
		MenuUIKit.draw_vector_glyph(self, icon_kind, Vector2(26.0 + slide_x, h * 0.5), 9.5, ic_col)

		var font := ThemeDB.fallback_font
		var text_x := 48.0 + slide_x
		var title_col := Color(0.48, 0.56, 0.55, 0.65) if disabled else COL_TEXT_PRIMARY.lerp(Color("#fff8e6"), _hover_t)
		if sub_text.is_empty():
			draw_string(font, Vector2(text_x, h * 0.5 + 5.5), primary_text, HORIZONTAL_ALIGNMENT_LEFT, w - text_x - 36.0, 15, title_col)
		else:
			draw_string(font, Vector2(text_x, h * 0.5 - 3.5), primary_text, HORIZONTAL_ALIGNMENT_LEFT, w - text_x - 24.0, 15, title_col)
			var sub_col := Color(0.42, 0.50, 0.49, 0.62) if disabled else (COL_TEXT_GOLD.lerp(Color("#ffe59e"), _hover_t) if is_hero else COL_TEXT_MUTED)
			var right_pad := 36.0 if has_chevron else 20.0
			draw_string(font, Vector2(text_x, h * 0.5 + 15.5), sub_text, HORIZONTAL_ALIGNMENT_LEFT, w - text_x - right_pad, 12, sub_col)

		if not badge_text.is_empty():
			var b_sz := font.get_string_size(badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
			var pill_w := b_sz.x + 14.0
			var pill_x := w - pill_w - (30.0 if has_chevron else 16.0)
			var pill_rect := Rect2(Vector2(pill_x, h * 0.5 - 10.0), Vector2(pill_w, 20.0))
			draw_rect(pill_rect, Color(0.05, 0.08, 0.10, 0.85), true)
			draw_rect(pill_rect, Color(accent_base.r, accent_base.g, accent_base.b, 0.55), false, 1.0)
			draw_string(font, Vector2(pill_x + 7.0, h * 0.5 + 4.0), badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, COL_TEXT_GOLD)

		if has_chevron and not disabled:
			var cx := w - 18.0 + _hover_t * 2.5
			var cy := h * 0.5
			var ch_col := COL_TEXT_DIM.lerp(accent_base.lightened(0.25), _hover_t)
			draw_line(Vector2(cx - 4.0, cy - 5.0), Vector2(cx + 1.5, cy), ch_col, 1.8, true)
			draw_line(Vector2(cx + 1.5, cy), Vector2(cx - 4.0, cy + 5.0), ch_col, 1.8, true)
