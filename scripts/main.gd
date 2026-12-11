extends Node3D

var world: ValleyWorld
var survivor: Survivor
var hud: HudAndMenus

func _ready() -> void:
	var is_live_boot := (DisplayServer.get_name() != "headless") and (get_tree().current_scene == self)
	var boot_loader: CanvasLayer = null
	var boot_bar: ProgressBar = null
	var boot_lbl: Label = null
	var boot_pct: Label = null

	if is_live_boot:
		boot_loader = _build_instant_boot_loader()
		add_child(boot_loader)
		boot_lbl = boot_loader.find_child("BootStageLabel", true, false) as Label
		boot_bar = boot_loader.find_child("BootProgressBar", true, false) as ProgressBar
		boot_pct = boot_loader.find_child("BootPctLabel", true, false) as Label
		await get_tree().process_frame

	world = ValleyWorld.new()
	world.name = "ValleyWorld"
	add_child(world)

	if is_live_boot and is_instance_valid(boot_bar):
		boot_lbl.text = "EQUIPPING SURVIVOR & SCULPTED HOMESTEAD KIT..."
		boot_bar.value = 68.0
		if is_instance_valid(boot_pct):
			boot_pct.text = "68%"
		await get_tree().process_frame

	survivor = Survivor.new()
	survivor.name = "Survivor"
	add_child(survivor)
	survivor.setup_survivor(world)

	if is_live_boot and is_instance_valid(boot_bar):
		boot_lbl.text = "PREPARING SCENIC OVERLOOK & EXPEDITION INTERFACE..."
		boot_bar.value = 94.0
		if is_instance_valid(boot_pct):
			boot_pct.text = "94%"
		await get_tree().process_frame

	hud = HudAndMenus.new()
	hud.name = "HudAndMenus"
	add_child(hud)
	hud.setup_hud(world, survivor)

	if is_instance_valid(boot_loader):
		boot_loader.queue_free()

	if is_live_boot:
		hud.open_title_screen()
	elif DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_instant_boot_loader() -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 20

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = MenuUIKit.get_expedition_theme()
	layer.add_child(root)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.05, 0.07, 1.0)
	bg.material = MenuUIKit.get_loader_backdrop_material()
	root.add_child(bg)

	var center_vb := VBoxContainer.new()
	center_vb.set_anchors_preset(Control.PRESET_CENTER)
	center_vb.offset_left = -320; center_vb.offset_right = 320
	center_vb.offset_top = -125; center_vb.offset_bottom = 65
	center_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	center_vb.add_theme_constant_override("separation", 10)
	root.add_child(center_vb)

	var crest_row := HBoxContainer.new()
	crest_row.alignment = BoxContainer.ALIGNMENT_CENTER
	crest_row.add_child(MenuUIKit.ChimeraCrest.new(70.0))
	center_vb.add_child(crest_row)

	var ttl := Label.new()
	ttl.text = "CHIMERA WILD"
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.add_theme_font_size_override("font_size", 42)
	ttl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	ttl.add_theme_color_override("font_outline_color", Color("#050b0e"))
	ttl.add_theme_constant_override("outline_size", 6)
	center_vb.add_child(ttl)

	var sub := Label.new()
	sub.text = "PREHISTORIC SURVIVAL  •  TAMING  •  DIRECTED EVOLUTION"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	center_vb.add_child(sub)

	var footer_vb := VBoxContainer.new()
	footer_vb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	footer_vb.offset_left = 150; footer_vb.offset_right = -150
	footer_vb.offset_top = -124; footer_vb.offset_bottom = -42
	footer_vb.add_theme_constant_override("separation", 8)
	root.add_child(footer_vb)

	var status_hb := HBoxContainer.new()
	footer_vb.add_child(status_hb)

	var stg := Label.new()
	stg.name = "BootStageLabel"
	stg.text = "SHAPING PRIMEVAL TOPOGRAPHY & SIX BIOMES..."
	stg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stg.add_theme_font_size_override("font_size", 13)
	stg.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	status_hb.add_child(stg)

	var pct := Label.new()
	pct.name = "BootPctLabel"
	pct.text = "24%"
	pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pct.add_theme_font_size_override("font_size", 13)
	pct.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	status_hb.add_child(pct)

	var bar := ProgressBar.new()
	bar.name = "BootProgressBar"
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 24.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 8)
	footer_vb.add_child(bar)

	var tip := Label.new()
	tip.text = "EXPEDITION TIP  •  Use the Optical DNA Monocular [RMB] to scout wild dinosaur stat allocations from a safe distance."
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_font_size_override("font_size", 12)
	tip.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	footer_vb.add_child(tip)

	return layer
