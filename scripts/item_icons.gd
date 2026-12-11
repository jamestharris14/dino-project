extends RefCounted
class_name ItemIcons

# Procedural 64x64 Visual Item Icon Painter & Cache for ARK / 7DTD Grid UI!

static var _cache: Dictionary = {}

static func get_icon(item_id: String) -> Texture2D:
	if _cache.has(item_id):
		return _cache[item_id]
	var tex := _generate_icon(item_id)
	_cache[item_id] = tex
	return tex

static func category_color(cat: String) -> Color:
	match cat:
		"Tool": return Color("#68c4ff")
		"Ammo": return Color("#8ef084")
		"Armor": return Color("#d4a0ff")
		"Saddle": return Color("#ffb65c")
		"Structure": return Color("#d9a96c")
		"Mutagen": return Color("#3df5ff")
		"Food": return Color("#ff7d78")
		_: return Color("#a6b8b0")

static func _generate_icon(item_id: String) -> ImageTexture:
	var S := 64
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	var info: Dictionary = GameState.ITEM_INFO.get(item_id, {"cat": "Resource"})
	var cat := str(info.get("cat", "Resource"))
	var accent := category_color(cat)

	# Subtle radial dark vignette tile background
	for y in range(S):
		for x in range(S):
			var dx := (float(x) - 31.5) / 32.0
			var dy := (float(y) - 31.5) / 32.0
			var r := sqrt(dx * dx + dy * dy)
			var bg := Color(0.11, 0.14, 0.16, 0.95).lerp(accent.darkened(0.68), clampf(1.0 - r, 0.0, 1.0) * 0.55)
			if x < 2 or x >= S - 2 or y < 2 or y >= S - 2:
				bg = accent.darkened(0.35)
			img.set_pixel(x, y, bg)

	var wood_c := Color("#8f6239")
	var wood_hi := Color("#b88454")
	var stone_c := Color("#8b9196")
	var flint_c := Color("#535861")
	var iron_c := Color("#cfdce6")
	var iron_dk := Color("#6e7c87")
	var gold_c := Color("#f2bc46")
	var hide_c := Color("#9c6541")
	var leaf_c := Color("#4eb849")

	match item_id:
		"wood":
			_line(img, 14, 46, 48, 18, wood_c, 7.0)
			_line(img, 14, 44, 48, 16, wood_hi, 3.0)
			_line(img, 18, 20, 50, 46, wood_c.darkened(0.15), 6.5)
			_circle(img, 50, 46, 6.0, Color("#cfa676"))
		"thatch":
			for i in range(-2, 3):
				_line(img, 14 + i * 4, 50, 32 + i * 7, 14, Color("#d6b565"), 2.4)
			_line(img, 18, 36, 46, 36, wood_c, 3.0)
		"fiber":
			_circle(img, 32, 33, 15.0, leaf_c)
			_circle(img, 32, 33, 8.0, Color(0.12, 0.16, 0.15))
			_line(img, 20, 46, 46, 20, Color("#7be06c"), 2.5)
		"stone":
			_ellipse(img, 32, 35, 18.0, 14.0, stone_c)
			_ellipse(img, 28, 31, 11.0, 7.0, stone_c.lightened(0.2))
		"flint":
			_tri(img, Vector2(32, 11), Vector2(16, 48), Vector2(48, 44), flint_c)
			_tri(img, Vector2(32, 11), Vector2(32, 46), Vector2(48, 44), flint_c.lightened(0.28))
		"metal_ore":
			_ellipse(img, 32, 35, 18.0, 15.0, flint_c)
			_line(img, 20, 30, 42, 24, gold_c, 3.5)
			_line(img, 23, 41, 44, 36, gold_c, 3.2)
			_circle(img, 30, 34, 4.0, gold_c.lightened(0.2))
		"metal_ingot":
			_rect(img, 14, 25, 36, 16, iron_dk)
			_rect(img, 17, 22, 30, 14, iron_c)
			_line(img, 20, 26, 43, 26, Color.WHITE, 2.0)
		"crystal":
			_line(img, 32, 50, 32, 12, Color("#4ef4ff"), 6.0)
			_line(img, 23, 50, 17, 22, Color("#24c8eb"), 4.5)
			_line(img, 41, 50, 47, 24, Color("#8cfaff"), 4.5)
		"hide":
			_ellipse(img, 32, 32, 17.0, 19.0, hide_c)
			_circle(img, 20, 20, 5.0, hide_c)
			_circle(img, 44, 20, 5.0, hide_c)
			_circle(img, 20, 45, 5.0, hide_c)
			_circle(img, 44, 45, 5.0, hide_c)
		"keratin":
			_line(img, 18, 48, 30, 24, Color("#ded3ba"), 7.0)
			_line(img, 30, 24, 47, 13, Color("#f5eedc"), 4.2)
		"raw_meat", "cooked_meat", "prime_meat":
			var mc := Color("#e04343") if item_id == "raw_meat" else (Color("#8f4b29") if item_id == "cooked_meat" else Color("#ff2957"))
			_ellipse(img, 32, 33, 19.0, 14.0, mc)
			_ellipse(img, 32, 33, 15.0, 10.0, mc.lightened(0.15))
			_circle(img, 24, 33, 4.5, Color("#f2eadc"))
			if item_id == "prime_meat":
				_line(img, 34, 26, 44, 38, Color("#ffd56b"), 2.0)
		"berries", "sweet_berries", "narcoberries":
			var bc := Color("#e63547") if item_id == "berries" else (Color("#9b42ff") if item_id == "sweet_berries" else Color("#2f2442"))
			_line(img, 32, 14, 32, 24, leaf_c, 2.5)
			for p: Vector2 in [Vector2(25, 32), Vector2(39, 32), Vector2(32, 27), Vector2(28, 42), Vector2(37, 42)]:
				_circle(img, p.x, p.y, 6.8, bc)
				_circle(img, p.x - 2, p.y - 2, 2.0, bc.lightened(0.38))
		"narcotic":
			_rect(img, 22, 26, 20, 24, Color("#3a2c47"))
			_rect(img, 24, 32, 16, 16, Color("#56eb5e"))
			_rect(img, 26, 16, 12, 10, wood_c)
		"sulfur", "amber_resin", "biolume_spore", "venom_gland", "apex_marrow":
			var gc := Color("#f5dc38")
			if item_id == "amber_resin": gc = Color("#ff991c")
			elif item_id == "biolume_spore": gc = Color("#24f0e6")
			elif item_id == "venom_gland": gc = Color("#54ff47")
			elif item_id == "apex_marrow": gc = Color("#ff5470")
			_circle(img, 32, 34, 16.5, gc.darkened(0.35))
			_circle(img, 32, 34, 11.5, gc)
			_circle(img, 28, 29, 4.5, Color.WHITE)
		"torch":
			_line(img, 20, 50, 38, 26, wood_c, 4.5)
			_circle(img, 41, 21, 8.5, Color("#ff6e1a"))
			_circle(img, 42, 19, 4.8, Color("#ffe359"))
		"wooden_club":
			_line(img, 16, 50, 46, 18, wood_c, 4.5)
			_line(img, 32, 33, 47, 17, wood_hi, 9.5)
		"stone_pick", "metal_pick":
			var hc := iron_c if item_id == "metal_pick" else stone_c
			_line(img, 16, 50, 44, 22, wood_c, 4.2)
			_line(img, 27, 15, 51, 37, hc, 5.2)
			_line(img, 27, 15, 20, 22, hc.lightened(0.2), 3.5)
		"stone_hatchet", "metal_hatchet":
			var ac := iron_c if item_id == "metal_hatchet" else stone_c
			_line(img, 16, 50, 44, 18, wood_c, 4.4)
			_tri(img, Vector2(36, 22), Vector2(52, 22), Vector2(46, 38), ac)
			_line(img, 50, 23, 45, 37, ac.lightened(0.28), 2.5)
		"spear", "metal_spear":
			var sc := iron_c if item_id == "metal_spear" else stone_c
			_line(img, 12, 52, 44, 20, wood_c, 3.6)
			_tri(img, Vector2(53, 11), Vector2(39, 19), Vector2(45, 25), sc)
		"spyglass":
			_line(img, 16, 48, 46, 18, gold_c, 6.5)
			_line(img, 32, 32, 48, 16, iron_c, 8.0)
			_circle(img, 48, 16, 4.5, Color("#6ef4ff"))
		"bow":
			for a in range(18):
				var t := -1.1 + float(a) / 17.0 * 2.2
				var bx := 24.0 + cos(t) * 20.0
				var by := 32.0 + sin(t) * 22.0
				_circle(img, bx, by, 2.2, wood_hi)
			_line(img, 33, 12, 33, 52, Color("#dce6e0"), 1.4)
		"crossbow":
			_line(img, 14, 48, 46, 18, wood_c, 4.8)
			_line(img, 22, 16, 48, 42, iron_c, 4.2)
			_line(img, 22, 16, 16, 42, Color("#dce6e0"), 1.3)
			_line(img, 48, 42, 22, 48, Color("#dce6e0"), 1.3)
		"longneck_rifle":
			_line(img, 12, 48, 28, 36, wood_c, 6.2)
			_line(img, 24, 38, 53, 14, iron_c, 3.8)
			_line(img, 30, 28, 42, 18, gold_c, 3.2)
		"bola":
			_line(img, 32, 32, 16, 18, wood_hi, 1.8)
			_line(img, 32, 32, 48, 20, wood_hi, 1.8)
			_line(img, 32, 32, 32, 50, wood_hi, 1.8)
			_circle(img, 16, 18, 5.5, stone_c)
			_circle(img, 48, 20, 5.5, stone_c)
			_circle(img, 32, 50, 5.5, stone_c)
		"stone_arrow", "tranq_arrow":
			var tc := Color("#45ff73") if item_id == "tranq_arrow" else stone_c
			_line(img, 14, 50, 47, 17, wood_hi, 2.6)
			_tri(img, Vector2(52, 12), Vector2(41, 16), Vector2(48, 23), tc)
			_line(img, 14, 50, 22, 49, Color("#e8e4d8"), 2.4)
		"tranq_dart":
			_line(img, 15, 49, 48, 16, iron_c, 3.2)
			_line(img, 28, 36, 40, 24, Color("#3dff8b"), 5.0)
			_line(img, 13, 51, 21, 43, Color("#ff475a"), 4.2)
		"hide_armor", "scale_armor":
			var ac2 := iron_c if item_id == "scale_armor" else hide_c
			_rect(img, 20, 18, 24, 32, ac2)
			_rect(img, 14, 18, 8, 14, ac2.lightened(0.12))
			_rect(img, 42, 18, 8, 14, ac2.lightened(0.12))
			_circle(img, 32, 18, 5.5, Color(0.11, 0.14, 0.16))
		"raptor_saddle", "ceratops_saddle", "rex_saddle", "ptera_saddle", "stego_saddle", "ankylo_saddle", "rhino_saddle", "spino_saddle", "brachio_saddle":
			var sc2 := Color("#b86b35")
			if item_id == "ceratops_saddle": sc2 = Color("#8f7843")
			elif item_id == "rex_saddle": sc2 = Color("#5e362e")
			elif item_id == "ptera_saddle": sc2 = Color("#3a8396")
			elif item_id == "stego_saddle": sc2 = Color("#6e8243")
			elif item_id == "ankylo_saddle": sc2 = Color("#736659")
			elif item_id == "rhino_saddle": sc2 = Color("#876a56")
			elif item_id == "spino_saddle": sc2 = Color("#28787a")
			elif item_id == "brachio_saddle": sc2 = Color("#9c7e3e")
			_ellipse(img, 32, 34, 19.0, 11.0, sc2)
			_rect(img, 17, 22, 8, 12, sc2.lightened(0.18))
			_line(img, 32, 36, 32, 50, iron_c, 2.4)
			_circle(img, 32, 51, 3.5, iron_c)
		"standing_torch":
			_ellipse(img, 32, 52, 10.0, 4.0, stone_c)
			_line(img, 32, 52, 32, 26, wood_c, 5.2)
			_line(img, 25, 24, 32, 30, iron_c, 2.4)
			_line(img, 39, 24, 32, 30, iron_c, 2.4)
			_tri(img, Vector2(32, 9), Vector2(23, 25), Vector2(41, 25), Color("#ff6e1a"))
			_tri(img, Vector2(32, 14), Vector2(27, 25), Vector2(37, 25), Color("#ffe45c"))
		"campfire":
			_ellipse(img, 32, 46, 17.0, 6.0, stone_c)
			_tri(img, Vector2(32, 13), Vector2(20, 44), Vector2(44, 44), Color("#ff6b1a"))
			_tri(img, Vector2(32, 22), Vector2(25, 44), Vector2(39, 44), Color("#ffe047"))
		"foundation":
			_rect(img, 12, 24, 40, 20, wood_c)
			_rect(img, 15, 21, 34, 16, wood_hi)
		"wall":
			_rect(img, 14, 14, 36, 36, wood_c)
			for plank in range(18, 48, 7):
				_line(img, plank, 14, plank, 50, wood_c.darkened(0.28), 1.5)
		"doorway":
			_rect(img, 14, 14, 36, 36, wood_c)
			_rect(img, 25, 24, 14, 26, Color(0.10, 0.13, 0.15))
		"door":
			_rect(img, 20, 12, 24, 42, wood_hi)
			_line(img, 28, 12, 28, 54, wood_c.darkened(0.25), 1.5)
			_line(img, 36, 12, 36, 54, wood_c.darkened(0.25), 1.5)
			_rect(img, 20, 19, 10, 4, iron_dk)
			_rect(img, 20, 43, 10, 4, iron_dk)
			_circle(img, 39, 34, 3.2, gold_c)
		"window_wall":
			_rect(img, 14, 14, 36, 36, wood_c)
			_rect(img, 23, 21, 18, 16, Color(0.12, 0.24, 0.30))
			_line(img, 32, 21, 32, 37, wood_hi, 2.2)
			_line(img, 21, 38, 43, 38, wood_hi, 3.0)
		"ramp":
			_tri(img, Vector2(48, 16), Vector2(14, 48), Vector2(48, 48), wood_c)
			_line(img, 14, 48, 48, 16, wood_hi, 4.2)
			for st in range(1, 5):
				var sx := 14.0 + float(st) * 6.8
				var sy := 48.0 - float(st) * 6.4
				_line(img, sx, sy, sx + 5.0, sy, wood_hi.lightened(0.15), 2.2)
		"dino_gateframe":
			_rect(img, 12, 12, 9, 42, wood_c)
			_rect(img, 43, 12, 9, 42, wood_c)
			_rect(img, 10, 11, 44, 8, wood_hi)
			_line(img, 21, 25, 29, 19, wood_hi, 2.5)
			_line(img, 43, 25, 35, 19, wood_hi, 2.5)
		"dino_gate":
			_rect(img, 14, 15, 17, 38, wood_hi)
			_rect(img, 33, 15, 17, 38, wood_hi)
			_line(img, 14, 24, 50, 24, iron_dk, 3.2)
			_line(img, 14, 43, 50, 43, iron_dk, 3.2)
			_line(img, 32, 15, 32, 53, Color(0.08, 0.10, 0.12), 2.2)
		"cabin_bed":
			_rect(img, 11, 34, 42, 12, wood_c)
			_rect(img, 11, 24, 6, 26, wood_hi)
			_rect(img, 48, 28, 5, 22, wood_hi)
			_rect(img, 17, 29, 31, 8, Color("#b84b3e"))
			_ellipse(img, 22, 28, 6.5, 4.2, Color("#f2eadc"))
		"feeding_trough":
			_rect(img, 12, 28, 40, 15, wood_c)
			_rect(img, 15, 26, 34, 7, Color("#422b1b"))
			_circle(img, 23, 29, 4.5, Color("#e03a4b"))
			_circle(img, 32, 28, 4.8, Color("#9b42ff"))
			_circle(img, 41, 29, 4.8, Color("#e85046"))
			_line(img, 16, 43, 13, 51, wood_hi, 3.2)
			_line(img, 48, 43, 51, 51, wood_hi, 3.2)
		"wild_chimera_egg":
			_ellipse(img, 32, 45, 17.0, 6.5, Color("#8a6d3b"))
			_ellipse(img, 32, 31, 12.5, 16.5, Color("#f5edd6"))
			_circle(img, 27, 26, 3.8, Color("#2ef2e2"))
			_circle(img, 37, 33, 4.2, Color("#ff68d4"))
			_circle(img, 30, 39, 3.2, Color("#4eff8c"))
		"roof":
			_tri(img, Vector2(32, 14), Vector2(10, 44), Vector2(54, 44), Color("#c9a359"))
			_line(img, 10, 44, 54, 44, wood_c, 3.5)
		"fence":
			_line(img, 14, 26, 50, 26, wood_hi, 3.5)
			_line(img, 14, 38, 50, 38, wood_hi, 3.5)
			for px in [18, 32, 46]:
				_line(img, px, 18, px, 48, wood_c, 4.0)
		"storage_box":
			_rect(img, 14, 22, 36, 26, wood_c)
			_line(img, 14, 31, 50, 31, iron_dk, 3.0)
			_rect(img, 29, 28, 6, 7, gold_c)
		"hatchery_nest":
			_ellipse(img, 32, 40, 19.0, 9.0, Color("#bfa05a"))
			_ellipse(img, 32, 31, 9.0, 12.0, Color("#f2eee1"))
		"forge":
			_rect(img, 24, 12, 16, 20, iron_dk)
			_ellipse(img, 32, 38, 17.0, 14.0, stone_c)
			_circle(img, 32, 41, 7.0, Color("#ff5b14"))
		"gene_crucible":
			_rect(img, 20, 14, 24, 36, Color("#24e4f5"))
			_rect(img, 16, 12, 32, 6, iron_c)
			_rect(img, 16, 46, 32, 6, iron_c)
			_line(img, 24, 20, 40, 42, Color("#b8ffff"), 2.5)
			_line(img, 40, 20, 24, 42, Color("#ff66f5"), 2.5)
		_:
			_circle(img, 32, 32, 14.0, accent)

	return ImageTexture.create_from_image(img)

static func _circle(img: Image, cx: float, cy: float, r: float, col: Color) -> void:
	var x0 := maxi(2, int(cx - r - 1))
	var x1 := mini(61, int(cx + r + 1))
	var y0 := maxi(2, int(cy - r - 1))
	var y1 := mini(61, int(cy + r + 1))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var d := Vector2(x - cx, y - cy).length()
			if d <= r:
				var a := clampf(r - d + 0.5, 0.0, 1.0)
				var prev := img.get_pixel(x, y)
				img.set_pixel(x, y, prev.lerp(col, a))

static func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, col: Color) -> void:
	var x0 := maxi(2, int(cx - rx - 1))
	var x1 := mini(61, int(cx + rx + 1))
	var y0 := maxi(2, int(cy - ry - 1))
	var y1 := mini(61, int(cy + ry + 1))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var nx := (float(x) - cx) / maxf(1.0, rx)
			var ny := (float(y) - cy) / maxf(1.0, ry)
			if nx * nx + ny * ny <= 1.0:
				img.set_pixel(x, y, col)

static func _rect(img: Image, rx: int, ry: int, rw: int, rh: int, col: Color) -> void:
	for y in range(maxi(2, ry), mini(62, ry + rh)):
		for x in range(maxi(2, rx), mini(62, rx + rw)):
			img.set_pixel(x, y, col)

static func _line(img: Image, x0: float, y0: float, x1: float, y1: float, col: Color, thickness: float) -> void:
	var a := Vector2(x0, y0)
	var b := Vector2(x1, y1)
	var ab := b - a
	var lsq := maxf(0.001, ab.length_squared())
	var rad := thickness * 0.5
	var min_x := maxi(2, int(minf(x0, x1) - rad - 1))
	var max_x := mini(61, int(maxf(x0, x1) + rad + 1))
	var min_y := maxi(2, int(minf(y0, y1) - rad - 1))
	var max_y := mini(61, int(maxf(y0, y1) + rad + 1))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var p := Vector2(x, y)
			var t := clampf((p - a).dot(ab) / lsq, 0.0, 1.0)
			var d := p.distance_to(a + ab * t)
			if d <= rad:
				var alpha := clampf(rad - d + 0.5, 0.0, 1.0)
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(col, alpha))

static func _tri(img: Image, p0: Vector2, p1: Vector2, p2: Vector2, col: Color) -> void:
	var min_x := maxi(2, int(minf(p0.x, minf(p1.x, p2.x))))
	var max_x := mini(61, int(maxf(p0.x, maxf(p1.x, p2.x))))
	var min_y := maxi(2, int(minf(p0.y, minf(p1.y, p2.y))))
	var max_y := mini(61, int(maxf(p0.y, maxf(p1.y, p2.y))))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var p := Vector2(x, y)
			var d1 := (p.x - p1.x) * (p0.y - p1.y) - (p0.x - p1.x) * (p1.y - p.y)
			var d2 := (p.x - p2.x) * (p1.y - p2.y) - (p1.x - p2.x) * (p2.y - p.y)
			var d3 := (p.x - p0.x) * (p2.y - p0.y) - (p2.x - p0.x) * (p0.y - p.y)
			var has_neg := (d1 < 0) or (d2 < 0) or (d3 < 0)
			var has_pos := (d1 > 0) or (d2 > 0) or (d3 > 0)
			if not (has_neg and has_pos):
				img.set_pixel(x, y, col)
