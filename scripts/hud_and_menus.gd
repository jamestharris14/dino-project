extends CanvasLayer
class_name HudAndMenus

var world_ref: ValleyWorld = null
var survivor_ref: Survivor = null
var active_crucible_node: Node3D = null
var active_chest_node: Node3D = null

# Live HUD Nodes
var vitals_label := RichTextLabel.new()
var mount_panel := PanelContainer.new()
var mount_label := RichTextLabel.new()
var milestone_label := RichTextLabel.new()
var crosshair_dot := ColorRect.new()
var monocular_scope := Control.new()
var scope_header_panel := PanelContainer.new()
var scope_header_label := RichTextLabel.new()
var prompt_label := Label.new()
var scanner_panel := PanelContainer.new()
var scanner_label := RichTextLabel.new()
var toast_box := VBoxContainer.new()
var loot_feed_box := VBoxContainer.new()
var _active_loot_rows: Dictionary = {}
var _prev_scope_locked := false
var _prev_scope_header_bb := ""

# Top-Screen Compass Bar, Directional Threat Arcs & Floating 3D->2D Combat/Torpor Numbers
var compass_bar := Control.new()
var threat_overlay := Control.new()
var floating_numbers_layer := Control.new()
var _floating_numbers: Array[Dictionary] = []
var _hit_indicators: Array[Dictionary] = []
var _aggro_threat_positions: Array[Vector3] = []
var _compass_markers: Array[Dictionary] = []
var _prev_compass_yaw := 999.0

# Interactive [M] Explorer Topographic World Map & Tame/Homestead Tracker
const MAP_IMG_RES := 224
var map_modal := PanelContainer.new()
var map_canvas := Control.new()
var map_header_stats := RichTextLabel.new()
var map_roster_box := VBoxContainer.new()
var map_clear_wp_btn := Button.new()
var _base_map_img: Image = null
var _composited_map_img: Image = null
var _map_tex: ImageTexture = null
var _map_refresh_accum := 0.0

var hotbar_slots: Array[PanelContainer] = []
var hotbar_icons: Array[TextureRect] = []
var hotbar_key_labels: Array[Label] = []
var hotbar_count_labels: Array[Label] = []
var hotbar_name_labels: Array[Label] = []

# Backdrop Dimmer
var modal_backdrop := ColorRect.new()

# Tabbed Survivor Terminal ([Tab] / [I] Inventory & Crafting  |  [K] Engram Unlocks)
var crafting_modal := PanelContainer.new()
var current_terminal_tab := 0 # 0 = Inventory & Crafting, 1 = Engram Unlocks
var tab_inv_btn := Button.new()
var tab_engram_btn := Button.new()
var terminal_header_stats := RichTextLabel.new()
var player_stat_pts_lbl := RichTextLabel.new()
var survivor_stats_row := HBoxContainer.new()

var page_inv_craft := HBoxContainer.new()
var page_engrams := VBoxContainer.new()

# Page 1: 7DTD / ARK Visual Grid Inventory & Crafting Workbench
const INV_GRID_SLOTS := 30
var selected_inv_item := ""
var selected_recipe_id := "stone_pick"
var active_craft_filter := "All"

var inv_grid := GridContainer.new()
var modal_hotbar_row := HBoxContainer.new()
var item_inspector_icon := TextureRect.new()
var item_inspector_text := RichTextLabel.new()
var item_equip_btn := Button.new()
var item_use_btn := Button.new()
var item_drop_btn := Button.new()

var filter_row := HBoxContainer.new()
var recipe_grid := GridContainer.new()
var craft_inspector_icon := TextureRect.new()
var craft_inspector_title := RichTextLabel.new()
var craft_ingredients_row := HBoxContainer.new()
var craft_prompt_lbl := Label.new()
var craft_one_btn := Button.new()

# Page 2: Visual Engram Unlocks Matrix
var engram_points_banner := RichTextLabel.new()
var engram_tiers_box := VBoxContainer.new()
var engram_preview_icon := TextureRect.new()
var engram_preview_text := RichTextLabel.new()
var previewed_engram_id := "stone_hatchet"

# Tier-3 Gene Crucible Modal
var crucible_modal := PanelContainer.new()
var sire_select := OptionButton.new()
var dam_select := OptionButton.new()
var parent_compare_label := RichTextLabel.new()
var lock_best_stats_chk := CheckButton.new()
var coat_source_opt := OptionButton.new()
var overdrive_chk := CheckButton.new()
var mutation_select := OptionButton.new()
var crucible_status_label := Label.new()

# Escape Pause, Accessibility & Save/Load Menu
const UI_SCALE_STEPS := [1.0, 1.15, 1.30]
const UI_SCALE_LABELS := ["100%", "115%", "130%"]
var ui_scale_idx := 0
var pause_modal := PanelContainer.new()
var save_slots_box := VBoxContainer.new()
var pause_gfx_btn := Button.new()
var pause_audio_btn := Button.new()
var pause_scale_btn := Button.new()

# Homestead Supply Chest Container Modal (Side-by-Side Backpack <-> Chest Grid)
const CHEST_GRID_SLOTS := 24
var chest_modal := PanelContainer.new()
var chest_summary_lbl := RichTextLabel.new()
var chest_bp_grid := GridContainer.new()
var chest_box_grid := GridContainer.new()

# [F] Tamed Dinosaur Companion Sheet (Custom Nickname, Dino XP/Stat Leveling, Stances & Foraged Loot!)
var active_inspect_dino: CreatureActor = null
var dino_modal := PanelContainer.new()
var dino_name_edit := LineEdit.new()
var dino_header_lbl := RichTextLabel.new()
var dino_xp_banner := RichTextLabel.new()
var dino_stats_box := VBoxContainer.new()
var dino_stance_row := HBoxContainer.new()
var dino_forage_lbl := RichTextLabel.new()
var dino_collect_btn := Button.new()
var dino_feed_btn := Button.new()

# 3D Scenic Title Screen, Staged Loading Screen, PC Settings Menu & Rolling Autosave
const AUTOSAVE_INTERVAL_SEC := 240.0
var hud_root: Control = null
var title_open := false
var _pending_new_keep_inv := true
var _slots_opened_from_title := false
var _settings_opened_from_title := false
var _autosave_accum := 0.0

var title_screen_panel := Control.new()
var title_scrim_rect := ColorRect.new()
var title_continue_btn: MenuUIKit.NavBlade = null
var title_new_btn: MenuUIKit.NavBlade = null
var title_load_btn: MenuUIKit.NavBlade = null
var title_settings_btn: MenuUIKit.NavBlade = null
var title_ruleset_btn := Button.new()
var title_new_drawer := PanelContainer.new()
var title_load_drawer := PanelContainer.new()
var title_load_slots_box := VBoxContainer.new()
var title_explorer_card := PanelContainer.new()
var title_survival_card := PanelContainer.new()
var title_explorer_sel_lbl := Label.new()
var title_survival_sel_lbl := Label.new()
var title_footer_right_lbl := Label.new()

var settings_modal := PanelContainer.new()
var settings_rows_box := VBoxContainer.new()
var current_settings_tab := 0
var settings_tab_btns: Array[Button] = []

var loading_overlay := Control.new()
var loading_stage_lbl := Label.new()
var loading_pct_lbl := Label.new()
var loading_bar := ProgressBar.new()
var pause_resume_btn: MenuUIKit.NavBlade = null
var pause_status_lbl := Label.new()

var candidate_sires: Array[CreatureActor] = []
var candidate_dams: Array[CreatureActor] = []
var selectable_mutation_ids: Array[String] = []
var last_biome_name := ""

# Pre-allocated HUD Styles & 12 Hz Diff-Cached HUD Throttle (Zero per-frame allocations!)
var _hb_style_sel: StyleBoxFlat
var _hb_style_nrm: StyleBoxFlat
var _hud_accum := 99.0
var _prev_vitals_bb := ""
var _prev_mount_bb := ""
var _prev_milestone_bb := ""
var _prev_scanner_bb := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func setup_hud(world: ValleyWorld, survivor: Survivor) -> void:
	world_ref = world
	survivor_ref = survivor
	_hb_style_sel = make_card_style(Color(0.14, 0.22, 0.19, 0.94), Color(0.95, 0.82, 0.35, 0.98), 4, 6)
	_hb_style_nrm = make_card_style(Color(0.07, 0.09, 0.10, 0.82), Color(0.26, 0.34, 0.32, 0.75), 4, 6)

	build_hud_layout()
	build_backdrop()
	build_survivor_terminal()
	build_chest_modal()
	build_crucible_modal()
	build_dino_inspect_modal()
	build_map_modal()
	build_pause_modal()
	build_settings_modal()
	build_title_screen()
	build_loading_overlay()

	var exp_theme := MenuUIKit.get_expedition_theme()
	for ch in get_children():
		if ch is Control:
			(ch as Control).theme = exp_theme

	GameState.toast_requested.connect(_on_toast_requested)
	GameState.item_collected.connect(_on_item_collected)
	GameState.combat_number_spawned.connect(_on_combat_number_spawned)
	GameState.directional_hit_received.connect(_on_directional_hit_received)
	GameState.player_respawned.connect(_on_player_respawned)
	GameState.inventory_changed.connect(_refresh_open_menus)
	GameState.engrams_changed.connect(_refresh_open_menus)
	GameState.player_stats_changed.connect(_refresh_open_menus)
	GameState.level_up.connect(func(_lv: int): _refresh_open_menus())
	world_ref.gene_crucible_requested.connect(open_gene_crucible)
	if world_ref.has_signal("storage_box_opened"):
		world_ref.storage_box_opened.connect(open_storage_chest)
	world_ref.explorer_note_discovered.connect(_on_explorer_note_discovered)
	if survivor_ref.has_signal("dino_inspect_requested"):
		survivor_ref.dino_inspect_requested.connect(open_dino_inspect_modal)

	push_toast("Welcome to CHIMERA WILD! [M] Explorer Map & Waypoints • [Tab/I] Grid Inventory • [K] Engram Unlocks • [Esc] Save/Load.")

func make_card_style(bg := Color(0.07, 0.09, 0.10, 0.86), border := Color(0.32, 0.48, 0.42, 0.85), pad := 10, radius := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	return sb

func build_backdrop() -> void:
	modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_backdrop.color = Color(0.02, 0.04, 0.05, 0.58)
	modal_backdrop.hide()
	add_child(modal_backdrop)

func build_hud_layout() -> void:
	var root := Control.new()
	hud_root = root
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# 0a. Floating 3D->2D Combat Damage & Torpor Numbers Layer + Directional Threat/Hit Arcs Overlay
	floating_numbers_layer.name = "FloatingCombatNumbers"
	floating_numbers_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	floating_numbers_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(floating_numbers_layer)

	threat_overlay.name = "DirectionalThreatOverlay"
	threat_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	threat_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	threat_overlay.draw.connect(_on_draw_threat_overlay)
	root.add_child(threat_overlay)

	# 0b. Optical Telescope / DNA Monocular Scope Lens Vignette & Rangefinder Reticle (Active on RMB with Monocular!)
	monocular_scope.name = "MonocularScopeOverlay"
	monocular_scope.set_anchors_preset(Control.PRESET_FULL_RECT)
	monocular_scope.mouse_filter = Control.MOUSE_FILTER_IGNORE
	monocular_scope.draw.connect(_on_draw_monocular_scope)
	monocular_scope.resized.connect(func(): monocular_scope.queue_redraw())
	monocular_scope.hide()
	root.add_child(monocular_scope)

	scope_header_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	scope_header_panel.offset_left = -265
	scope_header_panel.offset_right = 265
	scope_header_panel.offset_top = 20
	scope_header_panel.offset_bottom = 66
	scope_header_panel.add_theme_stylebox_override("panel", make_card_style(Color(0.03, 0.08, 0.11, 0.90), Color(0.76, 0.62, 0.30, 0.92), 8, 8))
	scope_header_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scope_header_label.bbcode_enabled = true
	scope_header_label.fit_content = true
	scope_header_label.scroll_active = false
	scope_header_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scope_header_panel.add_child(scope_header_label)
	scope_header_panel.hide()
	root.add_child(scope_header_panel)

	# 1. Top-Left Survivor Vitals & Active Mount Card
	var tl_col := VBoxContainer.new()
	tl_col.position = Vector2(18, 16)
	tl_col.custom_minimum_size = Vector2(375, 0)
	tl_col.add_theme_constant_override("separation", 8)
	tl_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tl_col)

	var v_card := PanelContainer.new()
	v_card.add_theme_stylebox_override("panel", make_card_style())
	v_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vitals_label.bbcode_enabled = true
	vitals_label.fit_content = true
	vitals_label.scroll_active = false
	vitals_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v_card.add_child(vitals_label)
	tl_col.add_child(v_card)

	mount_panel.add_theme_stylebox_override("panel", make_card_style(Color(0.06, 0.12, 0.11, 0.88), Color(0.35, 0.85, 0.65, 0.90)))
	mount_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mount_label.bbcode_enabled = true
	mount_label.fit_content = true
	mount_label.scroll_active = false
	mount_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mount_panel.add_child(mount_label)
	mount_panel.hide()
	tl_col.add_child(mount_panel)

	# 2. Top-Right Column: Progression & Controls Guide Card + Below-Guide Resource Pickup Feed
	var tr_col := VBoxContainer.new()
	tr_col.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr_col.offset_left = -430
	tr_col.offset_right = -18
	tr_col.offset_top = 16
	tr_col.add_theme_constant_override("separation", 16)
	tr_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tr_col)

	var m_card := PanelContainer.new()
	m_card.name = "SurvivalGuideCard"
	m_card.add_theme_stylebox_override("panel", make_card_style(Color(0.07, 0.09, 0.11, 0.84), Color(0.45, 0.62, 0.72, 0.82)))
	m_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	milestone_label.bbcode_enabled = true
	milestone_label.fit_content = true
	milestone_label.scroll_active = false
	milestone_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m_card.add_child(milestone_label)
	tr_col.add_child(m_card)

	loot_feed_box.name = "RightResourcePickupFeed"
	loot_feed_box.custom_minimum_size = Vector2(252, 0)
	loot_feed_box.size_flags_horizontal = Control.SIZE_SHRINK_END
	loot_feed_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	loot_feed_box.add_theme_constant_override("separation", 4)
	loot_feed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr_col.add_child(loot_feed_box)

	# 3. Center Crosshair, Prompt & Gene-Spyglass DNA Scanner
	crosshair_dot.custom_minimum_size = Vector2(6, 6)
	crosshair_dot.size = Vector2(6, 6)
	crosshair_dot.color = Color(0.95, 0.98, 0.92, 0.90)
	crosshair_dot.set_anchors_preset(Control.PRESET_CENTER)
	crosshair_dot.offset_left = -3; crosshair_dot.offset_top = -3; crosshair_dot.offset_right = 3; crosshair_dot.offset_bottom = 3
	crosshair_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(crosshair_dot)

	prompt_label.set_anchors_preset(Control.PRESET_CENTER)
	prompt_label.offset_left = -350; prompt_label.offset_right = 350
	prompt_label.offset_top = 22; prompt_label.offset_bottom = 56
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 16)
	prompt_label.add_theme_color_override("font_color", Color("#f5f3d5"))
	prompt_label.add_theme_color_override("font_outline_color", Color("#0e1210"))
	prompt_label.add_theme_constant_override("outline_size", 6)
	root.add_child(prompt_label)

	scanner_panel.set_anchors_preset(Control.PRESET_CENTER)
	scanner_panel.offset_left = -260; scanner_panel.offset_right = 260
	scanner_panel.offset_top = 58; scanner_panel.offset_bottom = 180
	scanner_panel.add_theme_stylebox_override("panel", make_card_style(Color(0.05, 0.10, 0.13, 0.88), Color(0.28, 0.84, 0.92, 0.88)))
	scanner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scanner_label.bbcode_enabled = true
	scanner_label.fit_content = true
	scanner_label.scroll_active = false
	scanner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scanner_panel.add_child(scanner_label)
	scanner_panel.hide()
	root.add_child(scanner_panel)

	# 4. Top-Center Explorer Compass Bar, Event Toast Feed & Bottom 8-Slot Hotbar
	compass_bar.name = "TopExplorerCompassBar"
	compass_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	compass_bar.offset_left = -222; compass_bar.offset_right = 222
	compass_bar.offset_top = 10; compass_bar.offset_bottom = 40
	compass_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	compass_bar.draw.connect(_on_draw_compass_bar)
	root.add_child(compass_bar)

	toast_box.name = "TopEventToastFeed"
	toast_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_box.offset_left = -225; toast_box.offset_right = 225
	toast_box.offset_top = 46; toast_box.offset_bottom = 206
	toast_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	toast_box.add_theme_constant_override("separation", 5)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(toast_box)

	var hb_row := HBoxContainer.new()
	hb_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hb_row.offset_left = -364; hb_row.offset_right = 364
	hb_row.offset_top = -90; hb_row.offset_bottom = -12
	hb_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hb_row.add_theme_constant_override("separation", 6)
	hb_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hb_row)

	for i in range(8):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(84, 76)
		slot.add_theme_stylebox_override("panel", make_card_style(Color(0.07, 0.09, 0.10, 0.84), Color(0.28, 0.36, 0.34, 0.8), 4, 6))
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var overlay := Control.new()
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(overlay)

		var tex_r := TextureRect.new()
		tex_r.custom_minimum_size = Vector2(42, 42)
		tex_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_r.position = Vector2(17, 10)
		tex_r.size = Vector2(42, 42)
		tex_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(tex_r)

		var k_lbl := Label.new()
		k_lbl.text = str(i + 1)
		k_lbl.position = Vector2(3, 0)
		k_lbl.add_theme_font_size_override("font_size", 11)
		k_lbl.add_theme_color_override("font_color", Color("#b8c9c2"))
		overlay.add_child(k_lbl)

		var c_lbl := Label.new()
		c_lbl.position = Vector2(34, 0)
		c_lbl.size = Vector2(40, 16)
		c_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		c_lbl.add_theme_font_size_override("font_size", 11)
		c_lbl.add_theme_color_override("font_color", Color("#ffe58f"))
		overlay.add_child(c_lbl)

		var n_lbl := Label.new()
		n_lbl.position = Vector2(0, 52)
		n_lbl.size = Vector2(76, 16)
		n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n_lbl.clip_text = true
		n_lbl.add_theme_font_size_override("font_size", 10)
		overlay.add_child(n_lbl)

		hb_row.add_child(slot)
		hotbar_slots.append(slot)
		hotbar_icons.append(tex_r)
		hotbar_key_labels.append(k_lbl)
		hotbar_count_labels.append(c_lbl)
		hotbar_name_labels.append(n_lbl)

# ==============================================================================
# REVAMPED 7DTD / ARK VISUAL GRID SURVIVOR TERMINAL (INVENTORY, CRAFTING & ENGRAMS)
# ==============================================================================
func build_survivor_terminal() -> void:
	crafting_modal.set_anchors_preset(Control.PRESET_CENTER)
	crafting_modal.offset_left = -590
	crafting_modal.offset_right = 590
	crafting_modal.offset_top = -392
	crafting_modal.offset_bottom = 392
	crafting_modal.add_theme_stylebox_override("panel", make_card_style(Color(0.05, 0.07, 0.09, 0.97), Color(0.38, 0.68, 0.58, 0.95), 14, 10))
	crafting_modal.hide()
	add_child(crafting_modal)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	crafting_modal.add_child(outer)

	# Top Navigation Bar
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 10)

	tab_inv_btn.text = "🎒  INVENTORY & CRAFTING  [I]"
	tab_inv_btn.custom_minimum_size = Vector2(265, 40)
	tab_inv_btn.pressed.connect(func(): switch_terminal_tab(0))
	nav.add_child(tab_inv_btn)

	tab_engram_btn.text = "⚡  ENGRAM UNLOCKS  [K]"
	tab_engram_btn.custom_minimum_size = Vector2(255, 40)
	tab_engram_btn.pressed.connect(func(): switch_terminal_tab(1))
	nav.add_child(tab_engram_btn)

	terminal_header_stats.bbcode_enabled = true
	terminal_header_stats.fit_content = true
	terminal_header_stats.scroll_active = false
	terminal_header_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_child(terminal_header_stats)

	var map_jump_btn := Button.new()
	map_jump_btn.text = "🗺 Map [M]"
	map_jump_btn.custom_minimum_size = Vector2(105, 38)
	map_jump_btn.pressed.connect(open_map_modal)
	nav.add_child(map_jump_btn)

	var pause_jump_btn := Button.new()
	pause_jump_btn.text = "Save / Menu [Esc]"
	pause_jump_btn.custom_minimum_size = Vector2(140, 38)
	pause_jump_btn.pressed.connect(open_pause_modal)
	nav.add_child(pause_jump_btn)

	var close_btn := Button.new()
	close_btn.text = "✕ Close [Tab]"
	close_btn.custom_minimum_size = Vector2(115, 38)
	close_btn.pressed.connect(close_all_modals)
	nav.add_child(close_btn)
	outer.add_child(nav)

	# --- SURVIVOR ATTRIBUTES & LEVEL-UP ALLOCATION BAR (Health, Stamina, Carry Weight & Move Speed!) ---
	var stats_bar := PanelContainer.new()
	stats_bar.add_theme_stylebox_override("panel", make_card_style(Color(0.06, 0.10, 0.12, 0.95), Color(0.36, 0.68, 0.56, 0.88), 8, 7))
	var stats_hb := HBoxContainer.new()
	stats_hb.add_theme_constant_override("separation", 10)
	stats_bar.add_child(stats_hb)

	player_stat_pts_lbl.bbcode_enabled = true
	player_stat_pts_lbl.fit_content = true
	player_stat_pts_lbl.scroll_active = false
	player_stat_pts_lbl.custom_minimum_size = Vector2(195, 0)
	stats_hb.add_child(player_stat_pts_lbl)

	survivor_stats_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	survivor_stats_row.add_theme_constant_override("separation", 8)
	stats_hb.add_child(survivor_stats_row)
	outer.add_child(stats_bar)

	# --- PAGE 1: SPLIT VISUAL BACKPACK GRID (LEFT) & CRAFTING WORKBENCH GRID (RIGHT) ---
	page_inv_craft.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_inv_craft.add_theme_constant_override("separation", 16)
	outer.add_child(page_inv_craft)

	# Left Half: Visual Backpack Grid + Selected Item Inspector + Interactive Hotbar Strip
	var left_pane := VBoxContainer.new()
	left_pane.custom_minimum_size = Vector2(548, 0)
	left_pane.add_theme_constant_override("separation", 8)
	page_inv_craft.add_child(left_pane)

	var bp_title := Label.new()
	bp_title.text = "BACKPACK SLOTS  (Left-Click Inspect • Right-Click Quick-Equip / Eat)"
	bp_title.add_theme_font_size_override("font_size", 13)
	bp_title.add_theme_color_override("font_color", Color("#9fd9c0"))
	left_pane.add_child(bp_title)

	var inv_scroll := ScrollContainer.new()
	inv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inv_grid.columns = 6
	inv_grid.add_theme_constant_override("h_separation", 6)
	inv_grid.add_theme_constant_override("v_separation", 6)
	inv_scroll.add_child(inv_grid)
	left_pane.add_child(inv_scroll)

	# Selected Item Inspector Card
	var item_insp_card := PanelContainer.new()
	item_insp_card.custom_minimum_size = Vector2(0, 108)
	item_insp_card.add_theme_stylebox_override("panel", make_card_style(Color(0.08, 0.11, 0.13, 0.95), Color(0.28, 0.46, 0.44, 0.85), 8, 6))
	var insp_hb := HBoxContainer.new()
	insp_hb.add_theme_constant_override("separation", 10)
	item_insp_card.add_child(insp_hb)

	item_inspector_icon.custom_minimum_size = Vector2(58, 58)
	item_inspector_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item_inspector_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	insp_hb.add_child(item_inspector_icon)

	item_inspector_text.bbcode_enabled = true
	item_inspector_text.fit_content = true
	item_inspector_text.scroll_active = false
	item_inspector_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	insp_hb.add_child(item_inspector_text)

	var act_vb := VBoxContainer.new()
	act_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	act_vb.add_theme_constant_override("separation", 4)
	item_equip_btn.text = "To Hotbar"
	item_equip_btn.custom_minimum_size = Vector2(105, 28)
	item_equip_btn.pressed.connect(_on_equip_selected_item)
	act_vb.add_child(item_equip_btn)

	item_use_btn.text = "Consume"
	item_use_btn.custom_minimum_size = Vector2(105, 28)
	item_use_btn.pressed.connect(_on_use_selected_item)
	act_vb.add_child(item_use_btn)

	item_drop_btn.text = "Discard"
	item_drop_btn.custom_minimum_size = Vector2(105, 26)
	item_drop_btn.pressed.connect(_on_drop_selected_item)
	act_vb.add_child(item_drop_btn)
	insp_hb.add_child(act_vb)
	left_pane.add_child(item_insp_card)

	# Interactive 8-Slot Hotbar Assignment Row inside Modal
	var hb_title := Label.new()
	hb_title.text = "HOTBAR [1–8]  (Click a Slot Below to Assign Selected Item • Right-Click to Clear)"
	hb_title.add_theme_font_size_override("font_size", 12)
	hb_title.add_theme_color_override("font_color", Color("#e8d99e"))
	left_pane.add_child(hb_title)

	modal_hotbar_row.add_theme_constant_override("separation", 5)
	left_pane.add_child(modal_hotbar_row)

	# Right Half: Category Filters + Visual Unlocked Recipe Grid + Workbench Detail Card
	var right_pane := VBoxContainer.new()
	right_pane.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_pane.add_theme_constant_override("separation", 8)
	page_inv_craft.add_child(right_pane)

	var cr_hdr := HBoxContainer.new()
	var cr_title := Label.new()
	cr_title.text = "CRAFTING RECIPES  (Click Recipe • Press [E] to Craft)"
	cr_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cr_title.add_theme_font_size_override("font_size", 13)
	cr_title.add_theme_color_override("font_color", Color("#87e8ff"))
	cr_hdr.add_child(cr_title)

	var unlock_more_btn := Button.new()
	unlock_more_btn.text = "⚡ Learn More Recipes (%d EP)" % GameState.engram_points
	unlock_more_btn.name = "UnlockMoreBtn"
	unlock_more_btn.pressed.connect(func(): switch_terminal_tab(1))
	cr_hdr.add_child(unlock_more_btn)
	right_pane.add_child(cr_hdr)

	filter_row.add_theme_constant_override("separation", 6)
	for f_name: String in ["All", "Tools", "Ammo", "Gear", "Structures"]:
		var fb := Button.new()
		fb.text = f_name
		fb.toggle_mode = true
		fb.button_pressed = (f_name == active_craft_filter)
		fb.custom_minimum_size = Vector2(96, 30)
		fb.pressed.connect(func():
			active_craft_filter = f_name
			populate_inventory_and_crafting()
		)
		filter_row.add_child(fb)
	right_pane.add_child(filter_row)

	var rec_scroll := ScrollContainer.new()
	rec_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	recipe_grid.columns = 6
	recipe_grid.add_theme_constant_override("h_separation", 6)
	recipe_grid.add_theme_constant_override("v_separation", 6)
	rec_scroll.add_child(recipe_grid)
	right_pane.add_child(rec_scroll)

	# Bottom-Right Selected Recipe Crafting Workbench Card
	var wb_card := PanelContainer.new()
	wb_card.custom_minimum_size = Vector2(0, 178)
	wb_card.add_theme_stylebox_override("panel", make_card_style(Color(0.07, 0.11, 0.13, 0.96), Color(0.32, 0.68, 0.76, 0.90), 10, 8))
	var wb_vb := VBoxContainer.new()
	wb_vb.add_theme_constant_override("separation", 8)
	wb_card.add_child(wb_vb)

	var wb_top := HBoxContainer.new()
	wb_top.add_theme_constant_override("separation", 12)
	craft_inspector_icon.custom_minimum_size = Vector2(60, 60)
	craft_inspector_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	craft_inspector_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wb_top.add_child(craft_inspector_icon)

	craft_inspector_title.bbcode_enabled = true
	craft_inspector_title.fit_content = true
	craft_inspector_title.scroll_active = false
	craft_inspector_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wb_top.add_child(craft_inspector_title)
	wb_vb.add_child(wb_top)

	craft_ingredients_row.add_theme_constant_override("separation", 8)
	wb_vb.add_child(craft_ingredients_row)

	var craft_btns := HBoxContainer.new()
	craft_btns.alignment = BoxContainer.ALIGNMENT_END
	craft_btns.add_theme_constant_override("separation", 10)

	craft_prompt_lbl.text = "Click a recipe above, then press [E] to craft."
	craft_prompt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	craft_prompt_lbl.add_theme_font_size_override("font_size", 12)
	craft_prompt_lbl.add_theme_color_override("font_color", Color("#9ef7ad"))
	craft_btns.add_child(craft_prompt_lbl)

	craft_one_btn.text = "🔨 Craft  [E]"
	craft_one_btn.custom_minimum_size = Vector2(156, 36)
	craft_one_btn.pressed.connect(func(): _craft_selected_batches(1))
	craft_btns.add_child(craft_one_btn)
	wb_vb.add_child(craft_btns)
	right_pane.add_child(wb_card)

	# --- PAGE 2: ENGRAM UNLOCKS MATRIX (SPEND LEVEL-UP ENGRAM POINTS!) ---
	page_engrams.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_engrams.add_theme_constant_override("separation", 10)
	page_engrams.hide()
	outer.add_child(page_engrams)

	var eng_top := HBoxContainer.new()
	eng_top.add_theme_constant_override("separation", 14)
	engram_points_banner.bbcode_enabled = true
	engram_points_banner.fit_content = true
	engram_points_banner.scroll_active = false
	engram_points_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eng_top.add_child(engram_points_banner)

	var respec_btn := Button.new()
	respec_btn.text = "↺ Mindwipe Respec (Refund All EP)"
	respec_btn.custom_minimum_size = Vector2(245, 36)
	respec_btn.pressed.connect(func():
		GameState.respec_engrams()
		populate_engrams_page()
	)
	eng_top.add_child(respec_btn)
	page_engrams.add_child(eng_top)

	var eng_scroll := ScrollContainer.new()
	eng_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	engram_tiers_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	engram_tiers_box.add_theme_constant_override("separation", 10)
	eng_scroll.add_child(engram_tiers_box)
	page_engrams.add_child(eng_scroll)

	var eng_prev := PanelContainer.new()
	eng_prev.custom_minimum_size = Vector2(0, 92)
	eng_prev.add_theme_stylebox_override("panel", make_card_style(Color(0.07, 0.10, 0.13, 0.96), Color(0.95, 0.78, 0.34, 0.90), 10, 8))
	var ep_hb := HBoxContainer.new()
	ep_hb.add_theme_constant_override("separation", 14)
	eng_prev.add_child(ep_hb)

	engram_preview_icon.custom_minimum_size = Vector2(58, 58)
	engram_preview_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	engram_preview_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ep_hb.add_child(engram_preview_icon)

	engram_preview_text.bbcode_enabled = true
	engram_preview_text.fit_content = true
	engram_preview_text.scroll_active = false
	engram_preview_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ep_hb.add_child(engram_preview_text)
	page_engrams.add_child(eng_prev)

# ==============================================================================
# HOMESTEAD SUPPLY CHEST STORAGE MODAL (SIDE-BY-SIDE BACKPACK <-> CHEST TRANSFER)
# ==============================================================================
func build_chest_modal() -> void:
	chest_modal.set_anchors_preset(Control.PRESET_CENTER)
	chest_modal.offset_left = -575
	chest_modal.offset_right = 575
	chest_modal.offset_top = -340
	chest_modal.offset_bottom = 340
	chest_modal.add_theme_stylebox_override("panel", make_card_style(Color(0.05, 0.07, 0.09, 0.97), Color(0.88, 0.68, 0.34, 0.96), 14, 10))
	chest_modal.hide()
	add_child(chest_modal)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	chest_modal.add_child(outer)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	var title := Label.new()
	title.text = "📦  HOMESTEAD SUPPLY CHEST  —  ITEM STORAGE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color("#ffe08c"))
	hdr.add_child(title)

	var store_res_btn := Button.new()
	store_res_btn.text = "📥 Store All Raw Resources"
	store_res_btn.custom_minimum_size = Vector2(210, 36)
	store_res_btn.pressed.connect(func():
		if is_instance_valid(active_chest_node):
			var moved := deposit_all_resources_to_chest(active_chest_node)
			if moved > 0:
				push_toast("Stored %d resource items into Supply Chest!" % moved)
	)
	hdr.add_child(store_res_btn)

	var take_all_btn := Button.new()
	take_all_btn.text = "📤 Take All"
	take_all_btn.custom_minimum_size = Vector2(130, 36)
	take_all_btn.pressed.connect(func():
		if is_instance_valid(active_chest_node):
			var taken := take_all_from_chest(active_chest_node)
			if taken > 0:
				push_toast("Retrieved %d items from Supply Chest!" % taken)
	)
	hdr.add_child(take_all_btn)

	var close_b := Button.new()
	close_b.text = "✕ Close [Esc / Tab]"
	close_b.custom_minimum_size = Vector2(148, 36)
	close_b.pressed.connect(close_all_modals)
	hdr.add_child(close_b)
	outer.add_child(hdr)

	chest_summary_lbl.bbcode_enabled = true
	chest_summary_lbl.fit_content = true
	chest_summary_lbl.scroll_active = false
	outer.add_child(chest_summary_lbl)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 18)
	outer.add_child(split)

	# Left Column: Survivor Backpack
	var bp_col := VBoxContainer.new()
	bp_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bp_col.add_theme_constant_override("separation", 6)
	split.add_child(bp_col)

	var bp_hdr := Label.new()
	bp_hdr.text = "🎒 YOUR BACKPACK  (Click Item -> Deposit into Chest)"
	bp_hdr.add_theme_font_size_override("font_size", 13)
	bp_hdr.add_theme_color_override("font_color", Color("#9ef5c6"))
	bp_col.add_child(bp_hdr)

	var bp_scroll := ScrollContainer.new()
	bp_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chest_bp_grid.columns = 6
	chest_bp_grid.add_theme_constant_override("h_separation", 6)
	chest_bp_grid.add_theme_constant_override("v_separation", 6)
	bp_scroll.add_child(chest_bp_grid)
	bp_col.add_child(bp_scroll)

	# Right Column: Supply Chest Container (24 Slots)
	var box_col := VBoxContainer.new()
	box_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box_col.add_theme_constant_override("separation", 6)
	split.add_child(box_col)

	var box_hdr := Label.new()
	box_hdr.text = "📦 SUPPLY CHEST CONTENTS  (Click Item -> Withdraw to Backpack)"
	box_hdr.add_theme_font_size_override("font_size", 13)
	box_hdr.add_theme_color_override("font_color", Color("#ffe08a"))
	box_col.add_child(box_hdr)

	var box_scroll := ScrollContainer.new()
	box_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chest_box_grid.columns = 6
	chest_box_grid.add_theme_constant_override("h_separation", 6)
	chest_box_grid.add_theme_constant_override("v_separation", 6)
	box_scroll.add_child(chest_box_grid)
	box_col.add_child(box_scroll)

# ==============================================================================
# ESCAPE PAUSE & SAVE / LOAD MODAL (TWO-COLUMN AAA ARCHITECTURAL LAYOUT)
# ==============================================================================
func build_pause_modal() -> void:
	pause_modal.set_anchors_preset(Control.PRESET_CENTER)
	pause_modal.offset_left = -485
	pause_modal.offset_right = 485
	pause_modal.offset_top = -290
	pause_modal.offset_bottom = 290
	pause_modal.add_theme_stylebox_override("panel", MenuUIKit.make_glass_panel_style(
		Color(0.040, 0.060, 0.076, 0.97), MenuUIKit.COL_BORDER_GOLD, 24, 8, true
	))
	pause_modal.hide()
	add_child(pause_modal)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	pause_modal.add_child(columns)

	# Left Column: Brand Header & Architectural Navigation Stack
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(276, 0)
	left_col.add_theme_constant_override("separation", 9)
	columns.add_child(left_col)

	var brand_hb := HBoxContainer.new()
	brand_hb.add_theme_constant_override("separation", 12)
	brand_hb.add_child(MenuUIKit.ChimeraCrest.new(44.0))
	var brand_vb := VBoxContainer.new()
	brand_vb.add_theme_constant_override("separation", 1)
	var eye_lbl := Label.new()
	eye_lbl.text = "EXPEDITION PAUSED"
	eye_lbl.add_theme_font_size_override("font_size", 11)
	eye_lbl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	brand_vb.add_child(eye_lbl)
	var ttl_lbl := Label.new()
	ttl_lbl.text = "CHIMERA WILD"
	ttl_lbl.add_theme_font_size_override("font_size", 22)
	ttl_lbl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	brand_vb.add_child(ttl_lbl)
	brand_hb.add_child(brand_vb)
	left_col.add_child(brand_hb)

	pause_status_lbl.text = "World & Wildlife Frozen"
	pause_status_lbl.add_theme_font_size_override("font_size", 12)
	pause_status_lbl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	left_col.add_child(pause_status_lbl)

	var rule_l := ColorRect.new()
	rule_l.custom_minimum_size = Vector2(0, 1)
	rule_l.color = Color(0.26, 0.36, 0.40, 0.55)
	left_col.add_child(rule_l)

	var resume_blade := MenuUIKit.NavBlade.new("resume", "RESUME EXPEDITION", "Return to island [Esc]", false, true, false)
	pause_resume_btn = resume_blade
	resume_blade.pressed.connect(func():
		if _slots_opened_from_title:
			open_title_screen()
		else:
			close_all_modals()
	)
	left_col.add_child(resume_blade)

	var inv_blade := MenuUIKit.NavBlade.new("inventory", "SURVIVOR TERMINAL", "Inventory & Engrams [Tab]", true, false, false)
	inv_blade.pressed.connect(func(): open_survivor_terminal(0))
	left_col.add_child(inv_blade)

	var map_blade := MenuUIKit.NavBlade.new("map", "EXPLORER MAP", "Topography & Tames [M]", true, false, false)
	map_blade.pressed.connect(open_map_modal)
	left_col.add_child(map_blade)

	var cfg_blade := MenuUIKit.NavBlade.new("settings", "PC SETTINGS", "Controls, Display & Audio", true, false, false)
	cfg_blade.pressed.connect(func(): open_settings_modal(_slots_opened_from_title))
	left_col.add_child(cfg_blade)

	var spacer_l := Control.new()
	spacer_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(spacer_l)

	var rule_b := ColorRect.new()
	rule_b.custom_minimum_size = Vector2(0, 1)
	rule_b.color = Color(0.26, 0.36, 0.40, 0.45)
	left_col.add_child(rule_b)

	var title_exit_blade := MenuUIKit.NavBlade.new("title", "SAVE & EXIT TO TITLE", "", false, false, false)
	title_exit_blade.pressed.connect(func():
		if not _slots_opened_from_title:
			GameState.save_game_to_slot(0, world_ref, survivor_ref, true)
		open_title_screen()
	)
	left_col.add_child(title_exit_blade)

	var quit_blade := MenuUIKit.NavBlade.new("quit", "QUIT TO DESKTOP", "", false, false, true)
	quit_blade.pressed.connect(func():
		if not _slots_opened_from_title:
			GameState.save_game_to_slot(0, world_ref, survivor_ref, true)
		get_tree().paused = false
		get_tree().quit()
	)
	left_col.add_child(quit_blade)

	# Vertical Architectural Divider
	var v_div := ColorRect.new()
	v_div.custom_minimum_size = Vector2(1, 0)
	v_div.color = Color(0.24, 0.34, 0.38, 0.55)
	columns.add_child(v_div)

	# Right Column: Expedition Archives (Save & Load Slots)
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 12)
	columns.add_child(right_col)

	var r_hdr := HBoxContainer.new()
	r_hdr.add_theme_constant_override("separation", 12)
	var r_ttl_vb := VBoxContainer.new()
	r_ttl_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_ttl_vb.add_theme_constant_override("separation", 2)
	var r_eye := Label.new()
	r_eye.text = "EXPEDITION ARCHIVES   •   QUICK-SAVE [F5]   •   QUICK-LOAD [F8]"
	r_eye.add_theme_font_size_override("font_size", 11)
	r_eye.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	r_ttl_vb.add_child(r_eye)
	var r_ttl := Label.new()
	r_ttl.text = "SAVE & LOAD EXPEDITION SLOTS"
	r_ttl.add_theme_font_size_override("font_size", 18)
	r_ttl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	r_ttl_vb.add_child(r_ttl)
	r_hdr.add_child(r_ttl_vb)

	var fresh_btn := Button.new()
	fresh_btn.text = "Reset Fresh World"
	fresh_btn.custom_minimum_size = Vector2(148, 34)
	fresh_btn.pressed.connect(func():
		start_new_expedition_from_menu(GameState.death_keep_inventory)
	)
	r_hdr.add_child(fresh_btn)
	right_col.add_child(r_hdr)

	save_slots_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	save_slots_box.add_theme_constant_override("separation", 10)
	right_col.add_child(save_slots_box)

# ==============================================================================
# TIER-3 GENE CRUCIBLE MODAL
# ==============================================================================
func build_crucible_modal() -> void:
	crucible_modal.set_anchors_preset(Control.PRESET_CENTER)
	crucible_modal.offset_left = -520; crucible_modal.offset_right = 520
	crucible_modal.offset_top = -335; crucible_modal.offset_bottom = 335
	crucible_modal.add_theme_stylebox_override("panel", make_card_style(Color(0.05, 0.09, 0.12, 0.97), Color(0.22, 0.88, 0.96, 0.96), 14, 10))
	crucible_modal.hide()
	add_child(crucible_modal)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	crucible_modal.add_child(vb)

	var hdr := HBoxContainer.new()
	var title := Label.new()
	title.text = "🧬 TIER-3 GENE CRUCIBLE — SELECTIVE GENE EDITING & DIRECTED MUTATION LAB"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#66f3ff"))
	hdr.add_child(title)

	var close_b := Button.new()
	close_b.text = "Close [Esc]"
	close_b.pressed.connect(close_all_modals)
	hdr.add_child(close_b)
	vb.add_child(hdr)

	var pair_row := HBoxContainer.new()
	pair_row.add_theme_constant_override("separation", 12)
	var s_lbl := Label.new(); s_lbl.text = "Sire (♂):"
	pair_row.add_child(s_lbl)
	sire_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sire_select.item_selected.connect(func(_i: int): _refresh_crucible_preview())
	pair_row.add_child(sire_select)

	var d_lbl := Label.new(); d_lbl.text = "Dam (♀):"
	pair_row.add_child(d_lbl)
	dam_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dam_select.item_selected.connect(func(_i: int): _refresh_crucible_preview())
	pair_row.add_child(dam_select)
	vb.add_child(pair_row)

	var cmp_panel := PanelContainer.new()
	cmp_panel.custom_minimum_size = Vector2(0, 150)
	cmp_panel.add_theme_stylebox_override("panel", make_card_style(Color(0.04, 0.06, 0.08, 0.92), Color(0.22, 0.45, 0.54, 0.8)))
	parent_compare_label.bbcode_enabled = true
	parent_compare_label.fit_content = true
	cmp_panel.add_child(parent_compare_label)
	vb.add_child(cmp_panel)

	var locks_row := HBoxContainer.new()
	locks_row.add_theme_constant_override("separation", 16)
	lock_best_stats_chk.text = "Lock Best Parent Stat Points (HP/Stam/Melee/Spd)"
	lock_best_stats_chk.button_pressed = true
	locks_row.add_child(lock_best_stats_chk)

	coat_source_opt.add_item("Coat: Auto Blend", 0)
	coat_source_opt.add_item("Coat: Lock Sire (♂)", 1)
	coat_source_opt.add_item("Coat: Lock Dam (♀)", 2)
	locks_row.add_child(coat_source_opt)

	overdrive_chk.text = "High-Voltage Overdrive (48% Bonus Color+Stat Mut!)"
	overdrive_chk.button_pressed = true
	locks_row.add_child(overdrive_chk)
	vb.add_child(locks_row)

	var mut_lbl := Label.new()
	mut_lbl.text = "INTENTIONAL MUTAGEN SPLICE — Choose a Physical 3D Organ or Mythic Ability to Engineer:"
	mut_lbl.add_theme_color_override("font_color", Color("#ffd573"))
	vb.add_child(mut_lbl)

	mutation_select.custom_minimum_size = Vector2(0, 38)
	vb.add_child(mutation_select)

	crucible_status_label.add_theme_color_override("font_color", Color("#b8f5d2"))
	vb.add_child(crucible_status_label)

	var act_row := HBoxContainer.new()
	act_row.alignment = BoxContainer.ALIGNMENT_END
	var synth_btn := Button.new()
	synth_btn.text = "🧬 Synthesize & Incubate Engineered Embryo!"
	synth_btn.custom_minimum_size = Vector2(360, 46)
	synth_btn.pressed.connect(_on_synthesize_pressed)
	act_row.add_child(synth_btn)
	vb.add_child(act_row)

func build_dino_inspect_modal() -> void:
	dino_modal.set_anchors_preset(Control.PRESET_CENTER)
	dino_modal.offset_left = -460; dino_modal.offset_right = 460
	dino_modal.offset_top = -325; dino_modal.offset_bottom = 325
	dino_modal.add_theme_stylebox_override("panel", make_card_style(Color(0.05, 0.08, 0.10, 0.97), Color(0.42, 0.84, 0.66, 0.96), 14, 10))
	dino_modal.hide()
	add_child(dino_modal)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	dino_modal.add_child(outer)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	var title := Label.new()
	title.text = "🦖  TAMED COMPANION SHEET  —  LEVEL UP, CUSTOM NAME, STANCE & FORAGING"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color("#9ef7c8"))
	hdr.add_child(title)

	var close_b := Button.new()
	close_b.text = "✕ Close [F / Esc]"
	close_b.custom_minimum_size = Vector2(140, 34)
	close_b.pressed.connect(close_all_modals)
	hdr.add_child(close_b)
	outer.add_child(hdr)

	# Row 1: Editable Nickname + Rename Button + Feed & Heal Button
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	var nm_lbl := Label.new()
	nm_lbl.text = "Nickname:"
	nm_lbl.add_theme_color_override("font_color", Color("#b8d9ce"))
	name_row.add_child(nm_lbl)

	dino_name_edit.placeholder_text = "Enter custom dinosaur nickname..."
	dino_name_edit.max_length = 26
	dino_name_edit.custom_minimum_size = Vector2(260, 36)
	dino_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dino_name_edit.text_submitted.connect(func(new_txt: String):
		if is_instance_valid(active_inspect_dino):
			active_inspect_dino.set_custom_nickname(new_txt)
			dino_name_edit.release_focus()
			populate_dino_inspect_modal()
	)
	name_row.add_child(dino_name_edit)

	var rename_btn := Button.new()
	rename_btn.text = "✏ Save Name"
	rename_btn.custom_minimum_size = Vector2(128, 36)
	rename_btn.pressed.connect(func():
		if is_instance_valid(active_inspect_dino):
			active_inspect_dino.set_custom_nickname(dino_name_edit.text)
			dino_name_edit.release_focus()
			populate_dino_inspect_modal()
	)
	name_row.add_child(rename_btn)

	dino_feed_btn.text = "🍖 Feed & Heal"
	dino_feed_btn.custom_minimum_size = Vector2(150, 36)
	dino_feed_btn.pressed.connect(func():
		if is_instance_valid(active_inspect_dino):
			active_inspect_dino.feed_to_heal()
			populate_dino_inspect_modal()
	)
	name_row.add_child(dino_feed_btn)
	outer.add_child(name_row)

	# Row 2: Genetics, Lineage, Coat & Mutations Card
	var info_card := PanelContainer.new()
	info_card.add_theme_stylebox_override("panel", make_card_style(Color(0.06, 0.10, 0.12, 0.94), Color(0.28, 0.56, 0.58, 0.85), 10, 8))
	dino_header_lbl.bbcode_enabled = true
	dino_header_lbl.fit_content = true
	dino_header_lbl.scroll_active = false
	info_card.add_child(dino_header_lbl)
	outer.add_child(info_card)

	# Row 3: Split Columns — Left: Dino XP & Stat Point Allocation | Right: Stances & Auto-Foraging Bag
	var body_hb := HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 14)
	outer.add_child(body_hb)

	var left_card := PanelContainer.new()
	left_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_card.add_theme_stylebox_override("panel", make_card_style(Color(0.06, 0.09, 0.11, 0.94), Color(0.38, 0.72, 0.54, 0.88), 10, 8))
	var left_vb := VBoxContainer.new()
	left_vb.add_theme_constant_override("separation", 8)
	left_card.add_child(left_vb)

	dino_xp_banner.bbcode_enabled = true
	dino_xp_banner.fit_content = true
	dino_xp_banner.scroll_active = false
	left_vb.add_child(dino_xp_banner)

	dino_stats_box.add_theme_constant_override("separation", 7)
	left_vb.add_child(dino_stats_box)
	body_hb.add_child(left_card)

	var right_card := PanelContainer.new()
	right_card.custom_minimum_size = Vector2(365, 0)
	right_card.add_theme_stylebox_override("panel", make_card_style(Color(0.07, 0.10, 0.11, 0.94), Color(0.56, 0.68, 0.40, 0.88), 10, 8))
	var right_vb := VBoxContainer.new()
	right_vb.add_theme_constant_override("separation", 10)
	right_card.add_child(right_vb)

	var st_hdr := Label.new()
	st_hdr.text = "COMPANION BEHAVIOR & HOMESTEAD FORAGING"
	st_hdr.add_theme_font_size_override("font_size", 13)
	st_hdr.add_theme_color_override("font_color", Color("#ffe088"))
	right_vb.add_child(st_hdr)

	dino_stance_row.add_theme_constant_override("separation", 6)
	right_vb.add_child(dino_stance_row)

	dino_forage_lbl.bbcode_enabled = true
	dino_forage_lbl.fit_content = true
	dino_forage_lbl.scroll_active = false
	dino_forage_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vb.add_child(dino_forage_lbl)

	dino_collect_btn.text = "📦 Collect Foraged Resources"
	dino_collect_btn.custom_minimum_size = Vector2(0, 40)
	dino_collect_btn.pressed.connect(func():
		if is_instance_valid(active_inspect_dino):
			active_inspect_dino.collect_foraged_loot()
			populate_dino_inspect_modal()
	)
	right_vb.add_child(dino_collect_btn)
	body_hb.add_child(right_card)

func populate_dino_inspect_modal() -> void:
	if not is_instance_valid(active_inspect_dino) or active_inspect_dino.is_dead:
		close_all_modals()
		return
	var d := active_inspect_dino
	if not dino_name_edit.has_focus():
		dino_name_edit.text = str(d.dna.get("nickname", "Dino"))

	var sp_def: Dictionary = Genome.SPECIES_DEFS.get(d.species_id, Genome.SPECIES_DEFS["raptor"])
	var sp_name := str(sp_def.get("name", d.species_id.capitalize()))
	var diet_txt := "Carnivore (Heals w/ Meat)" if str(sp_def.get("diet", "herbivore")) == "carnivore" else "Herbivore (Heals w/ Berries)"
	var sex_s := "♂ Male" if str(d.dna.get("sex", "M")) == "M" else "♀ Female"
	var imp_s := "  •  [color=#87f5ff]★ Rider Imprinted (+20% HP/Melee)[/color]" if bool(d.dna.get("imprinted", false)) else ""
	var muts: Array = d.dna.get("mutations", [])
	var mut_titles: Array[String] = []
	for m in muts:
		if Genome.MUTATION_CATALOG.has(str(m)):
			mut_titles.append(str(Genome.MUTATION_CATALOG[str(m)]["title"]))
	var mut_str := "Wild Type (Breed in Tier-3 Gene Crucible to engineer organs)" if mut_titles.is_empty() else ", ".join(mut_titles)
	var pat_idx := clampi(int(d.dna.get("coat", {}).get("pattern_type", 0)), 0, Genome.PATTERN_NAMES.size() - 1)

	dino_header_lbl.text = "[b][color=#9ef7cb]%s[/color][/b]  [color=#b8dad0](%s • %s • Lv %d • Gen %d)[/color]   •   [color=#ffd991]%s[/color]%s\n" % [
		str(d.dna.get("nickname", sp_name)), sp_name, sex_s, int(d.dna.get("level", 1)), int(d.dna.get("generation", 0)), diet_txt, imp_s
	] + "[color=#c4dcd3]Lineage: %s   •   Coat Pattern: %s   •   Mutations (%d): [color=#84f2ff]%s[/color][/color]" % [
		str(d.dna.get("lineage", "Wild-Caught")), Genome.PATTERN_NAMES[pat_idx], int(d.dna.get("mutation_count", 0)), mut_str
	]

	var cur_xp := float(d.dna.get("dino_xp", 0.0))
	var next_xp := d.xp_for_next_dino_level()
	var unspent := int(d.dna.get("unspent_points", 0))
	var pts_txt := ("[b][color=#ffe46b]★ %d UNSPENT LEVEL-UP POINT(S) AVAILABLE![/color][/b]" % unspent) if unspent > 0 else "[color=#9ab8ae]Ride, fight, or harvest together to earn Dino Level-Up Points[/color]"
	dino_xp_banner.text = "[b][color=#92f5c0]DINO LEVEL %d[/color][/b]  [color=#b6d1c8](+%d Tamed Levels • XP %.0f / %.0f)[/color]\n%s" % [
		int(d.dna.get("level", 1)), int(d.dna.get("tamed_levels", 0)), cur_xp, next_xp, pts_txt
	]

	clear_children(dino_stats_box)
	var stat_rows := [
		{"key": "hp", "title": "❤️ Max Health", "val": "%.0f / %.0f" % [d.health, d.max_hp], "pts": int(d.dna["stat_points"].get("hp", 0)), "col": "#ff8f7d"},
		{"key": "stamina", "title": "⚡ Max Stamina", "val": "%.0f / %.0f" % [d.stamina, d.max_stam], "pts": int(d.dna["stat_points"].get("stamina", 0)), "col": "#7be8ff"},
		{"key": "melee", "title": "🦷 Melee Damage", "val": "%.0f Base Dmg" % Genome.melee_damage(d.dna), "pts": int(d.dna["stat_points"].get("melee", 0)), "col": "#ffb870"},
		{"key": "speed", "title": "💨 Move / Flight Speed", "val": "%.0f%%" % (Genome.speed_multiplier(d.dna) * 100.0), "pts": int(d.dna["stat_points"].get("speed", 0)), "col": "#a6f59e"},
	]
	for sr: Dictionary in stat_rows:
		var s_key := str(sr["key"])
		var row_p := PanelContainer.new()
		row_p.add_theme_stylebox_override("panel", make_card_style(Color(0.08, 0.12, 0.14, 0.92), Color(0.26, 0.42, 0.40, 0.85), 7, 6))
		var rhb := HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 10)
		row_p.add_child(rhb)

		var r_lbl := RichTextLabel.new()
		r_lbl.bbcode_enabled = true
		r_lbl.fit_content = true
		r_lbl.scroll_active = false
		r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r_lbl.text = "[b][color=%s]%s[/color][/b]  [color=#8eb0a6](%d Gene Pts)[/color]\n[color=#e8f7f0]%s[/color]" % [
			str(sr["col"]), str(sr["title"]), int(sr["pts"]), str(sr["val"])
		]
		rhb.add_child(r_lbl)

		var up_btn := Button.new()
		up_btn.text = "+ Level Up" if unspent > 0 else "Locked"
		up_btn.disabled = (unspent <= 0)
		up_btn.custom_minimum_size = Vector2(106, 36)
		if unspent > 0:
			up_btn.modulate = Color("#ffe98a")
		up_btn.pressed.connect(func():
			if is_instance_valid(active_inspect_dino) and active_inspect_dino.spend_dino_level_point(s_key):
				populate_dino_inspect_modal()
		)
		rhb.add_child(up_btn)
		dino_stats_box.add_child(row_p)

	clear_children(dino_stance_row)
	var stances := [
		{"id": "follow", "lbl": "🏃 Follow"},
		{"id": "stay", "lbl": "🛑 Stay"},
		{"id": "forage", "lbl": "🌿 Forage"},
		{"id": "passive", "lbl": "🕊 Passive"},
	]
	for st_def: Dictionary in stances:
		var st_id := str(st_def["id"])
		var sb := Button.new()
		sb.text = str(st_def["lbl"])
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.custom_minimum_size = Vector2(0, 34)
		var is_cur := (d.stance == st_id)
		sb.modulate = Color("#98ffbe") if is_cur else Color("#b6c9c2")
		sb.pressed.connect(func():
			if is_instance_valid(active_inspect_dino):
				active_inspect_dino.set_tamed_stance(st_id)
				SoundFX.play_2d("ui_click", -5.0, 1.1)
				populate_dino_inspect_modal()
		)
		dino_stance_row.add_child(sb)

	var specialty := "Raw Meat, Hide & Keratin"
	if d.species_id == "ankylo":
		specialty = "Metal Ore, Stone, Flint & Primeval Crystal"
	elif d.species_id == "brachio":
		specialty = "Canopy Wood, Thatch, Berries, Fiber & Amber Resin"
	elif d.species_id in ["stego", "ceratops"]:
		specialty = "Tintoberries, Mejoberries, Narcoberries, Fiber & Thatch"
	elif d.species_id == "woolly_rhino":
		specialty = "Wood, Thatch, Berries & Fiber"

	var bag_tot := d.forage_bag_total()
	var bag_lines: Array[String] = []
	for fk: String in d.forage_bag.keys():
		var fcnt := int(d.forage_bag[fk])
		if fcnt > 0:
			var fnm := str(GameState.ITEM_INFO.get(fk, {}).get("name", fk))
			bag_lines.append("• %s ×%d" % [fnm, fcnt])
	var bag_summary := "[color=#88a69d]Saddlebags empty — switch stance to [b]🌿 Forage[/b] while parked at your homestead to gather passively![/color]" if bag_lines.is_empty() else "[color=#b8f7d0]" + "\n".join(bag_lines) + "[/color]"

	dino_forage_lbl.text = "[color=#c5ded5][b]Foraging Specialty:[/b] %s[/color]\n[color=#9ec4b8]Active Mode: [b]%s[/b][/color]\n\n[b][color=#ffe088]📦 Saddlebag Loot (%d / 120):[/color][/b]\n%s" % [
		specialty, d.stance.to_upper(), bag_tot, bag_summary
	]
	dino_collect_btn.disabled = (bag_tot <= 0)
	dino_collect_btn.text = ("📦 Collect %d Foraged Item(s)" % bag_tot) if bag_tot > 0 else "📦 Saddlebag Empty (0)"
	dino_feed_btn.disabled = (d.health >= d.max_hp - 0.5 and d.stamina >= d.max_stam - 0.5)

# ==============================================================================
# 3D SCENIC TITLE SCREEN, CONTEXT DRAWERS, CINEMATIC LOADER & TABBED PC SETTINGS
# ==============================================================================
func build_title_screen() -> void:
	title_screen_panel.name = "ScenicTitleScreen"
	title_screen_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_screen_panel.hide()
	add_child(title_screen_panel)

	# 1. Atmospheric Gradient Scrim (Smooth obsidian fade on left, crystal-clear 3D vista on right)
	title_scrim_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_scrim_rect.color = Color(0.02, 0.04, 0.05, 1.0)
	title_scrim_rect.material = MenuUIKit.get_title_scrim_material()
	title_scrim_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_screen_panel.add_child(title_scrim_rect)

	# 2. Left Architectural Brand Lockup & Navigation Blade Stack (No clunky box wrapper!)
	var left_nav := VBoxContainer.new()
	left_nav.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	left_nav.offset_left = 74
	left_nav.offset_right = 504
	left_nav.offset_top = -275
	left_nav.offset_bottom = 245
	left_nav.alignment = BoxContainer.ALIGNMENT_CENTER
	left_nav.add_theme_constant_override("separation", 10)
	title_screen_panel.add_child(left_nav)

	var brand_hb := HBoxContainer.new()
	brand_hb.add_theme_constant_override("separation", 16)
	brand_hb.add_child(MenuUIKit.ChimeraCrest.new(58.0))

	var brand_vb := VBoxContainer.new()
	brand_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	brand_vb.add_theme_constant_override("separation", 2)

	var eyebrow := Label.new()
	eyebrow.text = "PREHISTORIC SURVIVAL  •  DIRECTED EVOLUTION"
	eyebrow.add_theme_font_size_override("font_size", 11)
	eyebrow.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	brand_vb.add_child(eyebrow)

	var logo := Label.new()
	logo.text = "CHIMERA WILD"
	logo.add_theme_font_size_override("font_size", 42)
	logo.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	logo.add_theme_color_override("font_outline_color", Color("#050a0d"))
	logo.add_theme_constant_override("outline_size", 6)
	brand_vb.add_child(logo)
	brand_hb.add_child(brand_vb)
	left_nav.add_child(brand_hb)

	# Architectural Burnished-Gold & Jade Divider Rule
	var rule_canvas := Control.new()
	rule_canvas.custom_minimum_size = Vector2(0, 12)
	rule_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_canvas.draw.connect(func():
		var rw := rule_canvas.size.x
		rule_canvas.draw_line(Vector2(0, 6), Vector2(rw, 6), Color(0.28, 0.40, 0.42, 0.45), 1.0)
		rule_canvas.draw_rect(Rect2(Vector2(0, 5), Vector2(104, 2.5)), MenuUIKit.COL_BORDER_GOLD, true)
		var dm := PackedVector2Array([Vector2(110, 2.5), Vector2(113.5, 6), Vector2(110, 9.5), Vector2(106.5, 6)])
		rule_canvas.draw_colored_polygon(dm, MenuUIKit.COL_BORDER_GOLD)
	)
	left_nav.add_child(rule_canvas)

	var tagline := Label.new()
	tagline.text = "Survive a living six-biome primeval island, tame & evolve apex mounts, build a sculpted homestead, and engineer mythic genetics."
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tagline.add_theme_font_size_override("font_size", 13)
	tagline.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	left_nav.add_child(tagline)

	var nav_gap := Control.new()
	nav_gap.custom_minimum_size = Vector2(0, 8)
	left_nav.add_child(nav_gap)

	# Primary Navigation Blades
	title_continue_btn = MenuUIKit.NavBlade.new("play", "CONTINUE EXPEDITION", "No saved expedition recorded yet", false, true, false)
	title_continue_btn.pressed.connect(func():
		var slot_idx := GameState.find_most_recent_save_slot()
		if slot_idx >= 0 and GameState.load_game_from_slot(slot_idx, world_ref, survivor_ref):
			SoundFX.play_2d("ui_click", -5.0, 1.05)
			dismiss_title_screen()
	)
	left_nav.add_child(title_continue_btn)

	title_new_btn = MenuUIKit.NavBlade.new("compass", "NEW EXPEDITION", "Select ruleset & begin fresh island world", true, false, false)
	title_new_btn.pressed.connect(func():
		SoundFX.play_2d("ui_click", -6.0, 1.08)
		_toggle_title_drawer("new")
	)
	left_nav.add_child(title_new_btn)

	title_load_btn = MenuUIKit.NavBlade.new("load", "LOAD EXPEDITION", "", true, false, false)
	title_load_btn.pressed.connect(func():
		SoundFX.play_2d("ui_click", -6.0, 1.08)
		_toggle_title_drawer("load")
	)
	left_nav.add_child(title_load_btn)

	title_settings_btn = MenuUIKit.NavBlade.new("settings", "PC SETTINGS", "", true, false, false)
	title_settings_btn.pressed.connect(func():
		SoundFX.play_2d("ui_click", -6.0, 1.08)
		_close_title_drawers()
		open_settings_modal(true)
	)
	left_nav.add_child(title_settings_btn)

	var quit_sep := ColorRect.new()
	quit_sep.custom_minimum_size = Vector2(0, 1)
	quit_sep.color = Color(0.24, 0.34, 0.36, 0.38)
	left_nav.add_child(quit_sep)

	var exit_blade := MenuUIKit.NavBlade.new("quit", "QUIT TO DESKTOP", "", false, false, true)
	exit_blade.pressed.connect(func():
		get_tree().paused = false
		get_tree().quit()
	)
	left_nav.add_child(exit_blade)

	# 3. Right-Hand Context Drawers (New Expedition Ruleset Selector & Saved Expeditions Archive)
	_build_title_new_expedition_drawer()
	_build_title_load_expedition_drawer()

	# 4. Architectural Bottom Status Footer
	var footer := Control.new()
	footer.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_top = -42
	footer.offset_bottom = 0
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.draw.connect(func():
		footer.draw_line(Vector2(74, 1), Vector2(footer.size.x - 74, 1), Color(0.28, 0.38, 0.40, 0.34), 1.0)
	)
	title_screen_panel.add_child(footer)

	var footer_hb := HBoxContainer.new()
	footer_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	footer_hb.offset_left = 74
	footer_hb.offset_right = -74
	footer_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_child(footer_hb)

	var f_left := Label.new()
	f_left.text = "CHIMERA WILD   •   EARLY ACCESS BUILD 0.9"
	f_left.add_theme_font_size_override("font_size", 11)
	f_left.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	footer_hb.add_child(f_left)

	var f_mid := Label.new()
	f_mid.text = "OVERLOOK: CRYSTAL FALLS & GREAT STONE ARCHWAY"
	f_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f_mid.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	f_mid.add_theme_font_size_override("font_size", 11)
	f_mid.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_DIM)
	footer_hb.add_child(f_mid)

	title_footer_right_lbl.text = "GRAPHICS: BALANCED   •   [LMB] SELECT   •   [ESC] BACK"
	title_footer_right_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title_footer_right_lbl.add_theme_font_size_override("font_size", 11)
	title_footer_right_lbl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	footer_hb.add_child(title_footer_right_lbl)

func _build_title_new_expedition_drawer() -> void:
	title_new_drawer.name = "NewExpeditionDrawer"
	title_new_drawer.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	title_new_drawer.offset_left = 548
	title_new_drawer.offset_right = 1138
	title_new_drawer.offset_top = -225
	title_new_drawer.offset_bottom = 225
	title_new_drawer.add_theme_stylebox_override("panel", MenuUIKit.make_glass_panel_style(
		Color(0.040, 0.062, 0.078, 0.95), MenuUIKit.COL_BORDER_GOLD, 22, 8, true
	))
	title_new_drawer.hide()
	title_screen_panel.add_child(title_new_drawer)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	title_new_drawer.add_child(vb)

	var hdr := HBoxContainer.new()
	var h_vb := VBoxContainer.new()
	h_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_vb.add_theme_constant_override("separation", 2)
	var eye := Label.new()
	eye.text = "NEW EXPEDITION CONFIGURATION"
	eye.add_theme_font_size_override("font_size", 11)
	eye.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	h_vb.add_child(eye)
	var ttl := Label.new()
	ttl.text = "SELECT EXPEDITION RULESET"
	ttl.add_theme_font_size_override("font_size", 19)
	ttl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	h_vb.add_child(ttl)
	hdr.add_child(h_vb)

	var cls_b := Button.new()
	cls_b.text = "Close [Esc]"
	cls_b.custom_minimum_size = Vector2(104, 32)
	cls_b.pressed.connect(_close_title_drawers)
	hdr.add_child(cls_b)
	vb.add_child(hdr)

	var sub := Label.new()
	sub.text = "Choose how death and inventory recovery work. You can switch rulesets anytime in PC Settings."
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	vb.add_child(sub)

	_populate_ruleset_card(
		title_explorer_card, title_explorer_sel_lbl, true, "shield", MenuUIKit.COL_TEXT_JADE,
		"EXPLORER MODE", "RECOMMENDED SOLO",
		"Keep your entire backpack, equipped weapons, tools, and harvested resources upon respawning at Sanctuary or your bound Cabin Bed."
	)
	vb.add_child(title_explorer_card)

	_populate_ruleset_card(
		title_survival_card, title_survival_sel_lbl, false, "beacon", MenuUIKit.COL_TEXT_GOLD,
		"SURVIVAL MODE", "HIGH-STAKES RECOVERY",
		"Drop carried items in a glowing Lost Expedition Pack on death, tracked by a skyward light pillar, Compass marker, and [M] Explorer Map."
	)
	vb.add_child(title_survival_card)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var launch_btn := Button.new()
	launch_btn.text = "LAUNCH NEW EXPEDITION"
	launch_btn.custom_minimum_size = Vector2(0, 48)
	MenuUIKit.style_hero_button(launch_btn, true)
	launch_btn.pressed.connect(func():
		SoundFX.play_2d("ui_click", -4.5, 1.04)
		start_new_expedition_from_menu(_pending_new_keep_inv)
	)
	vb.add_child(launch_btn)

func _populate_ruleset_card(card: PanelContainer, sel_lbl: Label, keep_inv_val: bool, icon_kind: String, icon_col: Color, title_txt: String, tag_txt: String, body_txt: String) -> void:
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(hb)

	var emblem_box := PanelContainer.new()
	emblem_box.custom_minimum_size = Vector2(48, 48)
	emblem_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	emblem_box.add_theme_stylebox_override("panel", make_card_style(Color(0.035, 0.055, 0.070, 0.94), Color(icon_col.r, icon_col.g, icon_col.b, 0.45), 11, 6))
	emblem_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem_box.add_child(MenuUIKit.VectorIcon.new(icon_kind, icon_col, 24.0))
	hb.add_child(emblem_box)

	var text_vb := VBoxContainer.new()
	text_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_vb.add_theme_constant_override("separation", 4)
	text_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(text_vb)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_vb.add_child(top_hb)

	var ttl := Label.new()
	ttl.text = title_txt
	ttl.add_theme_font_size_override("font_size", 15)
	ttl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	top_hb.add_child(ttl)

	var tag := Label.new()
	tag.text = "[ %s ]" % tag_txt
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", icon_col)
	top_hb.add_child(tag)

	var fill_sp := Control.new()
	fill_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fill_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(fill_sp)

	sel_lbl.text = "SELECTED"
	sel_lbl.add_theme_font_size_override("font_size", 11)
	sel_lbl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	top_hb.add_child(sel_lbl)

	var desc := Label.new()
	desc.text = body_txt
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 12)
	desc.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	text_vb.add_child(desc)

	card.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_pending_new_keep_inv = keep_inv_val
			SoundFX.play_2d("ui_click", -5.5, 1.12)
			_refresh_title_screen_buttons()
	)

func _build_title_load_expedition_drawer() -> void:
	title_load_drawer.name = "LoadExpeditionDrawer"
	title_load_drawer.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	title_load_drawer.offset_left = 548
	title_load_drawer.offset_right = 1192
	title_load_drawer.offset_top = -235
	title_load_drawer.offset_bottom = 235
	title_load_drawer.add_theme_stylebox_override("panel", MenuUIKit.make_glass_panel_style(
		Color(0.040, 0.062, 0.078, 0.95), MenuUIKit.COL_BORDER_JADE, 22, 8, true
	))
	title_load_drawer.hide()
	title_screen_panel.add_child(title_load_drawer)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	title_load_drawer.add_child(vb)

	var hdr := HBoxContainer.new()
	var h_vb := VBoxContainer.new()
	h_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_vb.add_theme_constant_override("separation", 2)
	var eye := Label.new()
	eye.text = "EXPEDITION ARCHIVES"
	eye.add_theme_font_size_override("font_size", 11)
	eye.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_JADE)
	h_vb.add_child(eye)
	var ttl := Label.new()
	ttl.text = "LOAD SAVED EXPEDITION"
	ttl.add_theme_font_size_override("font_size", 19)
	ttl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	h_vb.add_child(ttl)
	hdr.add_child(h_vb)

	var cls_b := Button.new()
	cls_b.text = "Close [Esc]"
	cls_b.custom_minimum_size = Vector2(104, 32)
	cls_b.pressed.connect(_close_title_drawers)
	hdr.add_child(cls_b)
	vb.add_child(hdr)

	title_load_slots_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	title_load_slots_box.add_theme_constant_override("separation", 9)
	vb.add_child(title_load_slots_box)

func _toggle_title_drawer(which: String) -> void:
	if which == "new":
		var opening := not title_new_drawer.visible
		title_new_drawer.visible = opening
		title_load_drawer.hide()
	elif which == "load":
		var opening := not title_load_drawer.visible
		title_load_drawer.visible = opening
		title_new_drawer.hide()
		if opening:
			_populate_save_slots_into(title_load_slots_box, false)
	_sync_title_drawer_Visuals()

func _close_title_drawers() -> void:
	title_new_drawer.hide()
	title_load_drawer.hide()
	_sync_title_drawer_Visuals()

func _sync_title_drawer_Visuals() -> void:
	if is_instance_valid(title_new_btn):
		title_new_btn.set_active_drawer(title_new_drawer.visible)
	if is_instance_valid(title_load_btn):
		title_load_btn.set_active_drawer(title_load_drawer.visible)
	var sm := title_scrim_rect.material as ShaderMaterial
	if sm:
		sm.set_shader_parameter("drawer_dim", 1.0 if (title_new_drawer.visible or title_load_drawer.visible) else 0.0)

func _refresh_title_screen_buttons() -> void:
	var saved_cnt := 0
	for s_i in range(0, 4):
		if bool(GameState.get_save_slot_summary(s_i).get("exists", false)):
			saved_cnt += 1

	var recent_slot := GameState.find_most_recent_save_slot()
	if is_instance_valid(title_continue_btn):
		if recent_slot >= 0:
			var sum := GameState.get_save_slot_summary(recent_slot)
			var s_nm := "Autosave" if recent_slot == 0 else "Slot %d" % recent_slot
			title_continue_btn.disabled = false
			title_continue_btn.set_blade_content(
				"CONTINUE EXPEDITION",
				"%s  •  Level %d  •  %s" % [s_nm, int(sum.get("level", 1)), str(sum.get("biome", "Primeval Valley"))]
			)
		else:
			title_continue_btn.disabled = true
			title_continue_btn.set_blade_content("CONTINUE EXPEDITION", "No saved expedition recorded yet")

	if is_instance_valid(title_load_btn):
		title_load_btn.set_blade_content("LOAD EXPEDITION", "", ("%d SAVED" % saved_cnt) if saved_cnt > 0 else "")

	if is_instance_valid(title_new_btn):
		var mode_short := "Explorer Mode (Keep Gear)" if _pending_new_keep_inv else "Survival Mode (Pack Beacon)"
		title_new_btn.set_blade_content("NEW EXPEDITION", "Ruleset: %s" % mode_short)

	# Refresh Ruleset Selection Cards inside New Expedition Drawer
	title_explorer_card.add_theme_stylebox_override("panel", make_card_style(
		Color(0.08, 0.14, 0.14, 0.96) if _pending_new_keep_inv else Color(0.052, 0.075, 0.092, 0.88),
		MenuUIKit.COL_BORDER_GOLD if _pending_new_keep_inv else MenuUIKit.COL_BORDER_SUBTLE, 14, 7
	))
	title_survival_card.add_theme_stylebox_override("panel", make_card_style(
		Color(0.14, 0.12, 0.07, 0.96) if not _pending_new_keep_inv else Color(0.052, 0.075, 0.092, 0.88),
		MenuUIKit.COL_BORDER_GOLD if not _pending_new_keep_inv else MenuUIKit.COL_BORDER_SUBTLE, 14, 7
	))
	title_explorer_sel_lbl.text = "● ACTIVE" if _pending_new_keep_inv else ""
	title_survival_sel_lbl.text = "● ACTIVE" if not _pending_new_keep_inv else ""

	var gfx_txt: String = str(ValleyWorld.GRAPHICS_PRESET_NAMES[world_ref.graphics_preset]).to_upper() if is_instance_valid(world_ref) else "BALANCED"
	var aud_txt := "MUTED" if SoundFX.is_muted else "AUDIO ON"
	title_footer_right_lbl.text = "%s   •   %s   •   [LMB] SELECT   •   [ESC] BACK" % [gfx_txt, aud_txt]

func open_title_screen() -> void:
	get_tree().paused = false
	title_open = true
	_slots_opened_from_title = false
	_settings_opened_from_title = false
	modal_backdrop.hide()
	pause_modal.hide()
	settings_modal.hide()
	crafting_modal.hide()
	crucible_modal.hide()
	chest_modal.hide()
	dino_modal.hide()
	map_modal.hide()
	_close_title_drawers()
	if is_instance_valid(hud_root):
		hud_root.hide()
	if is_instance_valid(world_ref):
		world_ref.set_scenic_camera_active(true)
	if is_instance_valid(survivor_ref):
		survivor_ref.ui_open = true
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh_title_screen_buttons()
	title_screen_panel.show()

func dismiss_title_screen() -> void:
	title_open = false
	_slots_opened_from_title = false
	_settings_opened_from_title = false
	_close_title_drawers()
	title_screen_panel.hide()
	settings_modal.hide()
	pause_modal.hide()
	modal_backdrop.hide()
	if is_instance_valid(world_ref):
		world_ref.set_scenic_camera_active(false)
	if is_instance_valid(hud_root):
		hud_root.show()
	set_ui_open_state(false)
	_autosave_accum = 0.0

func start_new_expedition_from_menu(keep_inv_mode: bool) -> void:
	get_tree().paused = false
	show_loading_screen("PREPARING FRESH PRIMEVAL EXPEDITION...", 65.0)
	GameState.start_fresh_expedition(world_ref, survivor_ref, keep_inv_mode)
	hide_loading_screen()
	dismiss_title_screen()
	var mode_txt := "Explorer Mode (Keep Inventory)" if keep_inv_mode else "Survival Mode (Death-Pack Beacon)"
	push_toast("Started New Expedition — %s!" % mode_txt)

func build_loading_overlay() -> void:
	loading_overlay.name = "LoadingScreenOverlay"
	loading_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	loading_overlay.hide()
	add_child(loading_overlay)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.05, 0.07, 1.0)
	bg.material = MenuUIKit.get_loader_backdrop_material()
	loading_overlay.add_child(bg)

	var center_vb := VBoxContainer.new()
	center_vb.set_anchors_preset(Control.PRESET_CENTER)
	center_vb.offset_left = -320; center_vb.offset_right = 320
	center_vb.offset_top = -125; center_vb.offset_bottom = 65
	center_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	center_vb.add_theme_constant_override("separation", 10)
	loading_overlay.add_child(center_vb)

	var crest_hb := HBoxContainer.new()
	crest_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	crest_hb.add_child(MenuUIKit.ChimeraCrest.new(70.0))
	center_vb.add_child(crest_hb)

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
	loading_overlay.add_child(footer_vb)

	var st_hb := HBoxContainer.new()
	footer_vb.add_child(st_hb)

	loading_stage_lbl.text = "GENERATING PRIMEVAL TOPOGRAPHY..."
	loading_stage_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	loading_stage_lbl.add_theme_font_size_override("font_size", 13)
	loading_stage_lbl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	st_hb.add_child(loading_stage_lbl)

	loading_pct_lbl.text = "25%"
	loading_pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	loading_pct_lbl.add_theme_font_size_override("font_size", 13)
	loading_pct_lbl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	st_hb.add_child(loading_pct_lbl)

	loading_bar.min_value = 0.0
	loading_bar.max_value = 100.0
	loading_bar.value = 25.0
	loading_bar.show_percentage = false
	loading_bar.custom_minimum_size = Vector2(0, 8)
	footer_vb.add_child(loading_bar)

	var tip := Label.new()
	tip.text = "EXPEDITION TIP  •  Build a Homestead Cabin Bed to bind your respawn point and sleep through dangerous nights."
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_font_size_override("font_size", 12)
	tip.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	footer_vb.add_child(tip)

func show_loading_screen(stage_txt: String, progress_pct: float) -> void:
	var clamped := clampf(progress_pct, 0.0, 100.0)
	loading_stage_lbl.text = stage_txt
	loading_bar.value = clamped
	loading_pct_lbl.text = "%d%%" % int(round(clamped))
	loading_overlay.show()

func hide_loading_screen() -> void:
	loading_overlay.hide()

func build_settings_modal() -> void:
	settings_modal.name = "PCSettingsModal"
	settings_modal.set_anchors_preset(Control.PRESET_CENTER)
	settings_modal.offset_left = -435; settings_modal.offset_right = 435
	settings_modal.offset_top = -295; settings_modal.offset_bottom = 295
	settings_modal.add_theme_stylebox_override("panel", MenuUIKit.make_glass_panel_style(
		Color(0.042, 0.064, 0.080, 0.97), MenuUIKit.COL_BORDER_GOLD, 24, 8, true
	))
	settings_modal.hide()
	add_child(settings_modal)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	settings_modal.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	var ic_box := MenuUIKit.VectorIcon.new("settings", MenuUIKit.COL_TEXT_GOLD, 28.0)
	ic_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(ic_box)

	var ttl_vb := VBoxContainer.new()
	ttl_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl_vb.add_theme_constant_override("separation", 1)
	var eye := Label.new()
	eye.text = "SYSTEM CONFIGURATION   •   AUTO-SAVED TO PROFILE"
	eye.add_theme_font_size_override("font_size", 11)
	eye.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	ttl_vb.add_child(eye)
	var title := Label.new()
	title.text = "PC SETTINGS"
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	ttl_vb.add_child(title)
	hdr.add_child(ttl_vb)

	var reset_b := Button.new()
	reset_b.text = "Reset Defaults"
	reset_b.custom_minimum_size = Vector2(130, 36)
	reset_b.pressed.connect(func():
		GameState.user_settings = {
			"mouse_sens": 1.0, "invert_y": false, "base_fov": 75.0, "fullscreen": false,
			"master_vol": 1.0, "sfx_vol": 1.0, "ambience_vol": 1.0, "dev_hotkey_f9": true,
		}
		GameState.save_user_settings()
		SoundFX.play_2d("ui_click", -5.5, 0.96)
		populate_settings_modal()
	)
	hdr.add_child(reset_b)

	var back_b := Button.new()
	back_b.text = "Done [Esc]"
	back_b.custom_minimum_size = Vector2(124, 36)
	MenuUIKit.style_hero_button(back_b, false)
	back_b.pressed.connect(_close_settings_modal)
	hdr.add_child(back_b)
	vb.add_child(hdr)

	# 4-Category Architectural Tab Strip
	var tabs_hb := HBoxContainer.new()
	tabs_hb.add_theme_constant_override("separation", 8)
	settings_tab_btns.clear()
	var tab_titles := ["CONTROLS", "DISPLAY & GRAPHICS", "AUDIO", "GAMEPLAY"]
	for t_i in range(tab_titles.size()):
		var tb := Button.new()
		tb.text = str(tab_titles[t_i])
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 38)
		var captured_tab := t_i
		tb.pressed.connect(func():
			current_settings_tab = captured_tab
			SoundFX.play_2d("ui_click", -6.0, 1.12)
			populate_settings_modal()
		)
		settings_tab_btns.append(tb)
		tabs_hb.add_child(tb)
	vb.add_child(tabs_hb)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_rows_box.add_theme_constant_override("separation", 10)
	scroll.add_child(settings_rows_box)
	vb.add_child(scroll)

func open_settings_modal(from_title := false) -> void:
	_settings_opened_from_title = from_title
	title_screen_panel.hide()
	pause_modal.hide()
	crafting_modal.hide()
	crucible_modal.hide()
	chest_modal.hide()
	dino_modal.hide()
	map_modal.hide()
	modal_backdrop.show()
	settings_modal.show()
	if not from_title:
		get_tree().paused = true
	set_ui_open_state(true)
	populate_settings_modal()

func switch_settings_tab(tab_idx: int) -> void:
	current_settings_tab = clampi(tab_idx, 0, 3)
	populate_settings_modal()

func _close_settings_modal() -> void:
	GameState.save_user_settings()
	settings_modal.hide()
	if _settings_opened_from_title or title_open:
		open_title_screen()
	else:
		open_pause_modal()

func _make_setting_card_shell(title_txt: String, desc_txt: String) -> HBoxContainer:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", make_card_style(Color(0.062, 0.090, 0.110, 0.94), MenuUIKit.COL_BORDER_SUBTLE, 14, 6))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 16)
	row.add_child(hb)

	var lbl_vb := VBoxContainer.new()
	lbl_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	lbl_vb.add_theme_constant_override("separation", 2)

	var ttl := Label.new()
	ttl.text = title_txt
	ttl.add_theme_font_size_override("font_size", 14)
	ttl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_PRIMARY)
	lbl_vb.add_child(ttl)

	var sub := Label.new()
	sub.text = desc_txt
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_MUTED)
	lbl_vb.add_child(sub)

	hb.add_child(lbl_vb)
	settings_rows_box.add_child(row)
	return hb

func _add_setting_slider_row(title_txt: String, desc_txt: String, min_v: float, max_v: float, step_v: float, cur_v: float, fmt_fn: Callable, on_change: Callable) -> void:
	var hb := _make_setting_card_shell(title_txt, desc_txt)

	var ctrl_hb := HBoxContainer.new()
	ctrl_hb.alignment = BoxContainer.ALIGNMENT_END
	ctrl_hb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ctrl_hb.add_theme_constant_override("separation", 12)

	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = cur_v
	slider.custom_minimum_size = Vector2(210, 26)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ctrl_hb.add_child(slider)

	var v_pill := PanelContainer.new()
	v_pill.custom_minimum_size = Vector2(74, 30)
	v_pill.add_theme_stylebox_override("panel", make_card_style(Color(0.04, 0.06, 0.08, 0.95), Color(0.32, 0.46, 0.46, 0.75), 6, 4))
	var v_lbl := Label.new()
	v_lbl.text = str(fmt_fn.call(cur_v))
	v_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	v_lbl.add_theme_font_size_override("font_size", 13)
	v_lbl.add_theme_color_override("font_color", MenuUIKit.COL_TEXT_GOLD)
	v_pill.add_child(v_lbl)
	ctrl_hb.add_child(v_pill)

	# Update live without rebuilding VBoxContainer so mouse dragging stays silky smooth!
	slider.value_changed.connect(func(nv: float):
		v_lbl.text = str(fmt_fn.call(nv))
		on_change.call(nv)
		GameState.save_user_settings()
	)
	hb.add_child(ctrl_hb)

func _add_setting_pills_row(title_txt: String, desc_txt: String, options: Array, active_idx: int, on_pick: Callable, gold_accent := false) -> void:
	var hb := _make_setting_card_shell(title_txt, desc_txt)

	var pills_hb := HBoxContainer.new()
	pills_hb.alignment = BoxContainer.ALIGNMENT_END
	pills_hb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pills_hb.add_theme_constant_override("separation", 6)

	for i in range(options.size()):
		var opt_txt: String = str(options[i])
		var pb := Button.new()
		pb.text = opt_txt
		pb.custom_minimum_size = Vector2(98, 34)
		MenuUIKit.style_pill_option(pb, i == active_idx, gold_accent)
		var captured_idx := i
		pb.pressed.connect(func():
			if captured_idx != active_idx:
				SoundFX.play_2d("ui_click", -5.5, 1.12)
				on_pick.call(captured_idx)
				GameState.save_user_settings()
				populate_settings_modal()
		)
		pills_hb.add_child(pb)
	hb.add_child(pills_hb)

func populate_settings_modal() -> void:
	for t_i in range(settings_tab_btns.size()):
		MenuUIKit.style_pill_option(settings_tab_btns[t_i], t_i == current_settings_tab, true)

	clear_children(settings_rows_box)
	var us := GameState.user_settings

	if current_settings_tab == 0:
		_add_setting_slider_row(
			"Mouse Look Sensitivity",
			"Adjusts horizontal and vertical camera rotation speed",
			0.30, 2.50, 0.05, float(us["mouse_sens"]),
			func(v: float) -> String: return "%d%%" % int(round(v * 100.0)),
			func(v: float): us["mouse_sens"] = v
		)
		_add_setting_pills_row(
			"Invert Camera Y-Axis",
			"Flips vertical mouse look pitch while on foot, aiming, or mounted",
			["Standard", "Inverted"], 1 if bool(us["invert_y"]) else 0,
			func(idx: int): us["invert_y"] = (idx == 1)
		)
		# Keybind Quick-Reference Card
		var ref_card := PanelContainer.new()
		ref_card.add_theme_stylebox_override("panel", make_card_style(Color(0.048, 0.070, 0.086, 0.92), Color(0.22, 0.34, 0.36, 0.65), 14, 6))
		var ref_rt := RichTextLabel.new()
		ref_rt.bbcode_enabled = true
		ref_rt.fit_content = true
		ref_rt.scroll_active = false
		ref_rt.text = "[b][color=#ecc26c]CORE EXPEDITION CONTROLS REFERENCE[/color][/b]\n" + \
			"[color=#e6f0ec][b]WASD / Space / Shift / Ctrl[/b][/color]  [color=#93aba4]Move, Jump / Swim Up / Fly Up, Sprint, Crouch / Descend[/color]\n" + \
			"[color=#e6f0ec][b]LMB / RMB[/b][/color]  [color=#93aba4]Attack or Harvest / Aim Bow & Rifle, Scope DNA Monocular, or Demolish Structure[/color]\n" + \
			"[color=#e6f0ec][b]Mouse Wheel[/b][/color]  [color=#93aba4]Cycle Hotbar [1–8], or Rotate Held Homestead Structure (90° Grid / 15° Free)[/color]\n" + \
			"[color=#e6f0ec][b][E] Interact / Mount   •   [F] Companion Sheet   •   [V] 1st/3rd-Person Mount   •   [Tab] Terminal   •   [M] World Map[/b][/color]"
		ref_card.add_child(ref_rt)
		settings_rows_box.add_child(ref_card)

	elif current_settings_tab == 1:
		_add_setting_pills_row(
			"Display Window Mode",
			"Switch between desktop window and borderless fullscreen display",
			["Windowed", "Fullscreen"], 1 if bool(us["fullscreen"]) else 0,
			func(idx: int): us["fullscreen"] = (idx == 1)
		)
		var cur_gfx := world_ref.graphics_preset if is_instance_valid(world_ref) else 1
		_add_setting_pills_row(
			"Graphics Quality Preset [F10]",
			"Balances real-time shadow distance, botanical density, and lighting",
			["Laptop Max FPS", "Balanced", "Desktop Ultra"], cur_gfx,
			func(idx: int):
				if is_instance_valid(world_ref):
					world_ref.apply_graphics_preset(idx, false)
		)
		_add_setting_slider_row(
			"Camera Field of View (FOV)",
			"Horizontal camera perspective angle in degrees",
			65.0, 100.0, 1.0, float(us["base_fov"]),
			func(v: float) -> String: return "%d°" % int(round(v)),
			func(v: float): us["base_fov"] = v
		)
		_add_setting_pills_row(
			"Interface HUD Scale",
			"Scales hotbar, vitals, and modal typography for comfortable reading",
			UI_SCALE_LABELS, ui_scale_idx,
			func(idx: int): set_hud_scale_index(idx)
		)

	elif current_settings_tab == 2:
		_add_setting_pills_row(
			"Audio Output State",
			"Master mute switch for all synthesized SFX and spatial ambience",
			["Audio Active", "Muted"], 1 if SoundFX.is_muted else 0,
			func(idx: int):
				if (idx == 1) != SoundFX.is_muted:
					SoundFX.toggle_mute()
		)
		_add_setting_slider_row(
			"Master Audio Volume",
			"Overall audio bus output gain",
			0.0, 1.20, 0.05, float(us["master_vol"]),
			func(v: float) -> String: return "%d%%" % int(round(v * 100.0)),
			func(v: float): us["master_vol"] = v
		)
		_add_setting_slider_row(
			"Sound Effects (SFX) Volume",
			"Weapons, harvesting impacts, dinosaur vocals, footsteps, and UI",
			0.0, 1.20, 0.05, float(us["sfx_vol"]),
			func(v: float) -> String: return "%d%%" % int(round(v * 100.0)),
			func(v: float): us["sfx_vol"] = v
		)
		_add_setting_slider_row(
			"World Ambience Volume",
			"3D spatial Crystal Falls cascade and Mount Ignis caldera audio",
			0.0, 1.20, 0.05, float(us["ambience_vol"]),
			func(v: float) -> String: return "%d%%" % int(round(v * 100.0)),
			func(v: float): us["ambience_vol"] = v
		)

	else:
		_add_setting_pills_row(
			"Active Expedition Death Ruleset",
			"Explorer keeps inventory on respawn; Survival drops a tracked Lost Pack Beacon",
			["Explorer (Keep Gear)", "Survival (Pack Beacon)"], 0 if GameState.death_keep_inventory else 1,
			func(idx: int): GameState.death_keep_inventory = (idx == 0),
			true
		)
		_add_setting_pills_row(
			"Developer Sandbox Hotkey [F9]",
			"Permits granting instant test gear, levels, and mutagens via [F9]",
			["Disabled (Release)", "Enabled (Sandbox)"], 1 if bool(us["dev_hotkey_f9"]) else 0,
			func(idx: int): us["dev_hotkey_f9"] = (idx == 1)
		)

# ==============================================================================
# INPUT ROUTING & MODAL CONTROLLERS
# ==============================================================================
func _unhandled_input(event: InputEvent) -> void:
	if loading_overlay.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		var typing_text := (get_viewport().gui_get_focus_owner() is LineEdit)
		if typing_text and ke.keycode != KEY_ESCAPE:
			return
		if settings_modal.visible:
			if ke.keycode == KEY_ESCAPE:
				_close_settings_modal()
				get_viewport().set_input_as_handled()
			return
		if title_open:
			if ke.keycode == KEY_ESCAPE:
				if pause_modal.visible:
					open_title_screen()
					get_viewport().set_input_as_handled()
				elif title_new_drawer.visible or title_load_drawer.visible:
					_close_title_drawers()
					get_viewport().set_input_as_handled()
			return
		if ke.keycode == KEY_F and dino_modal.visible:
			close_all_modals()
			get_viewport().set_input_as_handled()
			return
		if ke.keycode in [KEY_TAB, KEY_I]:
			if chest_modal.visible:
				close_all_modals()
			elif crafting_modal.visible and current_terminal_tab == 0:
				close_all_modals()
			else:
				open_survivor_terminal(0)
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_E and crafting_modal.visible and current_terminal_tab == 0:
			_craft_selected_via_hotkey()
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_E and chest_modal.visible:
			close_all_modals()
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_M:
			if map_modal.visible:
				close_all_modals()
			else:
				open_map_modal()
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_K:
			if crafting_modal.visible and current_terminal_tab == 1:
				close_all_modals()
			else:
				open_survivor_terminal(1)
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_ESCAPE:
			if pause_modal.visible:
				close_all_modals()
			elif crafting_modal.visible or crucible_modal.visible or chest_modal.visible or map_modal.visible or dino_modal.visible:
				close_all_modals()
			else:
				open_pause_modal()
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_F5:
			GameState.save_game_to_slot(1, world_ref, survivor_ref)
			if pause_modal.visible: populate_pause_slots()
		elif ke.keycode == KEY_F8:
			if GameState.load_game_from_slot(1, world_ref, survivor_ref):
				close_all_modals()
		elif ke.keycode == KEY_F10:
			if is_instance_valid(world_ref):
				world_ref.cycle_graphics_preset()
				if pause_modal.visible:
					populate_pause_slots()
				if settings_modal.visible:
					populate_settings_modal()
				if title_open:
					_refresh_title_screen_buttons()
		elif ke.keycode == KEY_F9:
			if bool(GameState.user_settings.get("dev_hotkey_f9", true)):
				grant_researcher_sandbox_kit()

func grant_researcher_sandbox_kit() -> void:
	GameState.grant_xp(950.0)
	GameState.unlock_all_available_engrams()
	var bonus := {
		"wood": 50, "stone": 50, "thatch": 40, "fiber": 50, "flint": 25, "hide": 50, "keratin": 20,
		"metal_ingot": 30, "crystal": 20, "raw_meat": 12, "prime_meat": 8, "sweet_berries": 12,
		"metal_pick": 1, "metal_hatchet": 1, "metal_spear": 1, "scale_armor": 1,
		"bola": 6, "crossbow": 1, "tranq_arrow": 30, "longneck_rifle": 1, "tranq_dart": 20, "spyglass": 1,
		"raptor_saddle": 2, "ceratops_saddle": 2, "rex_saddle": 2, "brachio_saddle": 2, "gene_crucible": 1,
		"standing_torch": 6, "doorway": 2, "door": 2, "window_wall": 4, "ramp": 4,
		"dino_gateframe": 1, "dino_gate": 1, "cabin_bed": 1, "feeding_trough": 1, "storage_box": 2,
		"sulfur": 5, "amber_resin": 5, "biolume_spore": 5, "venom_gland": 5, "apex_marrow": 5,
	}
	for k: String in bonus.keys():
		GameState.add_item(k, int(bonus[k]), true)
	push_toast("[F9 Researcher Kit] Lv 6+, All Engrams Unlocked, Metal Tools, Longneck, Saddles, Gene Crucible & Mutagens added!")

func open_survivor_terminal(tab_idx := 0) -> void:
	get_tree().paused = false
	pause_modal.hide()
	crucible_modal.hide()
	chest_modal.hide()
	dino_modal.hide()
	map_modal.hide()
	modal_backdrop.show()
	crafting_modal.show()
	set_ui_open_state(true)
	switch_terminal_tab(tab_idx)

func switch_terminal_tab(tab_idx: int) -> void:
	current_terminal_tab = clampi(tab_idx, 0, 1)
	page_inv_craft.visible = (current_terminal_tab == 0)
	page_engrams.visible = (current_terminal_tab == 1)

	tab_inv_btn.modulate = Color("#a8ffd2") if current_terminal_tab == 0 else Color("#8fa69e")
	tab_engram_btn.modulate = Color("#ffe57f") if current_terminal_tab == 1 else Color("#8fa69e")
	tab_engram_btn.text = "⚡  ENGRAM UNLOCKS (%d EP)  [K]" % GameState.engram_points
	refresh_terminal_header()
	if current_terminal_tab == 0:
		populate_inventory_and_crafting()
	else:
		populate_engrams_page()

func open_pause_modal() -> void:
	_slots_opened_from_title = false
	settings_modal.hide()
	crafting_modal.hide()
	crucible_modal.hide()
	chest_modal.hide()
	dino_modal.hide()
	map_modal.hide()
	modal_backdrop.show()
	pause_modal.show()
	get_tree().paused = true
	set_ui_open_state(true)
	populate_pause_slots()

func open_gene_crucible(crucible_node: Node3D) -> void:
	get_tree().paused = false
	active_crucible_node = crucible_node
	pause_modal.hide()
	crafting_modal.hide()
	chest_modal.hide()
	dino_modal.hide()
	map_modal.hide()
	modal_backdrop.show()
	crucible_modal.show()
	set_ui_open_state(true)
	populate_crucible_modal()

func open_storage_chest(chest_node: Node3D) -> void:
	if not is_instance_valid(chest_node):
		return
	get_tree().paused = false
	active_chest_node = chest_node
	if not active_chest_node.has_meta("chest_inv"):
		active_chest_node.set_meta("chest_inv", {})
	pause_modal.hide()
	crafting_modal.hide()
	crucible_modal.hide()
	dino_modal.hide()
	map_modal.hide()
	modal_backdrop.show()
	chest_modal.show()
	set_ui_open_state(true)
	populate_chest_modal()

func open_dino_inspect_modal(dino: CreatureActor) -> void:
	if not is_instance_valid(dino) or not dino.is_tamed or dino.is_dead:
		return
	get_tree().paused = false
	active_inspect_dino = dino
	pause_modal.hide()
	crafting_modal.hide()
	crucible_modal.hide()
	chest_modal.hide()
	map_modal.hide()
	modal_backdrop.show()
	dino_modal.show()
	set_ui_open_state(true)
	SoundFX.play_2d("ui_click", -6.0, 1.08)
	dino_name_edit.text = str(dino.dna.get("nickname", "Dino"))
	populate_dino_inspect_modal()

func open_map_modal() -> void:
	get_tree().paused = false
	pause_modal.hide()
	crafting_modal.hide()
	crucible_modal.hide()
	chest_modal.hide()
	dino_modal.hide()
	modal_backdrop.show()
	map_modal.show()
	set_ui_open_state(true)
	SoundFX.play_2d("ui_click", -7.0, 1.05)
	_refresh_map_fog_texture()
	populate_map_sidebar()
	map_canvas.queue_redraw()

func close_all_modals() -> void:
	get_tree().paused = false
	_slots_opened_from_title = false
	modal_backdrop.hide()
	pause_modal.hide()
	settings_modal.hide()
	crafting_modal.hide()
	crucible_modal.hide()
	chest_modal.hide()
	dino_modal.hide()
	map_modal.hide()
	set_ui_open_state(false)

func set_hud_scale_index(idx: int) -> String:
	ui_scale_idx = clampi(idx, 0, UI_SCALE_STEPS.size() - 1)
	var sc_f: float = UI_SCALE_STEPS[ui_scale_idx]
	if is_inside_tree() and get_tree().root:
		get_tree().root.content_scale_factor = sc_f
	return str(UI_SCALE_LABELS[ui_scale_idx])

func cycle_hud_scale() -> String:
	var next_idx := (ui_scale_idx + 1) % UI_SCALE_STEPS.size()
	var res := set_hud_scale_index(next_idx)
	SoundFX.play_2d("ui_click", -6.0, 1.1)
	return res

func set_ui_open_state(opened: bool) -> void:
	if is_instance_valid(survivor_ref):
		survivor_ref.ui_open = opened
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if opened else Input.MOUSE_MODE_CAPTURED

func _refresh_open_menus() -> void:
	if crafting_modal.visible:
		tab_engram_btn.text = "⚡  ENGRAM UNLOCKS (%d EP)  [K]" % GameState.engram_points
		refresh_terminal_header()
		if current_terminal_tab == 0:
			populate_inventory_and_crafting()
		else:
			populate_engrams_page()
	if crucible_modal.visible:
		populate_crucible_modal()
	if chest_modal.visible:
		populate_chest_modal()
	if dino_modal.visible:
		populate_dino_inspect_modal()
	if pause_modal.visible:
		populate_pause_slots()

func refresh_terminal_header() -> void:
	var armor_txt := "None (0%)"
	if GameState.count_item("scale_armor") > 0: armor_txt = "Scale (-60%)"
	elif GameState.count_item("hide_armor") > 0: armor_txt = "Hide (-35%)"
	var cur_w := GameState.get_current_carry_weight()
	var max_w := GameState.get_player_max_weight()
	var w_col := "#ff6b5e" if cur_w > max_w + 0.01 else ("#ffd56b" if cur_w > max_w * 0.85 else "#a8e6cf")
	terminal_header_stats.text = "[right][b][color=#9ef5c6]Lv %d[/color][/b]  [color=#9ec4b8](XP %.0f/%.0f)[/color]   •   [color=%s]⚖ %.1f/%.0f kg[/color]   •   [color=#d8adff]Armor: %s[/color]   •   [b][color=#ffe070]⚡ %d EP[/color][/b][/right]" % [
		GameState.player_level, GameState.player_xp, GameState.xp_for_next_level(), w_col, cur_w, max_w, armor_txt, GameState.engram_points
	]
	refresh_survivor_stats_bar()

func refresh_survivor_stats_bar() -> void:
	var unspent := GameState.player_stat_points
	if unspent > 0:
		player_stat_pts_lbl.text = "[b][color=#ffe469]★ SURVIVOR STATS[/color][/b]\n[b][color=#8affb5]+%d STAT POINT(S)![/color][/b]" % unspent
	else:
		player_stat_pts_lbl.text = "[b][color=#9ef5c8]SURVIVOR STATS[/color][/b]\n[color=#8eb0a6]+1 Stat Pt / Level Up[/color]"

	clear_children(survivor_stats_row)
	var cur_w := GameState.get_current_carry_weight()
	var max_w := GameState.get_player_max_weight()
	var defs := [
		{"key": "health", "title": "❤️ Health", "val": "%.0f Max (+20)" % GameState.get_player_max_health(), "pts": int(GameState.player_stats.get("health", 0)), "col": "#ff8f7d"},
		{"key": "stamina", "title": "⚡ Stamina", "val": "%.0f Max (+20)" % GameState.get_player_max_stamina(), "pts": int(GameState.player_stats.get("stamina", 0)), "col": "#7de8ff"},
		{"key": "weight", "title": "⚖ Weight", "val": "%.0f/%.0f kg (+55)" % [cur_w, max_w], "pts": int(GameState.player_stats.get("weight", 0)), "col": ("#ff6e5e" if cur_w > max_w else "#ffd980")},
		{"key": "speed", "title": "🏃 Move Speed", "val": "%.0f%% (+6%%)" % (GameState.get_player_speed_multiplier() * 100.0), "pts": int(GameState.player_stats.get("speed", 0)), "col": "#9ef5a2"},
	]
	for sd: Dictionary in defs:
		var sk := str(sd["key"])
		var pill := PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var b_col := Color(0.95, 0.80, 0.32, 0.90) if unspent > 0 else Color(0.24, 0.38, 0.36, 0.80)
		pill.add_theme_stylebox_override("panel", make_card_style(Color(0.08, 0.12, 0.14, 0.94), b_col, 6, 6))
		var phb := HBoxContainer.new()
		phb.add_theme_constant_override("separation", 6)
		pill.add_child(phb)

		var plbl := RichTextLabel.new()
		plbl.bbcode_enabled = true
		plbl.fit_content = true
		plbl.scroll_active = false
		plbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plbl.text = "[b][color=%s]%s[/color][/b] [color=#8eb0a6](+%d)[/color]\n[color=#e8f7f0]%s[/color]" % [
			str(sd["col"]), str(sd["title"]), int(sd["pts"]), str(sd["val"])
		]
		phb.add_child(plbl)

		var pbtn := Button.new()
		pbtn.text = "+"
		pbtn.tooltip_text = "Spend 1 Survivor Stat Point to upgrade %s" % str(sd["title"])
		pbtn.disabled = (unspent <= 0)
		pbtn.custom_minimum_size = Vector2(36, 36)
		if unspent > 0:
			pbtn.modulate = Color("#ffe982")
		pbtn.pressed.connect(func():
			if GameState.spend_player_stat_point(sk):
				refresh_terminal_header()
		)
		phb.add_child(pbtn)
		survivor_stats_row.add_child(pill)

# ==============================================================================
# POPULATE PAGE 1: VISUAL BACKPACK GRID & CRAFTING WORKBENCH
# ==============================================================================
func clear_children(container: Node) -> void:
	for ch in container.get_children():
		container.remove_child(ch)
		ch.queue_free()

func populate_inventory_and_crafting() -> void:
	clear_children(inv_grid)
	clear_children(modal_hotbar_row)
	clear_children(recipe_grid)

	var unlock_more := page_inv_craft.find_child("UnlockMoreBtn", true, false) as Button
	if unlock_more:
		unlock_more.text = "⚡ Learn Recipes (%d EP)" % GameState.engram_points

	for ch in filter_row.get_children():
		if ch is Button:
			(ch as Button).button_pressed = ((ch as Button).text == active_craft_filter)

	# 1. Build 30-Slot Visual Backpack Grid
	var carried_ids: Array[String] = []
	var raw_keys := GameState.inventory.keys()
	raw_keys.sort()
	for k in raw_keys:
		var sid := str(k)
		if GameState.count_item(sid) > 0:
			carried_ids.append(sid)

	if selected_inv_item.is_empty() or GameState.count_item(selected_inv_item) <= 0:
		selected_inv_item = carried_ids[0] if not carried_ids.is_empty() else ""

	var total_cells := maxi(INV_GRID_SLOTS, int(ceil(float(carried_ids.size()) / 6.0)) * 6)
	for slot_i in range(total_cells):
		var has_item := slot_i < carried_ids.size()
		var item_id := carried_ids[slot_i] if has_item else ""
		inv_grid.add_child(_build_inventory_tile(item_id))

	_refresh_selected_item_inspector()

	# 2. Build Interactive 8-Slot Modal Hotbar Strip
	if is_instance_valid(survivor_ref):
		for h_i in range(8):
			modal_hotbar_row.add_child(_build_modal_hotbar_tile(h_i))

	# 3. Build Visual Unlocked Recipe Grid
	var unlocked_recipes: Array[Dictionary] = []
	for rec: Dictionary in GameState.RECIPES:
		var rid := str(rec["id"])
		if not GameState.is_engram_unlocked(rid):
			continue
		if active_craft_filter != "All" and str(rec.get("group", "")) != active_craft_filter:
			continue
		unlocked_recipes.append(rec)

	if unlocked_recipes.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "No unlocked recipes in '%s'.\nClick [⚡ ENGRAM UNLOCKS] above to spend your Engram Points!" % active_craft_filter
		empty_lbl.add_theme_color_override("font_color", Color("#ffd88a"))
		recipe_grid.add_child(empty_lbl)
	else:
		var found_sel := false
		for r: Dictionary in unlocked_recipes:
			if str(r["id"]) == selected_recipe_id:
				found_sel = true
		if not found_sel:
			selected_recipe_id = str(unlocked_recipes[0]["id"])

		for rec: Dictionary in unlocked_recipes:
			recipe_grid.add_child(_build_recipe_tile(rec))

	_refresh_selected_recipe_workbench()

func _build_inventory_tile(item_id: String) -> Control:
	var cell := PanelContainer.new()
	cell.custom_minimum_size = Vector2(84, 84)
	if item_id.is_empty():
		cell.add_theme_stylebox_override("panel", make_card_style(Color(0.06, 0.08, 0.09, 0.72), Color(0.16, 0.21, 0.23, 0.65), 3, 5))
		return cell

	var info: Dictionary = GameState.ITEM_INFO.get(item_id, {"name": item_id, "short": item_id, "cat": "Resource"})
	var cat := str(info.get("cat", "Resource"))
	var accent := ItemIcons.category_color(cat)
	var is_sel := (item_id == selected_inv_item)
	cell.add_theme_stylebox_override("panel", make_card_style(
		Color(0.13, 0.20, 0.19, 0.96) if is_sel else Color(0.08, 0.11, 0.13, 0.92),
		Color("#ffe26a") if is_sel else accent.darkened(0.18), 4, 6
	))
	cell.tooltip_text = "%s\n%s" % [str(info["name"]), str(info.get("desc", ""))]

	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	cell.add_child(box)

	var icon := TextureRect.new()
	icon.texture = ItemIcons.get_icon(item_id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(16, 4)
	icon.size = Vector2(44, 44)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon)

	var cnt_lbl := Label.new()
	var cnt := GameState.count_item(item_id)
	cnt_lbl.text = "×%d" % cnt
	cnt_lbl.position = Vector2(28, 0)
	cnt_lbl.size = Vector2(46, 16)
	cnt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cnt_lbl.add_theme_font_size_override("font_size", 11)
	cnt_lbl.add_theme_color_override("font_color", Color("#fff0a6"))
	box.add_child(cnt_lbl)

	var nm_lbl := Label.new()
	nm_lbl.text = str(info.get("short", info["name"]))
	nm_lbl.position = Vector2(0, 54)
	nm_lbl.size = Vector2(76, 18)
	nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm_lbl.clip_text = true
	nm_lbl.add_theme_font_size_override("font_size", 10)
	nm_lbl.add_theme_color_override("font_color", Color("#e5f2ec"))
	box.add_child(nm_lbl)

	cell.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			var mb := ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				selected_inv_item = item_id
				if mb.double_click:
					_quick_act_on_item(item_id)
				populate_inventory_and_crafting()
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				selected_inv_item = item_id
				_quick_act_on_item(item_id)
				populate_inventory_and_crafting()
	)
	return cell

func _quick_act_on_item(item_id: String) -> void:
	if not is_instance_valid(survivor_ref) or item_id.is_empty():
		return
	var cat := str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
	if cat == "Food":
		survivor_ref.consume_food_item(item_id)
	elif cat in ["Tool", "Structure"] or item_id == "bola":
		survivor_ref.assign_item_to_hotbar(item_id)

func _build_modal_hotbar_tile(slot_idx: int) -> Control:
	var id := survivor_ref.hotbar[slot_idx]
	if not id.is_empty() and GameState.count_item(id) <= 0:
		id = ""
	var cell := PanelContainer.new()
	cell.custom_minimum_size = Vector2(63, 62)
	var is_act := (survivor_ref.active_slot == slot_idx)
	cell.add_theme_stylebox_override("panel", make_card_style(
		Color(0.13, 0.19, 0.17, 0.94) if is_act else Color(0.07, 0.09, 0.11, 0.88),
		Color("#ffd95e") if is_act else Color(0.28, 0.38, 0.36, 0.8), 3, 5
	))

	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	cell.add_child(box)

	if not id.is_empty():
		var ic := TextureRect.new()
		ic.texture = ItemIcons.get_icon(id)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.position = Vector2(11, 6)
		ic.size = Vector2(36, 36)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(ic)

		var sl := Label.new()
		sl.text = str(GameState.ITEM_INFO[id].get("short", id))
		sl.position = Vector2(0, 41)
		sl.size = Vector2(57, 14)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.clip_text = true
		sl.add_theme_font_size_override("font_size", 9)
		box.add_child(sl)

	var kl := Label.new()
	kl.text = str(slot_idx + 1)
	kl.position = Vector2(2, 0)
	kl.add_theme_font_size_override("font_size", 10)
	kl.add_theme_color_override("font_color", Color("#ffe58f"))
	box.add_child(kl)

	cell.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			var mb := ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if not selected_inv_item.is_empty() and GameState.count_item(selected_inv_item) > 0:
					survivor_ref.assign_item_to_hotbar(selected_inv_item, slot_idx)
				else:
					survivor_ref.select_hotbar_slot(slot_idx)
				populate_inventory_and_crafting()
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				survivor_ref.hotbar[slot_idx] = ""
				survivor_ref.refresh_held_tool_visual()
				populate_inventory_and_crafting()
	)
	return cell

func _refresh_selected_item_inspector() -> void:
	if selected_inv_item.is_empty() or GameState.count_item(selected_inv_item) <= 0:
		item_inspector_icon.texture = null
		item_inspector_text.text = "[color=#8ea39c]Select any item slot in your backpack above to inspect, equip to hotbar, or consume.[/color]"
		item_equip_btn.disabled = true
		item_use_btn.disabled = true
		item_drop_btn.disabled = true
		return

	var info: Dictionary = GameState.ITEM_INFO.get(selected_inv_item, {"name": selected_inv_item, "cat": "Resource", "desc": ""})
	var cat := str(info.get("cat", "Resource"))
	var cnt := GameState.count_item(selected_inv_item)
	var stack_w := float(cnt) * GameState.get_item_weight(selected_inv_item)
	item_inspector_icon.texture = ItemIcons.get_icon(selected_inv_item)
	item_inspector_text.text = "[b][color=#eefaf3]%s[/color][/b]  [color=#ffe388](×%d)[/color]   [color=#8ec7d8][%s][/color]   [color=#b8dcd0]⚖ %.1f kg[/color]\n[color=#b8ccc4]%s[/color]" % [
		str(info["name"]), cnt, cat, stack_w, str(info.get("desc", ""))
	]
	item_equip_btn.disabled = not (cat in ["Tool", "Structure", "Food"] or selected_inv_item == "bola")
	item_use_btn.disabled = (cat != "Food")
	item_drop_btn.disabled = false

func _on_equip_selected_item() -> void:
	if is_instance_valid(survivor_ref) and not selected_inv_item.is_empty():
		survivor_ref.assign_item_to_hotbar(selected_inv_item)
		populate_inventory_and_crafting()

func _on_use_selected_item() -> void:
	if is_instance_valid(survivor_ref) and not selected_inv_item.is_empty():
		survivor_ref.consume_food_item(selected_inv_item)
		populate_inventory_and_crafting()

func _on_drop_selected_item() -> void:
	if not selected_inv_item.is_empty():
		var cnt := GameState.count_item(selected_inv_item)
		if cnt > 0:
			GameState.remove_item(selected_inv_item, cnt)
			populate_inventory_and_crafting()

func _build_recipe_tile(rec: Dictionary) -> Control:
	var rid := str(rec["id"])
	var info: Dictionary = GameState.ITEM_INFO[rid]
	var max_b := GameState.max_craftable_batches(rec)
	var is_sel := (rid == selected_recipe_id)

	var border_c := Color(0.24, 0.30, 0.32, 0.78)
	var bg_c := Color(0.07, 0.09, 0.11, 0.85)
	if max_b > 0:
		border_c = Color("#46e87c")
		bg_c = Color(0.08, 0.16, 0.12, 0.94)
	if is_sel:
		border_c = Color("#ffe266")

	var cell := PanelContainer.new()
	cell.custom_minimum_size = Vector2(88, 88)
	cell.add_theme_stylebox_override("panel", make_card_style(bg_c, border_c, 4, 6))

	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	cell.add_child(box)

	var ic := TextureRect.new()
	ic.texture = ItemIcons.get_icon(rid)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.position = Vector2(18, 5)
	ic.size = Vector2(44, 44)
	ic.modulate = Color.WHITE if max_b > 0 else Color(0.62, 0.66, 0.68, 0.85)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(ic)

	if max_b > 0:
		var badge := Label.new()
		badge.text = "+%d" % (max_b * int(rec["yield"]))
		badge.position = Vector2(36, 0)
		badge.size = Vector2(42, 16)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		badge.add_theme_font_size_override("font_size", 11)
		badge.add_theme_color_override("font_color", Color("#7dff9d"))
		box.add_child(badge)

	var nm := Label.new()
	nm.text = str(info.get("short", info["name"]))
	nm.position = Vector2(0, 56)
	nm.size = Vector2(80, 18)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.clip_text = true
	nm.add_theme_font_size_override("font_size", 10)
	nm.add_theme_color_override("font_color", Color("#eaf7f0") if max_b > 0 else Color("#95a6a0"))
	box.add_child(nm)

	cell.tooltip_text = "%s\nClick to select • Press [E] to craft" % str(info["name"])
	cell.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			var mb := ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				selected_recipe_id = rid
				SoundFX.play_2d("ui_click", -14.0, 1.15)
				populate_inventory_and_crafting()
			elif mb.button_index == MOUSE_BUTTON_RIGHT and max_b > 0:
				selected_recipe_id = rid
				_craft_selected_batches(1)
	)
	return cell

func _refresh_selected_recipe_workbench() -> void:
	clear_children(craft_ingredients_row)
	var rec := GameState.get_recipe(selected_recipe_id)
	if rec.is_empty():
		craft_inspector_icon.texture = null
		craft_inspector_title.text = "Select an unlocked recipe tile above, then press [E] to craft."
		craft_prompt_lbl.text = "Click any unlocked recipe tile above to select it."
		craft_prompt_lbl.add_theme_color_override("font_color", Color("#9ab5ad"))
		craft_one_btn.disabled = true
		return

	var rid := str(rec["id"])
	var info: Dictionary = GameState.ITEM_INFO[rid]
	var yld := int(rec["yield"])
	craft_inspector_icon.texture = ItemIcons.get_icon(rid)
	craft_inspector_title.text = "[b][color=#9ef5c8]%s[/color][/b]%s   [color=#8ec7d8][Tier %d • Lv %d][/color]\n[color=#c6d9d1]%s[/color]" % [
		str(info["name"]), ("  [color=#ffe388](Crafts ×%d)[/color]" % yld if yld > 1 else ""),
		int(rec["tier"]), int(rec["level"]), str(rec["desc"])
	]

	var cost: Dictionary = rec["cost"]
	for req_id: String in cost.keys():
		var need := int(cost[req_id])
		var have := GameState.count_item(req_id)
		var ok := have >= need

		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", make_card_style(
			Color(0.08, 0.16, 0.12, 0.92) if ok else Color(0.16, 0.08, 0.08, 0.92),
			Color(0.35, 0.80, 0.50, 0.85) if ok else Color(0.85, 0.36, 0.34, 0.85), 5, 5
		))
		var ch_hb := HBoxContainer.new()
		ch_hb.add_theme_constant_override("separation", 6)
		var cic := TextureRect.new()
		cic.texture = ItemIcons.get_icon(req_id)
		cic.custom_minimum_size = Vector2(26, 26)
		cic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ch_hb.add_child(cic)

		var clbl := Label.new()
		clbl.text = "%s %d/%d" % [str(GameState.ITEM_INFO[req_id].get("short", req_id)), have, need]
		clbl.add_theme_font_size_override("font_size", 12)
		clbl.add_theme_color_override("font_color", Color("#9ef7ad") if ok else Color("#ff9c91"))
		ch_hb.add_child(clbl)
		chip.add_child(ch_hb)
		craft_ingredients_row.add_child(chip)

	var max_b := GameState.max_craftable_batches(rec)
	craft_one_btn.disabled = (max_b < 1)
	var yld_txt := (" (×%d)" % yld) if yld > 1 else ""
	craft_one_btn.text = "🔨 Craft%s  [E]" % yld_txt
	if max_b >= 1:
		craft_prompt_lbl.text = "Press [E] to craft 1%s  •  %d craftable" % [yld_txt, max_b]
		craft_prompt_lbl.add_theme_color_override("font_color", Color("#9ef7ad"))
	else:
		craft_prompt_lbl.text = "Gather missing ingredients shown above to craft."
		craft_prompt_lbl.add_theme_color_override("font_color", Color("#e29b92"))

func _craft_selected_via_hotkey() -> void:
	if selected_recipe_id.is_empty():
		return
	var rec := GameState.get_recipe(selected_recipe_id)
	if rec.is_empty():
		return
	if not _craft_selected_batches(1):
		var nm := str(GameState.ITEM_INFO.get(selected_recipe_id, {}).get("name", selected_recipe_id))
		GameState.toast_requested.emit("Missing ingredients to craft %s!" % nm)

func _craft_selected_batches(batches: int) -> bool:
	if GameState.craft_recipe(selected_recipe_id, batches):
		SoundFX.play_2d("pickup", -10.5, 1.06)
		populate_inventory_and_crafting()
		return true
	return false

# ==============================================================================
# POPULATE PAGE 2: ENGRAM UNLOCKS MATRIX (LEVEL-UP POINTS!)
# ==============================================================================
func populate_engrams_page() -> void:
	clear_children(engram_tiers_box)
	engram_points_banner.text = "[b][color=#ffe26e]⚡ AVAILABLE ENGRAM POINTS: %d EP[/color][/b]   [color=#b8d1c8](Survivor Level %d — Earn +%d EP every Level Up! Click any gold tile below to learn how to craft it.)[/color]" % [
		GameState.engram_points, GameState.player_level, GameState.EP_PER_LEVEL
	]

	var tier_names := {
		1: "TIER 1 — PRIMITIVE SURVIVAL, WEAPONS, TAMING & CABIN BUILDING (Levels 1–3)",
		2: "TIER 2 — REFINING FORGE, FORGED METAL TOOLS/PIKE, ARMOR & SADDLES (Levels 4–5)",
		3: "TIER 3 — BIO-TECH GENE CRUCIBLE & PRECISION LONGNECK TRANQ GEAR (Level 6+)",
	}

	for tier_num: int in [1, 2, 3]:
		var th := Label.new()
		th.text = str(tier_names[tier_num])
		th.add_theme_font_size_override("font_size", 14)
		th.add_theme_color_override("font_color", Color("#87ecff") if tier_num == 3 else Color("#ffd984"))
		engram_tiers_box.add_child(th)

		var grid := GridContainer.new()
		grid.columns = 6
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		for rec: Dictionary in GameState.RECIPES:
			if int(rec["tier"]) == tier_num:
				grid.add_child(_build_engram_unlock_card(rec))
		engram_tiers_box.add_child(grid)

	_refresh_engram_preview()

func _build_engram_unlock_card(rec: Dictionary) -> Control:
	var rid := str(rec["id"])
	var info: Dictionary = GameState.ITEM_INFO[rid]
	var req_lv := int(rec["level"])
	var ep_cost := int(rec.get("ep", 0))
	var learned := GameState.is_engram_unlocked(rid)
	var lv_ok := GameState.player_level >= req_lv
	var ep_ok := GameState.engram_points >= ep_cost

	var bg := Color(0.07, 0.09, 0.11, 0.88)
	var border := Color(0.24, 0.28, 0.32, 0.78)
	var status_txt := "🔒 Req Lv %d" % req_lv
	var status_col := Color("#ff877a")

	if learned:
		bg = Color(0.08, 0.18, 0.13, 0.95)
		border = Color("#46eb83")
		status_txt = "✓ LEARNED"
		status_col = Color("#8affb2")
	elif lv_ok and ep_ok:
		bg = Color(0.16, 0.14, 0.07, 0.95)
		border = Color("#ffd54f")
		status_txt = "⚡ UNLOCK (%d EP)" % ep_cost
		status_col = Color("#ffe678")
	elif lv_ok:
		bg = Color(0.12, 0.11, 0.09, 0.90)
		border = Color(0.55, 0.46, 0.28, 0.85)
		status_txt = "Need %d EP" % ep_cost
		status_col = Color("#d9be82")

	if rid == previewed_engram_id:
		border = border.lightened(0.35)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(180, 112)
	card.add_theme_stylebox_override("panel", make_card_style(bg, border, 6, 7))

	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_PASS
	vb.add_theme_constant_override("separation", 3)
	card.add_child(vb)

	var top_r := HBoxContainer.new()
	top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := TextureRect.new()
	ic.texture = ItemIcons.get_icon(rid)
	ic.custom_minimum_size = Vector2(44, 44)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.modulate = Color.WHITE if (learned or lv_ok) else Color(0.55, 0.60, 0.64, 0.8)
	top_r.add_child(ic)

	var meta_vb := VBoxContainer.new()
	meta_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lv_lbl := Label.new()
	lv_lbl.text = "Lv %d  •  %s" % [req_lv, ("Free" if ep_cost == 0 else "%d EP" % ep_cost)]
	lv_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lv_lbl.add_theme_font_size_override("font_size", 11)
	lv_lbl.add_theme_color_override("font_color", Color("#b8d4cc"))
	meta_vb.add_child(lv_lbl)

	var st_lbl := Label.new()
	st_lbl.text = status_txt
	st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	st_lbl.add_theme_font_size_override("font_size", 11)
	st_lbl.add_theme_color_override("font_color", status_col)
	meta_vb.add_child(st_lbl)
	top_r.add_child(meta_vb)
	vb.add_child(top_r)

	var nm_lbl := Label.new()
	nm_lbl.text = str(info["name"])
	nm_lbl.clip_text = true
	nm_lbl.add_theme_font_size_override("font_size", 12)
	nm_lbl.add_theme_color_override("font_color", Color("#f0faf4") if (learned or lv_ok) else Color("#8fa19b"))
	vb.add_child(nm_lbl)

	card.mouse_entered.connect(func():
		previewed_engram_id = rid
		_refresh_engram_preview()
	)
	card.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			previewed_engram_id = rid
			if not learned:
				if not lv_ok:
					GameState.toast_requested.emit("Reach Survivor Level %d to unlock %s!" % [req_lv, str(info["name"])])
				elif GameState.unlock_engram(rid):
					selected_recipe_id = rid
			populate_engrams_page()
	)
	return card

func _refresh_engram_preview() -> void:
	var rec := GameState.get_recipe(previewed_engram_id)
	if rec.is_empty():
		return
	var rid := str(rec["id"])
	var info: Dictionary = GameState.ITEM_INFO[rid]
	engram_preview_icon.texture = ItemIcons.get_icon(rid)

	var parts: Array[String] = []
	var cost: Dictionary = rec["cost"]
	for cid: String in cost.keys():
		parts.append("%d× %s" % [int(cost[cid]), str(GameState.ITEM_INFO[cid]["name"])])

	var state_badge := "[color=#6ef59c][✓ Learned — Ready in Crafting Tab][/color]" if GameState.is_engram_unlocked(rid) else "[color=#ffe073][Click Card Above to Spend %d EP & Unlock][/color]" % int(rec["ep"])
	engram_preview_text.text = "[b][color=#eefaf3]%s[/color][/b]   [color=#8fd8e8](Req Lv %d • Cost %d EP)[/color]   %s\n[color=#c8dbd4]%s[/color]   •   [color=#ffd996]Crafting Cost: %s[/color]" % [
		str(info["name"]), int(rec["level"]), int(rec["ep"]), state_badge, str(rec["desc"]), ", ".join(parts)
	]

# ==============================================================================
# SUPPLY CHEST TRANSFER LOGIC & CONTAINER GRID POPULATION
# ==============================================================================
func deposit_to_chest(chest_node: Node3D, item_id: String, amount: int) -> int:
	if not is_instance_valid(chest_node) or item_id.is_empty() or amount <= 0:
		return 0
	var have := GameState.count_item(item_id)
	var move_cnt := mini(have, amount)
	if move_cnt <= 0:
		return 0
	var cinv: Dictionary = (chest_node.get_meta("chest_inv", {}) as Dictionary).duplicate()
	if not cinv.has(item_id) and cinv.size() >= CHEST_GRID_SLOTS:
		GameState.toast_requested.emit("Supply Chest is full (%d/%d item slots occupied)!" % [CHEST_GRID_SLOTS, CHEST_GRID_SLOTS])
		return 0
	if not GameState.remove_item(item_id, move_cnt):
		return 0
	cinv[item_id] = int(cinv.get(item_id, 0)) + move_cnt
	chest_node.set_meta("chest_inv", cinv)
	if is_instance_valid(world_ref):
		world_ref.update_storage_box_sign(chest_node)
	if chest_modal.visible and active_chest_node == chest_node:
		populate_chest_modal()
	return move_cnt

func withdraw_from_chest(chest_node: Node3D, item_id: String, amount: int) -> int:
	if not is_instance_valid(chest_node) or item_id.is_empty() or amount <= 0:
		return 0
	var cinv: Dictionary = (chest_node.get_meta("chest_inv", {}) as Dictionary).duplicate()
	var have := int(cinv.get(item_id, 0))
	var move_cnt := mini(have, amount)
	if move_cnt <= 0:
		return 0
	var left := have - move_cnt
	if left <= 0:
		cinv.erase(item_id)
	else:
		cinv[item_id] = left
	chest_node.set_meta("chest_inv", cinv)
	GameState.add_item(item_id, move_cnt, true)
	if is_instance_valid(world_ref):
		world_ref.update_storage_box_sign(chest_node)
	if chest_modal.visible and active_chest_node == chest_node:
		populate_chest_modal()
	return move_cnt

func deposit_all_resources_to_chest(chest_node: Node3D) -> int:
	if not is_instance_valid(chest_node):
		return 0
	var total_moved := 0
	var keys := GameState.inventory.keys().duplicate()
	keys.sort()
	for k in keys:
		var sid := str(k)
		var cnt := GameState.count_item(sid)
		if cnt <= 0:
			continue
		var cat := str(GameState.ITEM_INFO.get(sid, {}).get("cat", "Resource"))
		if cat in ["Resource", "Mutagen"]:
			total_moved += deposit_to_chest(chest_node, sid, cnt)
	return total_moved

func take_all_from_chest(chest_node: Node3D) -> int:
	if not is_instance_valid(chest_node):
		return 0
	var total_taken := 0
	var cinv: Dictionary = (chest_node.get_meta("chest_inv", {}) as Dictionary).duplicate()
	var keys := cinv.keys()
	keys.sort()
	for k in keys:
		var sid := str(k)
		var cnt := int(cinv.get(sid, 0))
		if cnt > 0:
			total_taken += withdraw_from_chest(chest_node, sid, cnt)
	return total_taken

func populate_chest_modal() -> void:
	clear_children(chest_bp_grid)
	clear_children(chest_box_grid)
	if not is_instance_valid(active_chest_node):
		return

	var bp_ids: Array[String] = []
	var bp_raw := GameState.inventory.keys()
	bp_raw.sort()
	for k in bp_raw:
		var sid := str(k)
		if GameState.count_item(sid) > 0:
			bp_ids.append(sid)

	var cinv: Dictionary = active_chest_node.get_meta("chest_inv", {})
	var ch_ids: Array[String] = []
	var ch_raw := cinv.keys()
	ch_raw.sort()
	for ck in ch_raw:
		var csid := str(ck)
		if int(cinv.get(csid, 0)) > 0:
			ch_ids.append(csid)

	chest_summary_lbl.text = "[color=#b8d9ce][b]Controls:[/b]  LMB [color=#ffe680]×1[/color]  •  Shift+LMB [color=#ffe680]×5[/color]  •  RMB [color=#ffe680]All[/color][/color]   •   [color=#a8e6cf]⚖ Carry: %.1f / %.0f kg[/color]   •   [color=#ffd980]Chest Slots: %d / %d[/color]" % [
		GameState.get_current_carry_weight(), GameState.get_player_max_weight(), ch_ids.size(), CHEST_GRID_SLOTS
	]

	var bp_cells := maxi(INV_GRID_SLOTS, int(ceil(float(bp_ids.size()) / 6.0)) * 6)
	for i in range(bp_cells):
		var iid := bp_ids[i] if i < bp_ids.size() else ""
		var cnt := GameState.count_item(iid) if not iid.is_empty() else 0
		chest_bp_grid.add_child(_build_chest_transfer_tile(iid, cnt, true))

	for j in range(CHEST_GRID_SLOTS):
		var cid := ch_ids[j] if j < ch_ids.size() else ""
		var ccnt := int(cinv.get(cid, 0)) if not cid.is_empty() else 0
		chest_box_grid.add_child(_build_chest_transfer_tile(cid, ccnt, false))

func _build_chest_transfer_tile(item_id: String, count: int, from_backpack: bool) -> Control:
	var cell := PanelContainer.new()
	cell.custom_minimum_size = Vector2(84, 84)
	if item_id.is_empty() or count <= 0:
		var empty_border := Color(0.16, 0.21, 0.23, 0.65) if from_backpack else Color(0.28, 0.23, 0.14, 0.65)
		cell.add_theme_stylebox_override("panel", make_card_style(Color(0.06, 0.08, 0.09, 0.72), empty_border, 3, 5))
		return cell

	var info: Dictionary = GameState.ITEM_INFO.get(item_id, {"name": item_id, "short": item_id, "cat": "Resource"})
	var cat := str(info.get("cat", "Resource"))
	var accent := ItemIcons.category_color(cat)
	cell.add_theme_stylebox_override("panel", make_card_style(Color(0.08, 0.11, 0.13, 0.94), accent.darkened(0.12), 4, 6))
	var action_word := "Deposit into Supply Chest" if from_backpack else "Withdraw to Backpack"
	cell.tooltip_text = "%s (×%d)\nLeft-Click: %s ×1\nShift+Click: %s ×5\nRight-Click: %s All" % [
		str(info["name"]), count, action_word, action_word, action_word
	]

	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	cell.add_child(box)

	var icon := TextureRect.new()
	icon.texture = ItemIcons.get_icon(item_id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(16, 4)
	icon.size = Vector2(44, 44)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon)

	var cnt_lbl := Label.new()
	cnt_lbl.text = "×%d" % count
	cnt_lbl.position = Vector2(28, 0)
	cnt_lbl.size = Vector2(46, 16)
	cnt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cnt_lbl.add_theme_font_size_override("font_size", 11)
	cnt_lbl.add_theme_color_override("font_color", Color("#fff0a6"))
	box.add_child(cnt_lbl)

	var nm_lbl := Label.new()
	nm_lbl.text = str(info.get("short", info["name"]))
	nm_lbl.position = Vector2(0, 54)
	nm_lbl.size = Vector2(76, 18)
	nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm_lbl.clip_text = true
	nm_lbl.add_theme_font_size_override("font_size", 10)
	nm_lbl.add_theme_color_override("font_color", Color("#e5f2ec"))
	box.add_child(nm_lbl)

	cell.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and is_instance_valid(active_chest_node):
			var mb := ev as InputEventMouseButton
			var xfer_amt := 0
			if mb.button_index == MOUSE_BUTTON_RIGHT or (mb.button_index == MOUSE_BUTTON_LEFT and mb.double_click):
				xfer_amt = count
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				xfer_amt = 5 if mb.shift_pressed else 1
			if xfer_amt > 0:
				if from_backpack:
					deposit_to_chest(active_chest_node, item_id, xfer_amt)
				else:
					withdraw_from_chest(active_chest_node, item_id, xfer_amt)
	)
	return cell

# ==============================================================================
# POPULATE ESCAPE PAUSE & TITLE EXPEDITION ARCHIVE SLOTS
# ==============================================================================
func populate_pause_slots() -> void:
	if is_instance_valid(pause_resume_btn):
		if _slots_opened_from_title:
			pause_resume_btn.set_blade_content("BACK TO TITLE", "Return to Scenic Overlook [Esc]")
		else:
			pause_resume_btn.set_blade_content("RESUME EXPEDITION", "Return to island [Esc]")
	if is_instance_valid(pause_status_lbl):
		var b_nm := "Primeval Valley"
		if is_instance_valid(world_ref) and is_instance_valid(survivor_ref):
			b_nm = str(world_ref.get_biome_at(survivor_ref.global_position).get("name", "Primeval Valley"))
		pause_status_lbl.text = "Level %d   •   %s" % [GameState.player_level, b_nm]
	_populate_save_slots_into(save_slots_box, not _slots_opened_from_title)

func _populate_save_slots_into(target_box: VBoxContainer, allow_saving: bool) -> void:
	clear_children(target_box)
	for slot_i in range(0, 4):
		var is_auto := (slot_i == 0)
		var summary := GameState.get_save_slot_summary(slot_i)
		var exists := bool(summary.get("exists", false))

		var card := PanelContainer.new()
		var border_col := (MenuUIKit.COL_BORDER_GOLD if is_auto else MenuUIKit.COL_BORDER_JADE) if exists else Color(0.20, 0.27, 0.30, 0.65)
		var bg_col := Color(0.068, 0.102, 0.122, 0.95) if exists else Color(0.048, 0.068, 0.084, 0.82)
		var st_box := make_card_style(bg_col, border_col, 12, 6)
		st_box.set_border_width_all(1)
		st_box.border_width_left = 4 if exists else 2
		card.add_theme_stylebox_override("panel", st_box)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 14)
		card.add_child(hb)

		var txt := RichTextLabel.new()
		txt.bbcode_enabled = true
		txt.fit_content = true
		txt.scroll_active = false
		txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var slot_title := "ROLLING AUTOSAVE" if is_auto else ("EXPEDITION SLOT %d" % slot_i)
		var title_col := "#ecc26c" if is_auto else "#74e6c4"
		if exists:
			var mode_s := str(summary.get("mode", "Explorer")).to_upper()
			txt.text = "[b][color=%s]%s[/color][/b]   [color=#fff0c2]LV %d[/color]   •   [color=#d9ece6]%s[/color]   [color=#a9c4bc][%s][/color]\n[color=#93aba4]%d Tames   •   %d Structures   •   %d / %d Relics   •   Saved %s[/color]" % [
				title_col, slot_title, int(summary.get("level", 1)), str(summary.get("biome", "Primeval Valley")), mode_s,
				int(summary.get("tames", 0)), int(summary.get("structures", 0)), int(summary.get("relics", 0)),
				ValleyWorld.TOTAL_RELIC_SITES, str(summary.get("timestamp", ""))
			]
		else:
			txt.text = "[b][color=#7f9690]%s   —   %s[/color][/b]\n[color=#5e736e]%s[/color]" % [
				slot_title,
				"NO AUTOSAVE RECORDED" if is_auto else "EMPTY ARCHIVE SLOT",
				"Recorded automatically every 4 minutes and on exit." if is_auto else "Record your current level, homestead, relics, and dinosaurs."
			]
		hb.add_child(txt)

		var act_hb := HBoxContainer.new()
		act_hb.alignment = BoxContainer.ALIGNMENT_END
		act_hb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_hb.add_theme_constant_override("separation", 8)

		if allow_saving and not is_auto:
			var save_b := Button.new()
			save_b.text = "Overwrite" if exists else "Save"
			save_b.custom_minimum_size = Vector2(96, 36)
			save_b.pressed.connect(func():
				SoundFX.play_2d("ui_click", -5.5, 1.05)
				GameState.save_game_to_slot(slot_i, world_ref, survivor_ref)
				populate_pause_slots()
				if title_open:
					_refresh_title_screen_buttons()
			)
			act_hb.add_child(save_b)

		var load_b := Button.new()
		load_b.text = "Load"
		load_b.disabled = not exists
		load_b.custom_minimum_size = Vector2(88, 36)
		if exists:
			MenuUIKit.style_hero_button(load_b, is_auto)
		load_b.pressed.connect(func():
			if GameState.load_game_from_slot(slot_i, world_ref, survivor_ref):
				SoundFX.play_2d("ui_click", -4.5, 1.04)
				if title_open or _slots_opened_from_title:
					dismiss_title_screen()
				else:
					close_all_modals()
		)
		act_hb.add_child(load_b)
		hb.add_child(act_hb)

		target_box.add_child(card)

# ==============================================================================
# TIER-3 GENE CRUCIBLE LOGIC
# ==============================================================================
func populate_crucible_modal() -> void:
	candidate_sires.clear()
	candidate_dams.clear()
	sire_select.clear()
	dam_select.clear()

	for node in get_tree().get_nodes_in_group("creatures"):
		if not (node is CreatureActor): continue
		var c := node as CreatureActor
		if not c.is_tamed or c.is_dead or c.is_unconscious or c.is_juvenile:
			continue
		var label := "%s (Lv %d • %s • Mut×%d)" % [
			str(c.dna["nickname"]), int(c.dna["level"]), c.species_id.capitalize(), int(c.dna.get("mutation_count", 0))
		]
		if str(c.dna.get("sex", "M")) == "M":
			candidate_sires.append(c)
			sire_select.add_item("♂ " + label)
		else:
			candidate_dams.append(c)
			dam_select.add_item("♀ " + label)

	mutation_select.clear()
	selectable_mutation_ids.clear()
	mutation_select.add_item("No Mutagen Catalyst (Selective Stat/Coat Inheritance + Spontaneous Mutation Only)")
	selectable_mutation_ids.append("")

	for m_id: String in Genome.MUTATION_CATALOG.keys():
		var m_def: Dictionary = Genome.MUTATION_CATALOG[m_id]
		var req_mut: String = str(m_def["mutagen"])
		var have_cnt := GameState.count_item(req_mut)
		var mut_name: String = str(GameState.ITEM_INFO[req_mut]["name"])
		mutation_select.add_item("🧬 %s  [Requires 1x %s — Have: %d]  •  %s" % [
			str(m_def["title"]), mut_name, have_cnt, str(m_def["desc"])
		])
		selectable_mutation_ids.append(m_id)

	_refresh_crucible_preview()

func _refresh_crucible_preview() -> void:
	if candidate_sires.is_empty() or candidate_dams.is_empty():
		parent_compare_label.text = "[color=#ffad87]Need at least one adult tamed Male (♂) and one adult tamed Female (♀) of the same species![/color]\nTip: Use your Gene-Spyglass or check dinosaur nameplates (♂ / ♀) when taming a breeding pair."
		crucible_status_label.text = "Status: Awaiting tamed Male + Female pair."
		return

	var sire := candidate_sires[clampi(sire_select.selected, 0, candidate_sires.size() - 1)]
	var dam := candidate_dams[clampi(dam_select.selected, 0, candidate_dams.size() - 1)]
	var match_ok := (sire.species_id == dam.species_id)
	var sp_col := "#8cf5a4" if match_ok else "#ff7a6b"
	parent_compare_label.text = "[color=#7be8ff][b]SIRE (♂):[/b][/color] %s\n\n[color=#ffb5e8][b]DAM (♀):[/b][/color] %s\n\n[color=%s]%s[/color]" % [
		Genome.summary_line(sire.dna),
		Genome.summary_line(dam.dna),
		sp_col,
		"✓ Species Compatible — Ready for Selective Gene-Splicing!" if match_ok else "✗ Species Mismatch — Select a Sire & Dam of the same species!"
	]
	crucible_status_label.text = "Engineered Embryo will spawn beside the Gene Crucible (16s incubation, or press [E] on Egg to Flash-Hatch!)."

func _on_synthesize_pressed() -> void:
	if candidate_sires.is_empty() or candidate_dams.is_empty():
		GameState.toast_requested.emit("Tame an adult Male (♂) & Female (♀) of the same species first!")
		return
	var sire := candidate_sires[clampi(sire_select.selected, 0, candidate_sires.size() - 1)]
	var dam := candidate_dams[clampi(dam_select.selected, 0, candidate_dams.size() - 1)]
	var chosen_mut := selectable_mutation_ids[clampi(mutation_select.selected, 0, selectable_mutation_ids.size() - 1)]
	var coat_mode := "auto"
	if coat_source_opt.selected == 1: coat_mode = "sire"
	elif coat_source_opt.selected == 2: coat_mode = "dam"

	var egg := synthesize_crucible_embryo(
		sire, dam,
		lock_best_stats_chk.button_pressed,
		coat_mode,
		chosen_mut,
		overdrive_chk.button_pressed
	)
	if is_instance_valid(egg):
		close_all_modals()

func synthesize_crucible_embryo(sire: CreatureActor, dam: CreatureActor, favor_best_stats: bool,
		coat_mode: String, target_mutation_id: String, high_voltage: bool) -> Node3D:
	if not is_instance_valid(sire) or not is_instance_valid(dam) or not is_instance_valid(world_ref):
		return null
	if sire.species_id != dam.species_id:
		GameState.toast_requested.emit("Sire and Dam must belong to the same species!")
		return null

	var used_mutagen := ""
	if not target_mutation_id.is_empty() and Genome.MUTATION_CATALOG.has(target_mutation_id):
		used_mutagen = str(Genome.MUTATION_CATALOG[target_mutation_id]["mutagen"])
		if not GameState.remove_item(used_mutagen, 1):
			var mname: String = str(GameState.ITEM_INFO[used_mutagen]["name"])
			GameState.toast_requested.emit("Missing Mutagen Catalyst: Need 1x %s!" % mname)
			return null

	var locks := {
		"favor_best": favor_best_stats,
		"coat_source": coat_mode,
		"target_mutation": target_mutation_id,
	}
	if favor_best_stats:
		for st: String in ["hp", "stamina", "melee", "speed"]:
			locks["stat_" + st] = "sire"

	var child_dna := Genome.breed_offspring(sire.dna, dam.dna, world_ref.rng, locks, used_mutagen, high_voltage)
	var spawn_spot := sire.global_position + Vector3(1.5, 0.25, 1.5)
	if is_instance_valid(active_crucible_node):
		spawn_spot = active_crucible_node.global_position + Vector3(1.9, 0.25, 0.0)

	var egg := world_ref.spawn_incubating_egg(child_dna, spawn_spot, 16.0)
	GameState.grant_xp(85.0)
	GameState.toast_requested.emit("BIO-SYNTHESIS COMPLETE! Incubating %s (%s)!" % [
		str(child_dna["nickname"]), str(child_dna.get("mutation_log", ""))
	])
	return egg

# ==============================================================================
# TOASTS & LIVE HUD LOOP
# ==============================================================================
func _on_toast_requested(msg: String) -> void:
	push_toast(msg)

func _on_item_collected(item_id: String, amount: int, new_total: int) -> void:
	push_loot_popup(item_id, amount, new_total)

func push_loot_popup(item_id: String, amount: int, new_total: int) -> void:
	if not GameState.ITEM_INFO.has(item_id):
		return
	var info: Dictionary = GameState.ITEM_INFO[item_id]
	var item_name := str(info.get("name", item_id))
	var cat := str(info.get("cat", "Resource"))

	# Live-stack repeated pickups of the same item in place so multi-resource harvests stay compact & readable!
	if _active_loot_rows.has(item_id):
		var entry: Dictionary = _active_loot_rows[item_id]
		var row_panel := entry.get("panel") as PanelContainer
		if is_instance_valid(row_panel):
			var sum_added := int(entry.get("added", 0)) + amount
			entry["added"] = sum_added
			(entry["name_lbl"] as Label).text = "+%d %s" % [sum_added, item_name]
			(entry["tot_lbl"] as Label).text = "(%d)" % new_total
			row_panel.modulate.a = 1.0
			var old_tw := entry.get("tween") as Tween
			if old_tw and old_tw.is_valid():
				old_tw.kill()
			var tw_r := create_tween()
			tw_r.tween_interval(3.4)
			tw_r.tween_property(row_panel, "modulate:a", 0.0, 0.45)
			tw_r.tween_callback(func():
				_active_loot_rows.erase(item_id)
				if is_instance_valid(row_panel):
					row_panel.queue_free()
			)
			entry["tween"] = tw_r
			return
		_active_loot_rows.erase(item_id)

	var border_col := Color(0.36, 0.78, 0.58, 0.85)
	if cat == "Mutagen":
		border_col = Color(0.38, 0.88, 0.96, 0.92)
	elif cat in ["Tool", "Gear", "Saddle", "Armor"]:
		border_col = Color(0.94, 0.78, 0.36, 0.90)

	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", make_card_style(Color(0.05, 0.09, 0.10, 0.84), border_col, 5, 6))
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(row)

	var icon_r := TextureRect.new()
	icon_r.texture = ItemIcons.get_icon(item_id)
	icon_r.custom_minimum_size = Vector2(20, 20)
	icon_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon_r)

	var n_lbl := Label.new()
	n_lbl.text = "+%d %s" % [amount, item_name]
	n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n_lbl.clip_text = true
	n_lbl.add_theme_font_size_override("font_size", 13)
	n_lbl.add_theme_color_override("font_color", Color("#e8fbf0") if cat != "Mutagen" else Color("#9ef7ff"))
	row.add_child(n_lbl)

	var t_lbl := Label.new()
	t_lbl.text = "(%d)" % new_total
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	t_lbl.add_theme_font_size_override("font_size", 12)
	t_lbl.add_theme_color_override("font_color", Color("#9db8ae"))
	row.add_child(t_lbl)

	loot_feed_box.add_child(pill)
	while loot_feed_box.get_child_count() > 8:
		var oldest_p := loot_feed_box.get_child(0)
		for k: String in _active_loot_rows.keys():
			if (_active_loot_rows[k] as Dictionary).get("panel") == oldest_p:
				_active_loot_rows.erase(k)
				break
		loot_feed_box.remove_child(oldest_p)
		oldest_p.queue_free()

	var tw := create_tween()
	tw.tween_interval(3.4)
	tw.tween_property(pill, "modulate:a", 0.0, 0.45)
	tw.tween_callback(func():
		_active_loot_rows.erase(item_id)
		if is_instance_valid(pill):
			pill.queue_free()
	)
	_active_loot_rows[item_id] = {
		"panel": pill,
		"added": amount,
		"name_lbl": n_lbl,
		"tot_lbl": t_lbl,
		"tween": tw,
	}

func _on_explorer_note_discovered(title: String, lore: String, found_count: int, total_count: int) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", make_card_style(Color(0.11, 0.09, 0.05, 0.94), Color(0.96, 0.78, 0.34, 0.96)))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lbl := Label.new()
	lbl.text = "📜 %s  (Explorer Relics %d / %d)\n%s" % [title, found_count, total_count, lore]
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color("#fff2cc"))
	panel.add_child(lbl)
	toast_box.add_child(panel)
	while toast_box.get_child_count() > 4:
		var oldest := toast_box.get_child(0)
		toast_box.remove_child(oldest)
		oldest.queue_free()
	var tw := create_tween()
	tw.tween_interval(9.0)
	tw.tween_property(panel, "modulate:a", 0.0, 0.8)
	tw.tween_callback(panel.queue_free)

func push_toast(msg: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", make_card_style(Color(0.06, 0.10, 0.11, 0.88), Color(0.42, 0.78, 0.62, 0.85), 7, 7))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lbl := Label.new()
	lbl.text = msg
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color("#eafaf0"))
	panel.add_child(lbl)
	toast_box.add_child(panel)
	while toast_box.get_child_count() > 3:
		var oldest := toast_box.get_child(0)
		toast_box.remove_child(oldest)
		oldest.queue_free()

	var tw := create_tween()
	tw.tween_interval(4.8)
	tw.tween_property(panel, "modulate:a", 0.0, 0.6)
	tw.tween_callback(panel.queue_free)

func _on_draw_monocular_scope() -> void:
	var sz := monocular_scope.size
	if sz.x < 10.0 or sz.y < 10.0:
		return
	var center := sz * 0.5
	var r_lens := minf(sz.x, sz.y) * 0.43
	var r_outer := sz.length() * 0.56
	var mask_col := Color(0.02, 0.03, 0.04, 0.94)
	var segs := 56
	for i in range(segs):
		var a0 := float(i) * TAU / float(segs)
		var a1 := float(i + 1) * TAU / float(segs)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		var quad := PackedVector2Array([
			center + d0 * r_lens, center + d1 * r_lens,
			center + d1 * r_outer, center + d0 * r_outer
		])
		monocular_scope.draw_colored_polygon(quad, mask_col)

	# Subtle optical lens edge shading + brushed brass housing bezel + glowing cyan crystal scanner ring
	monocular_scope.draw_arc(center, r_lens - 7.0, 0.0, TAU, 72, Color(0.04, 0.16, 0.22, 0.30), 14.0)
	monocular_scope.draw_arc(center, r_lens + 2.5, 0.0, TAU, 72, Color(0.76, 0.61, 0.28, 0.95), 5.5)
	monocular_scope.draw_arc(center, r_lens - 1.2, 0.0, TAU, 72, Color(0.32, 0.92, 0.98, 0.82), 2.0)

	# Unobstructed center pinpoint & fine stadia rangefinder mil-ticks
	var locked := is_instance_valid(survivor_ref) and is_instance_valid(survivor_ref.scanned_creature)
	var hair_col := Color(0.42, 0.96, 1.0, 0.55) if locked else Color(0.76, 0.92, 0.95, 0.38)
	var r_in := 30.0
	var r_end := r_lens * 0.74
	monocular_scope.draw_circle(center, 2.2, Color(0.65, 1.0, 0.95, 0.92) if locked else Color(0.95, 0.98, 1.0, 0.85))
	for dir_v: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		monocular_scope.draw_line(center + dir_v * r_in, center + dir_v * r_end, hair_col, 1.2)
		var perp := Vector2(-dir_v.y, dir_v.x)
		var d_step := 40.0
		while r_in + d_step < r_end - 8.0:
			var tp := center + dir_v * (r_in + d_step)
			monocular_scope.draw_line(tp - perp * 4.5, tp + perp * 4.5, hair_col, 1.1)
			d_step += 40.0

	if locked:
		var b_col := Color(0.38, 0.98, 0.86, 0.90)
		var b_r := 36.0
		var b_len := 11.0
		for sx: float in [-1.0, 1.0]:
			for sy: float in [-1.0, 1.0]:
				var c_pt := center + Vector2(sx * b_r, sy * b_r)
				monocular_scope.draw_line(c_pt, c_pt - Vector2(sx * b_len, 0.0), b_col, 2.0)
				monocular_scope.draw_line(c_pt, c_pt - Vector2(0.0, sy * b_len), b_col, 2.0)

func _process(delta: float) -> void:
	if not is_instance_valid(survivor_ref):
		return
	if title_open:
		return

	# Rolling non-intrusive Expedition Autosave (every 4 minutes during active gameplay)
	if not get_tree().paused:
		_autosave_accum += delta
		if _autosave_accum >= AUTOSAVE_INTERVAL_SEC:
			_autosave_accum = 0.0
			GameState.save_game_to_slot(0, world_ref, survivor_ref, true)

	var scoped_now := survivor_ref.is_monocular_scoped and not survivor_ref.ui_open
	if monocular_scope.visible != scoped_now:
		monocular_scope.visible = scoped_now
		scope_header_panel.visible = scoped_now
		compass_bar.visible = not scoped_now
		crosshair_dot.visible = not scoped_now
		toast_box.offset_top = 74 if scoped_now else 46
		toast_box.offset_bottom = 234 if scoped_now else 206
		if scoped_now:
			monocular_scope.queue_redraw()
	var locked_now := is_instance_valid(survivor_ref.scanned_creature)
	if scoped_now and locked_now != _prev_scope_locked:
		_prev_scope_locked = locked_now
		monocular_scope.queue_redraw()

	# Smooth 60+ FPS per-frame updates for Floating 3D->2D Numbers, Threat Arcs, Compass Heading & Live Map View!
	_update_floating_numbers(delta)
	_tick_hit_and_threat_indicators(delta)
	var cam_fwd := -survivor_ref.camera.global_transform.basis.z
	var cur_heading := atan2(cam_fwd.x, -cam_fwd.z)
	if compass_bar.visible and absf(angle_difference(cur_heading, _prev_compass_yaw)) > 0.004:
		_prev_compass_yaw = cur_heading
		compass_bar.queue_redraw()
	if map_modal.visible:
		_map_refresh_accum += delta
		if _map_refresh_accum >= 0.25:
			_map_refresh_accum = 0.0
			_refresh_map_fog_texture()
			populate_map_sidebar()
		map_canvas.queue_redraw()

	# Center prompt stays instant; heavy BBCode layout & group queries run at 12 Hz with diff-checks!
	if prompt_label.text != survivor_ref.prompt_text:
		prompt_label.text = survivor_ref.prompt_text

	_hud_accum += delta
	if _hud_accum < 0.085:
		return
	_hud_accum = 0.0

	_refresh_compass_and_aggro_targets()

	# 1. Update Top-Left Survivor Vitals & Current ARK Biome Region
	var biome_line := ""
	if is_instance_valid(world_ref):
		var b_info := world_ref.get_biome_at(survivor_ref.global_position)
		var b_name := str(b_info.get("name", "Primeval Valley"))
		if b_name != last_biome_name:
			if not last_biome_name.is_empty():
				push_toast("Entered Region: %s  •  %s" % [b_name, str(b_info.get("sub", ""))])
			last_biome_name = b_name
		biome_line = "[color=#8ee8d8]📍 %s[/color]\n" % b_name

	var held_id := survivor_ref.current_item_id()
	var ammo_line := ""
	if held_id == "longneck_rifle":
		ammo_line = "[color=#9af5c4]Rifle Ammo: Bio-Tranq Dart (×%d)[/color]" % GameState.count_item("tranq_dart")
	else:
		var arrow_name: String = str(GameState.ITEM_INFO[survivor_ref.active_arrow_type]["name"])
		ammo_line = "[color=#c5d6ce]Bow Ammo [R]: %s (×%d)[/color]" % [arrow_name, GameState.count_item(survivor_ref.active_arrow_type)]

	var oxy_str := ""
	if survivor_ref.is_swimming or survivor_ref.oxygen < 99.5:
		oxy_str = "   [color=#5cf2ff]🌊 OXY %.0f%%[/color]" % survivor_ref.oxygen
	var stat_pt_badge := ("   [b][color=#8affb5]★ +%d STAT [Tab][/color][/b]" % GameState.player_stat_points) if GameState.player_stat_points > 0 else ""
	var cur_wt := GameState.get_current_carry_weight()
	var max_wt := GameState.get_player_max_weight()
	var wt_str := "[color=#b8ded2]⚖ %.0f/%.0f[/color]" % [cur_wt, max_wt]
	if cur_wt > max_wt + 0.01:
		wt_str = "[b][color=#ff695c]⚖ %.0f/%.0f OVER![/color][/b]" % [cur_wt, max_wt]
	elif cur_wt > max_wt * 0.85:
		wt_str = "[color=#ffd466]⚖ %.0f/%.0f[/color]" % [cur_wt, max_wt]
	var new_vitals := biome_line + "[b][color=#a6f5c6]SURVIVOR  Lv %d[/color][/b]   [color=#9ec4b5]XP %.0f / %.0f[/color]   [color=#ffe175]⚡ %d EP[/color]%s\n" % [
		GameState.player_level, GameState.player_xp, GameState.xp_for_next_level(), GameState.engram_points, stat_pt_badge
	] + "[color=#ff8a7a]HP %.0f/%.0f[/color]   [color=#7de8ff]STAM %.0f/%.0f[/color]   [color=#ffd27a]FOOD %.0f%%[/color]   %s%s\n" % [
		survivor_ref.health, survivor_ref.max_health, survivor_ref.stamina, survivor_ref.max_stamina, survivor_ref.hunger, wt_str, oxy_str
	] + ammo_line
	if new_vitals != _prev_vitals_bb:
		_prev_vitals_bb = new_vitals
		vitals_label.text = new_vitals

	# 2. Update Active Mounted Dinosaur Card
	if is_instance_valid(survivor_ref.mounted_dino):
		var d := survivor_ref.mounted_dino
		mount_panel.show()
		var cam_mode := "3rd-Person Orbit" if survivor_ref.third_person_mount else "1st-Person Saddle"
		var d_unspent := int(d.dna.get("unspent_points", 0))
		var lvl_up_str := ("   [b][color=#ffe466]★ +%d LVL UP! [Press F][/color][/b]" % d_unspent) if d_unspent > 0 else ("   [color=#9ec4b5]XP %.0f/%.0f [F][/color]" % [float(d.dna.get("dino_xp", 0.0)), d.xp_for_next_dino_level()])
		var new_mount := "[b][color=#7bf5b5]MOUNTED: %s (Lv %d)[/color][/b]  •  [color=#87e8ff]%s [V][/color]\n" % [
			str(d.dna["nickname"]), int(d.dna["level"]), cam_mode
		] + "[color=#ff9685]HP %.0f/%.0f[/color]   [color=#7de8ff]STAM %.0f/%.0f[/color]%s\n" % [
			d.health, d.max_hp, d.stamina, d.max_stam, lvl_up_str
		] + "[color=#d4ebe0][LMB] Bite/Harvest  •  [RMB] Ability  •  [F] Level/Name  •  [E] Dismount/Gate[/color]"
		if new_mount != _prev_mount_bb:
			_prev_mount_bb = new_mount
			mount_label.text = new_mount
	else:
		mount_panel.hide()

	# 3. Update Top-Right Guided Milestone Tracker
	var new_ms := build_milestone_text()
	if new_ms != _prev_milestone_bb:
		_prev_milestone_bb = new_ms
		milestone_label.text = new_ms

	# 4. Update DNA Monocular Telescope Scope Telemetry & Scanner Card
	if scoped_now:
		var zoom_mag := 75.0 / maxf(10.0, survivor_ref.monocular_fov)
		var dist_txt := ("%.1fm" % survivor_ref.scanned_distance) if survivor_ref.scanned_distance > 0.2 else "---"
		var lock_txt := "[color=#6ef7c8]TARGET LOCKED[/color]" if is_instance_valid(survivor_ref.scanned_creature) else "[color=#b8d4dc]SCANNING...[/color]"
		var hdr_bb := "[center][b][color=#ffe08a]🔭 DNA MONOCULAR[/color][/b]   •   [color=#87f0ff]%.1f× ZOOM[/color] [color=#9ab8c0][Scroll ±][/color]   •   RANGE: [b]%s[/b]   •   %s[/center]" % [
			zoom_mag, dist_txt, lock_txt
		]
		if hdr_bb != _prev_scope_header_bb:
			_prev_scope_header_bb = hdr_bb
			scope_header_label.text = hdr_bb

	if is_instance_valid(survivor_ref.scanned_creature):
		var sc := survivor_ref.scanned_creature
		scanner_panel.show()
		if scoped_now:
			# Anchor off-center in lower-right of telescope view so the aimed dinosaur in the center lens stays 100% clear!
			scanner_panel.offset_left = 44; scanner_panel.offset_right = 516
			scanner_panel.offset_top = 42; scanner_panel.offset_bottom = 214
		else:
			scanner_panel.offset_left = -260; scanner_panel.offset_right = 260
			scanner_panel.offset_top = 58; scanner_panel.offset_bottom = 180

		var status_tag := "TAMED" if sc.is_tamed else ("UNCONSCIOUS (%.0f%% Tamed)" % sc.taming_progress if sc.is_unconscious else "WILD")
		var bait_line := ""
		if scoped_now and Genome.SPECIES_DEFS.has(sc.species_id):
			var sdef: Dictionary = Genome.SPECIES_DEFS[sc.species_id]
			var prime_n := str(GameState.ITEM_INFO.get(str(sdef["prime_food"]), {}).get("name", ""))
			var tame_n := str(GameState.ITEM_INFO.get(str(sdef["tame_food"]), {}).get("name", ""))
			bait_line = "\n[color=#ffd985]Taming Diet: %s (2×: %s)  •  Dist: %.1fm[/color]" % [tame_n, prime_n, survivor_ref.scanned_distance]
		var new_scan := "[b][color=#6ef3ff]DNA TELEMETRY — %s[/color][/b]\n%s\n[color=#ff9b87]HP %.0f/%.0f[/color]   [color=#c99bff]TORPOR %.0f/%.0f[/color]%s" % [
			status_tag, Genome.summary_line(sc.dna), sc.health, sc.max_hp, sc.torpor, sc.max_torp, bait_line
		]
		if new_scan != _prev_scanner_bb:
			_prev_scanner_bb = new_scan
			scanner_label.text = new_scan
	else:
		scanner_panel.hide()

	# 5. Update Visual Icon 8-Slot HUD Hotbar (zero StyleBox allocations!)
	for i in range(8):
		var id := survivor_ref.hotbar[i]
		var is_sel := (i == survivor_ref.active_slot)
		hotbar_slots[i].add_theme_stylebox_override("panel", _hb_style_sel if is_sel else _hb_style_nrm)
		if id.is_empty() or GameState.count_item(id) <= 0:
			hotbar_icons[i].texture = null
			hotbar_count_labels[i].text = ""
			hotbar_name_labels[i].text = "Fists" if i == 0 else ""
			hotbar_name_labels[i].modulate = Color("#9aa8a2") if not is_sel else Color.WHITE
		else:
			hotbar_icons[i].texture = ItemIcons.get_icon(id)
			var cnt := GameState.count_item(id)
			hotbar_count_labels[i].text = ("×%d" % cnt) if cnt > 1 else ""
			hotbar_name_labels[i].text = str(GameState.ITEM_INFO[id].get("short", id))
			hotbar_name_labels[i].modulate = Color("#fff6cf") if is_sel else Color("#dce8e2")

func build_milestone_text() -> String:
	var has_tools := GameState.count_item("stone_pick") > 0 and (GameState.count_item("stone_hatchet") > 0 or GameState.count_item("metal_hatchet") > 0)
	var has_bow := GameState.count_item("bow") > 0 or GameState.count_item("crossbow") > 0 or GameState.count_item("longneck_rifle") > 0
	var tamed_cnt := 0
	var mutated_gen_cnt := 0
	for n in get_tree().get_nodes_in_group("creatures"):
		if n is CreatureActor and (n as CreatureActor).is_tamed and not (n as CreatureActor).is_dead:
			tamed_cnt += 1
			if int((n as CreatureActor).dna.get("generation", 0)) >= 1:
				mutated_gen_cnt += 1
	var has_crucible := false
	for s in get_tree().get_nodes_in_group("structures"):
		if str(s.get_meta("struct_id", "")) == "gene_crucible":
			has_crucible = true

	var step := ""
	if not has_tools:
		step = "1. Gather Wood, Stone & Flint [LMB/E], unlock Stone Hatchet in [K], and craft tools in [Tab]."
	elif not has_bow:
		step = "2. Reach Lv 2, spend Engram Points [K] on Bola, Bow & Tranq Arrows, then craft them [Tab]."
	elif tamed_cnt == 0:
		step = "3. Snare a Raptor or stalk a Pachyrhinos, KO with Tranq Arrows (or Club), press [E] to tame!"
	elif not has_crucible:
		step = "4. Smelt Metal Ingots in a Forge for Metal Pick/Hatchet/Pike, Saddles [V 3rd-Person] & Lv 6 Gene Crucible!"
	elif mutated_gen_cnt == 0:
		step = "5. Tame a Male (♂) + Female (♀) pair, gather Mutagens & press [E] on your Gene Crucible!"
	else:
		step = "★ APEX BREEDER: Stack multi-organ mutations & challenge the Alpha Tyrannus in the Northern Caldera!"

	var relics_found := world_ref.discovered_relics.size() if is_instance_valid(world_ref) else 0
	return "[b][color=#ffd980]SURVIVAL & EVOLUTION GUIDE[/color][/b]  (Tames: %d • 📜 Relics: %d/%d)\n[color=#e6f2ec]%s[/color]\n[color=#9ab5ad][M] Map • [Tab/I] Inv • [K] Unlocks • [X] Demolish • [Esc] Save/Load • [F10] Gfx[/color]" % [
		tamed_cnt, relics_found, ValleyWorld.TOTAL_RELIC_SITES, step
	]

# ==============================================================================
# FLOATING 3D->2D COMBAT/TORPOR NUMBERS & DIRECTIONAL THREAT / DAMAGE ARCS
# ==============================================================================
func _on_combat_number_spawned(world_pos: Vector3, label_text: String, tint: Color, scale_mult: float) -> void:
	if not is_instance_valid(survivor_ref) or survivor_ref.global_position.distance_squared_to(world_pos) > 7225.0: # 85m^2
		return
	while _floating_numbers.size() >= 24:
		var old_e: Dictionary = _floating_numbers.pop_front()
		var old_l := old_e.get("label") as Label
		if is_instance_valid(old_l):
			old_l.queue_free()

	var lbl := Label.new()
	lbl.text = label_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var f_sz := clampi(int(round(17.0 * scale_mult)), 14, 26)
	lbl.add_theme_font_size_override("font_size", f_sz)
	lbl.add_theme_color_override("font_color", tint)
	lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.06, 0.96))
	lbl.add_theme_constant_override("outline_size", 6)
	floating_numbers_layer.add_child(lbl)
	_floating_numbers.append({
		"label": lbl,
		"world_pos": world_pos,
		"age": 0.0,
		"life": 0.95 if scale_mult <= 1.05 else 1.25,
		"rise": 0.0,
	})
	_position_single_floating_number(_floating_numbers[_floating_numbers.size() - 1])

func _position_single_floating_number(entry: Dictionary) -> void:
	if not is_instance_valid(survivor_ref) or not is_instance_valid(survivor_ref.camera):
		return
	var lbl := entry.get("label") as Label
	if not is_instance_valid(lbl):
		return
	var cam := survivor_ref.camera
	var p3: Vector3 = (entry["world_pos"] as Vector3) + Vector3(0.0, float(entry["rise"]), 0.0)
	if cam.is_position_behind(p3):
		lbl.hide()
		return
	lbl.show()
	var sp := cam.unproject_position(p3)
	var l_sz := lbl.get_minimum_size()
	lbl.position = sp - l_sz * 0.5

func _update_floating_numbers(delta: float) -> void:
	if _floating_numbers.is_empty():
		return
	var i := _floating_numbers.size() - 1
	while i >= 0:
		var entry: Dictionary = _floating_numbers[i]
		var lbl := entry.get("label") as Label
		var age := float(entry["age"]) + delta
		var life := float(entry["life"])
		if not is_instance_valid(lbl) or age >= life:
			if is_instance_valid(lbl):
				lbl.queue_free()
			_floating_numbers.remove_at(i)
		else:
			entry["age"] = age
			entry["rise"] = float(entry["rise"]) + delta * 1.18
			var fade_t := clampf((life - age) / (life * 0.36), 0.0, 1.0)
			lbl.modulate.a = fade_t
			_position_single_floating_number(entry)
		i -= 1

func _on_directional_hit_received(world_from: Vector3, intensity: float) -> void:
	_hit_indicators.append({
		"world_pos": world_from,
		"timer": 1.05,
		"max_t": 1.05,
		"intensity": clampf(intensity, 0.35, 1.0),
	})
	while _hit_indicators.size() > 6:
		_hit_indicators.pop_front()
	threat_overlay.queue_redraw()

func _on_player_respawned() -> void:
	_hit_indicators.clear()
	_aggro_threat_positions.clear()
	threat_overlay.queue_redraw()

func _tick_hit_and_threat_indicators(delta: float) -> void:
	var needs_redraw := not _aggro_threat_positions.is_empty()
	var i := _hit_indicators.size() - 1
	while i >= 0:
		var entry: Dictionary = _hit_indicators[i]
		var rem := float(entry["timer"]) - delta
		if rem <= 0.0:
			_hit_indicators.remove_at(i)
			needs_redraw = true
		else:
			entry["timer"] = rem
			needs_redraw = true
		i -= 1
	if needs_redraw:
		threat_overlay.queue_redraw()

func _on_draw_threat_overlay() -> void:
	if not is_instance_valid(survivor_ref) or survivor_ref.ui_open:
		return
	if _hit_indicators.is_empty() and _aggro_threat_positions.is_empty():
		return
	var sz := threat_overlay.size
	if sz.x < 20.0 or sz.y < 20.0:
		return
	var center := sz * 0.5
	var p_pos := survivor_ref.global_position
	var cam_fwd := -survivor_ref.camera.global_transform.basis.z
	var cam_bearing := atan2(cam_fwd.x, -cam_fwd.z)
	var pulse := 0.55 + 0.45 * sin(float(Time.get_ticks_msec()) * 0.009)

	# 1. Amber Pulsing Stalking / Charging Predator Warning Arcs (within 30m!)
	for t_pos: Vector3 in _aggro_threat_positions:
		var dx := t_pos.x - p_pos.x
		var dz := t_pos.z - p_pos.z
		var dist := sqrt(dx * dx + dz * dz)
		if dist < 0.2:
			continue
		var rel := wrapf(atan2(dx, -dz) - cam_bearing, -PI, PI)
		var scr_ang := -PI * 0.5 + rel
		var prox_w := clampf(1.0 - (dist / 32.0) * 0.55, 0.35, 1.0)
		var warn_col := Color(1.0, 0.68, 0.18, 0.58 * pulse * prox_w)
		var r_w := 114.0
		threat_overlay.draw_arc(center, r_w, scr_ang - 0.23, scr_ang + 0.23, 18, warn_col, 4.5, true)
		var tip_dir := Vector2(cos(scr_ang), sin(scr_ang))
		var tip_perp := Vector2(-tip_dir.y, tip_dir.x)
		var tri := PackedVector2Array([
			center + tip_dir * (r_w + 13.0),
			center + tip_dir * (r_w + 4.0) + tip_perp * 6.0,
			center + tip_dir * (r_w + 4.0) - tip_perp * 6.0,
		])
		threat_overlay.draw_colored_polygon(tri, Color(1.0, 0.78, 0.24, 0.78 * pulse * prox_w))

	# 2. Vivid Crimson Incoming Damage Directional Arcs
	for h_entry: Dictionary in _hit_indicators:
		var h_pos: Vector3 = h_entry["world_pos"]
		var alpha := clampf(float(h_entry["timer"]) / float(h_entry["max_t"]), 0.0, 1.0) * float(h_entry["intensity"])
		var hdx := h_pos.x - p_pos.x
		var hdz := h_pos.z - p_pos.z
		var h_rel := wrapf(atan2(hdx, -hdz) - cam_bearing, -PI, PI)
		var h_ang := -PI * 0.5 + h_rel
		var r_hit := 132.0
		threat_overlay.draw_arc(center, r_hit, h_ang - 0.36, h_ang + 0.36, 22, Color(0.95, 0.14, 0.14, alpha * 0.38), 14.0, true)
		threat_overlay.draw_arc(center, r_hit, h_ang - 0.30, h_ang + 0.30, 20, Color(1.0, 0.28, 0.22, alpha * 0.92), 6.0, true)

# ==============================================================================
# TOP-SCREEN EXPLORER COMPASS BAR (CARDINALS + HOMESTEAD / TAME / WAYPOINT PIPS)
# ==============================================================================
func _refresh_compass_and_aggro_targets() -> void:
	_aggro_threat_positions.clear()
	_compass_markers.clear()
	if not is_instance_valid(survivor_ref) or not is_instance_valid(world_ref):
		return
	var p_pos := survivor_ref.global_position

	# 1. Custom Waypoint Beacon & Lost Expedition Death-Packs
	for dp in get_tree().get_nodes_in_group("death_packs"):
		if dp is Node3D:
			var dpn := dp as Node3D
			var dp_d := Vector2(dpn.global_position.x - p_pos.x, dpn.global_position.z - p_pos.z).length()
			_compass_markers.append({
				"x": dpn.global_position.x, "z": dpn.global_position.z, "col": Color("#ffe254"),
				"tag": "🎒 %.0fm" % dp_d, "prio": 3
			})
	if world_ref.has_custom_waypoint:
		var wp := world_ref.custom_waypoint
		var wp_d := Vector2(wp.x - p_pos.x, wp.y - p_pos.z).length()
		_compass_markers.append({
			"x": wp.x, "z": wp.y, "col": Color("#ffd859"),
			"tag": "📍 %.0fm" % wp_d, "prio": 3
		})

	# 1b. Active Bound Homestead Cabin Bed Respawn Beacon
	var bed_resp := world_ref.get_active_respawn_position()
	if bool(bed_resp.get("has_bed", false)):
		var b_pt: Vector3 = bed_resp["pos"]
		_compass_markers.append({
			"x": b_pt.x, "z": b_pt.z, "col": Color("#ff8ab8"),
			"tag": "🛏", "prio": 2
		})

	# 2. Nearest Homestead Structure / Gene Crucible
	var best_base_d := 999999.0
	var base_pt := Vector2.ZERO
	var has_base := false
	var is_cruc := false
	for st in get_tree().get_nodes_in_group("structures"):
		if not (st is Node3D): continue
		var sid := str(st.get_meta("struct_id", ""))
		if sid == "explorer_chest" or sid.is_empty(): continue
		var sn := st as Node3D
		var d2 := Vector2(sn.global_position.x - p_pos.x, sn.global_position.z - p_pos.z).length()
		if sid == "gene_crucible" or (not is_cruc and d2 < best_base_d):
			if sid == "gene_crucible" and (not is_cruc or d2 < best_base_d):
				is_cruc = true
				best_base_d = d2
				base_pt = Vector2(sn.global_position.x, sn.global_position.z)
				has_base = true
			elif not is_cruc:
				best_base_d = d2
				base_pt = Vector2(sn.global_position.x, sn.global_position.z)
				has_base = true
	if has_base:
		_compass_markers.append({
			"x": base_pt.x, "z": base_pt.y,
			"col": Color("#54f0ff") if is_cruc else Color("#f5b971"),
			"tag": "🧬" if is_cruc else "🏠", "prio": 2
		})

	# 3. Scan Creatures: Wild Aggro Threats, Unconscious Tames & Tamed Dinosaurs!
	var tame_pips := 0
	for n in get_tree().get_nodes_in_group("creatures"):
		if not (n is CreatureActor): continue
		var c := n as CreatureActor
		if c.is_dead: continue
		if not c.is_tamed:
			if c.is_unconscious:
				_compass_markers.append({
					"x": c.global_position.x, "z": c.global_position.z,
					"col": Color("#d48cff"), "tag": "💤", "prio": 3
				})
			elif c.aggro_target == survivor_ref and c.global_position.distance_squared_to(p_pos) < 961.0:
				_aggro_threat_positions.append(c.global_position)
		elif c != survivor_ref.mounted_dino and tame_pips < 4:
			tame_pips += 1
			_compass_markers.append({
				"x": c.global_position.x, "z": c.global_position.z,
				"col": Color("#63f5a6"), "tag": "▲", "prio": 1
			})

	if compass_bar.visible:
		compass_bar.queue_redraw()
	if not _aggro_threat_positions.is_empty():
		threat_overlay.queue_redraw()

func _bearing_cardinal(rad: float) -> String:
	var deg := fposmod(rad_to_deg(rad), 360.0)
	var dirs := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	return str(dirs[int(round(deg / 45.0)) % 8])

func _on_draw_compass_bar() -> void:
	if not is_instance_valid(survivor_ref):
		return
	var sz := compass_bar.size
	if sz.x < 40.0:
		return
	var font := ThemeDB.fallback_font
	var rect := Rect2(Vector2.ZERO, sz)
	compass_bar.draw_rect(rect, Color(0.05, 0.08, 0.10, 0.84), true)
	compass_bar.draw_rect(rect, Color(0.36, 0.64, 0.58, 0.86), false, 1.5)

	var cam_fwd := -survivor_ref.camera.global_transform.basis.z
	var heading := atan2(cam_fwd.x, -cam_fwd.z)
	var half_w := sz.x * 0.5 - 16.0
	var fov_half := deg_to_rad(68.0)

	# Degree ticks & Cardinal / Intercardinal Labels
	var cardinals := {
		0: "N", 45: "NE", 90: "E", 135: "SE",
		180: "S", 225: "SW", 270: "W", 315: "NW"
	}
	for deg_step in range(0, 360, 15):
		var a := deg_to_rad(float(deg_step))
		var diff := wrapf(a - heading, -PI, PI)
		if absf(diff) > fov_half:
			continue
		var px := sz.x * 0.5 + (diff / fov_half) * half_w
		var is_card := cardinals.has(deg_step)
		var is_major := (deg_step % 90 == 0)
		compass_bar.draw_line(Vector2(px, 3.0), Vector2(px, 10.0 if is_card else 7.0),
			Color(0.88, 0.94, 0.90, 0.78) if is_card else Color(0.52, 0.66, 0.62, 0.48), 1.4 if is_major else 1.0)
		if is_card:
			var lbl_s: String = str(cardinals[deg_step])
			var f_sz := 13 if is_major else 11
			var col_c := Color("#ff8a75") if deg_step == 0 else (Color("#ffe6a3") if is_major else Color("#b6d1c8"))
			var tw := font.get_string_size(lbl_s, HORIZONTAL_ALIGNMENT_LEFT, -1, f_sz).x
			compass_bar.draw_string(font, Vector2(px - tw * 0.5, 24.0), lbl_s, HORIZONTAL_ALIGNMENT_LEFT, -1, f_sz, col_c)

	# Center Heading Caret
	var cx := sz.x * 0.5
	compass_bar.draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 4.5, 1.0), Vector2(cx + 4.5, 1.0), Vector2(cx, 6.5)
	]), Color("#ffe082"))

	# Live World Pips (Waypoint, Homestead/Crucible, Unconscious Dinosaurs, Tames)
	var p_pos := survivor_ref.global_position
	for mk: Dictionary in _compass_markers:
		var mx := float(mk["x"])
		var mz := float(mk["z"])
		var m_ang := atan2(mx - p_pos.x, -(mz - p_pos.z))
		var m_diff := wrapf(m_ang - heading, -PI, PI)
		var clamped := clampf(m_diff / fov_half, -1.0, 1.0)
		var m_px := cx + clamped * half_w
		var m_col: Color = mk["col"]
		var m_tag := str(mk["tag"])
		var alpha_m := 1.0 if absf(m_diff) <= fov_half else 0.55
		var draw_c := Color(m_col.r, m_col.g, m_col.b, alpha_m)
		compass_bar.draw_circle(Vector2(m_px, 26.0), 3.4, draw_c)
		if int(mk["prio"]) >= 2 and absf(m_diff) <= fov_half * 1.05:
			var tag_w := font.get_string_size(m_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			compass_bar.draw_string(font, Vector2(clampf(m_px - tag_w * 0.5, 6.0, sz.x - tag_w - 6.0), 13.0),
				m_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, draw_c)

# ==============================================================================
# INTERACTIVE [M] EXPLORER TOPOGRAPHIC WORLD MAP, FOG-OF-WAR & TAME TRACKER
# ==============================================================================
func build_map_modal() -> void:
	map_modal.set_anchors_preset(Control.PRESET_CENTER)
	map_modal.offset_left = -545; map_modal.offset_right = 545
	map_modal.offset_top = -335; map_modal.offset_bottom = 335
	map_modal.add_theme_stylebox_override("panel", make_card_style(Color(0.05, 0.07, 0.09, 0.97), Color(0.42, 0.76, 0.66, 0.96), 14, 10))
	map_modal.hide()
	add_child(map_modal)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	map_modal.add_child(outer)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	var title := Label.new()
	title.text = "🗺  PRIMEVAL ISLAND EXPLORER MAP  —  BIOMES, FOG OF WAR, TAMES & WAYPOINTS"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#9ef5ce"))
	hdr.add_child(title)

	map_clear_wp_btn.text = "✕ Clear Waypoint [RMB]"
	map_clear_wp_btn.custom_minimum_size = Vector2(185, 34)
	map_clear_wp_btn.pressed.connect(func():
		if is_instance_valid(world_ref):
			world_ref.has_custom_waypoint = false
			SoundFX.play_2d("ui_click", -6.0, 0.92)
			_refresh_compass_and_aggro_targets()
			populate_map_sidebar()
			map_canvas.queue_redraw()
	)
	hdr.add_child(map_clear_wp_btn)

	var close_b := Button.new()
	close_b.text = "✕ Close [M / Esc]"
	close_b.custom_minimum_size = Vector2(145, 34)
	close_b.pressed.connect(close_all_modals)
	hdr.add_child(close_b)
	outer.add_child(hdr)

	var body_hb := HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 16)
	outer.add_child(body_hb)

	# Left: Interactive 565x565 Topographic Map Canvas (LMB places Waypoint, RMB clears!)
	var map_frame := PanelContainer.new()
	map_frame.add_theme_stylebox_override("panel", make_card_style(Color(0.03, 0.05, 0.06, 0.98), Color(0.55, 0.72, 0.64, 0.90), 4, 8))
	map_canvas.name = "ExplorerMapCanvas"
	map_canvas.custom_minimum_size = Vector2(565, 565)
	map_canvas.draw.connect(_on_draw_map_canvas)
	map_canvas.gui_input.connect(_on_map_canvas_gui_input)
	map_frame.add_child(map_canvas)
	body_hb.add_child(map_frame)

	# Right: Telemetry, Map Legend & Scrollable Tamed/Unconscious Dinosaur Tracker
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	body_hb.add_child(right_col)

	var stats_card := PanelContainer.new()
	stats_card.add_theme_stylebox_override("panel", make_card_style(Color(0.07, 0.10, 0.12, 0.95), Color(0.32, 0.56, 0.58, 0.85), 10, 8))
	map_header_stats.bbcode_enabled = true
	map_header_stats.fit_content = true
	map_header_stats.scroll_active = false
	stats_card.add_child(map_header_stats)
	right_col.add_child(stats_card)

	var legend_card := PanelContainer.new()
	legend_card.add_theme_stylebox_override("panel", make_card_style(Color(0.06, 0.09, 0.11, 0.92), Color(0.28, 0.44, 0.42, 0.80), 8, 7))
	var leg_lbl := RichTextLabel.new()
	leg_lbl.bbcode_enabled = true
	leg_lbl.fit_content = true
	leg_lbl.scroll_active = false
	leg_lbl.text = "[b][color=#ffe08c]MAP LEGEND & CONTROLS[/color][/b]  •  [color=#b9d6cc]Left-Click Map: Set Waypoint  |  Right-Click: Clear[/color]\n" + \
		"[color=#ffffff]➤ You[/color]   [color=#ffd859]📍 Waypoint[/color]   [color=#ff8ab8]🛏 Respawn Bed[/color]   [color=#f5b971]🏠 Base[/color]   [color=#54f0ff]🧬 Crucible[/color]   [color=#63f5a6]● Tame[/color]   [color=#7ef7e6]🥚 Wild Nest[/color]   [color=#ffe28a]📜 Relic[/color]"
	legend_card.add_child(leg_lbl)
	right_col.add_child(legend_card)

	var ros_hdr := Label.new()
	ros_hdr.text = "TAMED PACK & UNCONSCIOUS DINOSAUR TRACKER (Click '📍 Track' to Beacon on Compass)"
	ros_hdr.add_theme_font_size_override("font_size", 12)
	ros_hdr.add_theme_color_override("font_color", Color("#9ef5c8"))
	right_col.add_child(ros_hdr)

	var ros_scroll := ScrollContainer.new()
	ros_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_roster_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_roster_box.add_theme_constant_override("separation", 6)
	ros_scroll.add_child(map_roster_box)
	right_col.add_child(ros_scroll)

func _ensure_base_topographic_map() -> void:
	if _base_map_img != null or not is_instance_valid(world_ref):
		return
	_base_map_img = Image.create(MAP_IMG_RES, MAP_IMG_RES, false, Image.FORMAT_RGBA8)
	var span := ValleyWorld.HALF_SIZE * 2.0
	var step := span / float(MAP_IMG_RES)

	for py in range(MAP_IMG_RES):
		var wz := -ValleyWorld.HALF_SIZE + (float(py) + 0.5) * step
		for px in range(MAP_IMG_RES):
			var wx := -ValleyWorld.HALF_SIZE + (float(px) + 0.5) * step
			var h := world_ref.elevation(wx, wz)
			var hx := world_ref.elevation(wx + 3.5, wz)
			var hz := world_ref.elevation(wx, wz + 3.5)
			var col := Color("#4f7d4c")

			if world_ref.is_in_lava_hazard(wx, wz, 0.25):
				col = Color("#ff5b1c").lerp(Color("#ffc23d"), clampf((h - 10.0) * 0.04, 0.0, 0.65))
			elif Vector2(wx - ValleyWorld.FROZEN_TARN_CENTER.x, wz - ValleyWorld.FROZEN_TARN_CENTER.y).length() < 16.8:
				col = Color("#9ee0f5")
			elif h < ValleyWorld.WATER_Y or world_ref.is_in_upper_river_or_spillway(wx, wz, -0.35):
				var depth := clampf((ValleyWorld.WATER_Y - h) / 7.2, 0.0, 1.0)
				if world_ref.is_in_upper_river_or_spillway(wx, wz, -0.35) and h > 10.0:
					col = Color("#34b6cf")
				else:
					col = Color("#3ec9d6").lerp(Color("#124e6e"), depth)
			else:
				var bw := world_ref.biome_weights_at(wx, wz, h)
				var w_snow := world_ref.snow_weight_at(wx, wz, h)
				# Lush meadow base -> Redwood duff -> Tropical beach sand -> Spore cyan-moss -> Volcanic ash -> Alpine snow!
				col = Color("#54854d").lerp(Color("#6b8f54"), clampf((h - 2.0) / 16.0, 0.0, 1.0))
				col = col.lerp(Color("#3a5938"), bw.r * 0.86)
				col = col.lerp(Color("#d9c896"), bw.a * clampf(1.2 - (h - ValleyWorld.WATER_Y) * 0.24, 0.25, 0.92))
				col = col.lerp(Color("#276e7a"), bw.b * 0.82)
				col = col.lerp(Color("#3e3938"), bw.g * 0.90)
				if Vector2(wx - ValleyWorld.GEOTHERMAL_CENTER.x, wz - ValleyWorld.GEOTHERMAL_CENTER.y).length() < 34.0:
					var geo_t := 1.0 - Vector2(wx - ValleyWorld.GEOTHERMAL_CENTER.x, wz - ValleyWorld.GEOTHERMAL_CENTER.y).length() / 34.0
					col = col.lerp(Color("#6cd4c6"), geo_t * 0.55)
				var cliff_t := clampf((Vector2(hx - h, hz - h).length() - 0.9) * 0.45, 0.0, 0.75)
				col = col.lerp(Color("#6e6c66"), cliff_t)
				col = col.lerp(Color("#e8f2f8"), w_snow * 0.92)

				# Worn explorer trails
				var tr_w := world_ref.trail_weight_at(wx, wz)
				if tr_w > 0.35:
					col = col.lerp(Color("#b59f79"), (tr_w - 0.35) * 0.72)

				# Directional NW sun hillshade + subtle 8m topographic contour lines
				var shade := clampf(1.0 + ((h - hx) * 0.085 + (h - hz) * 0.085), 0.70, 1.26)
				col = Color(clampf(col.r * shade, 0.0, 1.0), clampf(col.g * shade, 0.0, 1.0), clampf(col.b * shade, 0.0, 1.0), 1.0)
				if absf(fposmod(h, 8.0) - 4.0) > 3.72:
					col = col.darkened(0.11)

			_base_map_img.set_pixel(px, py, col)

func _sample_fog_bilinear(u: float, v: float) -> float:
	if not is_instance_valid(world_ref):
		return 1.0
	var fres := float(ValleyWorld.FOG_GRID_RES)
	var gx_f := clampf(u * fres - 0.5, 0.0, fres - 1.0)
	var gz_f := clampf(v * fres - 0.5, 0.0, fres - 1.0)
	var x0 := int(floor(gx_f))
	var z0 := int(floor(gz_f))
	var x1 := mini(x0 + 1, ValleyWorld.FOG_GRID_RES - 1)
	var z1 := mini(z0 + 1, ValleyWorld.FOG_GRID_RES - 1)
	var tx := gx_f - float(x0)
	var tz := gz_f - float(z0)
	var f00 := 1.0 if world_ref.is_fog_cell_explored(x0, z0) else 0.0
	var f10 := 1.0 if world_ref.is_fog_cell_explored(x1, z0) else 0.0
	var f01 := 1.0 if world_ref.is_fog_cell_explored(x0, z1) else 0.0
	var f11 := 1.0 if world_ref.is_fog_cell_explored(x1, z1) else 0.0
	return lerpf(lerpf(f00, f10, tx), lerpf(f01, f11, tx), tz)

func _refresh_map_fog_texture() -> void:
	if not is_instance_valid(world_ref):
		return
	_ensure_base_topographic_map()
	if _base_map_img == null:
		return
	if _map_tex != null and not world_ref.map_fog_dirty:
		return
	if _composited_map_img == null:
		_composited_map_img = Image.create(MAP_IMG_RES, MAP_IMG_RES, false, Image.FORMAT_RGBA8)

	var fog_tint := Color(0.08, 0.11, 0.13, 1.0)
	for py in range(MAP_IMG_RES):
		var v := (float(py) + 0.5) / float(MAP_IMG_RES)
		for px in range(MAP_IMG_RES):
			var u := (float(px) + 0.5) / float(MAP_IMG_RES)
			var base_c := _base_map_img.get_pixel(px, py)
			var vis := _sample_fog_bilinear(u, v)
			# Unexplored regions keep a faint 18% cartographic silhouette beneath dark explorer mist!
			var shrouded := fog_tint.lerp(base_c.darkened(0.45), 0.18)
			_composited_map_img.set_pixel(px, py, shrouded.lerp(base_c, vis))

	if _map_tex == null:
		_map_tex = ImageTexture.create_from_image(_composited_map_img)
	else:
		_map_tex.update(_composited_map_img)
	world_ref.map_fog_dirty = false

func _world_to_map_px(wx: float, wz: float, canvas_sz: Vector2) -> Vector2:
	var u := clampf((wx + ValleyWorld.HALF_SIZE) / (ValleyWorld.HALF_SIZE * 2.0), 0.0, 1.0)
	var v := clampf((wz + ValleyWorld.HALF_SIZE) / (ValleyWorld.HALF_SIZE * 2.0), 0.0, 1.0)
	return Vector2(u * canvas_sz.x, v * canvas_sz.y)

func _map_px_to_world(mpos: Vector2, canvas_sz: Vector2) -> Vector2:
	var u := clampf(mpos.x / maxf(1.0, canvas_sz.x), 0.0, 1.0)
	var v := clampf(mpos.y / maxf(1.0, canvas_sz.y), 0.0, 1.0)
	return Vector2(
		-ValleyWorld.HALF_SIZE + u * (ValleyWorld.HALF_SIZE * 2.0),
		-ValleyWorld.HALF_SIZE + v * (ValleyWorld.HALF_SIZE * 2.0)
	)

func _on_map_canvas_gui_input(event: InputEvent) -> void:
	if not is_instance_valid(world_ref):
		return
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			world_ref.custom_waypoint = _map_px_to_world(mb.position, map_canvas.size)
			world_ref.has_custom_waypoint = true
			SoundFX.play_2d("ui_click", -5.5, 1.15)
			_refresh_compass_and_aggro_targets()
			populate_map_sidebar()
			map_canvas.queue_redraw()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			world_ref.has_custom_waypoint = false
			SoundFX.play_2d("ui_click", -6.5, 0.90)
			_refresh_compass_and_aggro_targets()
			populate_map_sidebar()
			map_canvas.queue_redraw()

func _on_draw_map_canvas() -> void:
	var sz := map_canvas.size
	if sz.x < 40.0 or not is_instance_valid(world_ref):
		return
	_refresh_map_fog_texture()
	if _map_tex != null:
		map_canvas.draw_texture_rect(_map_tex, Rect2(Vector2.ZERO, sz), false)

	var font := ThemeDB.fallback_font
	# Subtle Cartographic Grid & Cardinal Edge Markers
	var grid_col := Color(0.85, 0.95, 0.92, 0.11)
	for g_i in range(1, 8):
		var t := float(g_i) / 8.0
		map_canvas.draw_line(Vector2(sz.x * t, 0), Vector2(sz.x * t, sz.y), grid_col, 1.0)
		map_canvas.draw_line(Vector2(0, sz.y * t), Vector2(sz.x, sz.y * t), grid_col, 1.0)

	map_canvas.draw_string(font, Vector2(sz.x * 0.5 - 5.0, 16.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ff8a75"))
	map_canvas.draw_string(font, Vector2(sz.x * 0.5 - 4.0, sz.y - 6.0), "S", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#cfe3dc"))
	map_canvas.draw_string(font, Vector2(6.0, sz.y * 0.5 + 4.0), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#cfe3dc"))
	map_canvas.draw_string(font, Vector2(sz.x - 16.0, sz.y * 0.5 + 4.0), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#cfe3dc"))

	# Explored Landmark Labels
	var landmarks := [
		{"n": "Mount Ignis", "p": ValleyWorld.VOLCANO_CENTER, "c": Color("#ffb182")},
		{"n": "Sanctuary", "p": Vector2(0.0, 26.0), "c": Color("#c8f7d6")},
		{"n": "Crystal Falls", "p": Vector2(92.0, -10.0), "c": Color("#8ceeff")},
		{"n": "Redwood Cathedral", "p": Vector2(-152.0, 18.0), "c": Color("#a9e8a2")},
		{"n": "Amber Megaliths", "p": ValleyWorld.AMBER_RING_CENTER, "c": Color("#ffd98a")},
		{"n": "Titan Boneyard", "p": ValleyWorld.BONEYARD_CENTER, "c": Color("#e0d2bc")},
		{"n": "Geothermal Terraces", "p": ValleyWorld.GEOTHERMAL_CENTER, "c": Color("#90f2e2")},
		{"n": "Spore Cenote", "p": ValleyWorld.CENOTE_CENTER, "c": Color("#6bf2ff")},
		{"n": "Coral Atolls", "p": ValleyWorld.ATOLL_WEST_CENTER, "c": Color("#fff0b5")},
		{"n": "Frostpeak", "p": ValleyWorld.FROSTPEAK_CENTER, "c": Color("#e4f4ff")},
		{"n": "Ice Archway", "p": ValleyWorld.ICE_ARCH_CENTER, "c": Color("#bfeaff")},
	]
	for lm: Dictionary in landmarks:
		var wpt: Vector2 = lm["p"]
		var u_l := (wpt.x + ValleyWorld.HALF_SIZE) / (ValleyWorld.HALF_SIZE * 2.0)
		var v_l := (wpt.y + ValleyWorld.HALF_SIZE) / (ValleyWorld.HALF_SIZE * 2.0)
		if _sample_fog_bilinear(u_l, v_l) > 0.35:
			var mp := _world_to_map_px(wpt.x, wpt.y, sz)
			var ltxt := str(lm["n"])
			var lw := font.get_string_size(ltxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			map_canvas.draw_string(font, Vector2(mp.x - lw * 0.5 + 1.0, mp.y - 5.0), ltxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0, 0, 0, 0.85))
			map_canvas.draw_string(font, Vector2(mp.x - lw * 0.5, mp.y - 6.0), ltxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, lm["c"] as Color)

	# 1. Discovered Explorer Relic Sites
	for chest in get_tree().get_nodes_in_group("explorer_caches"):
		if not (chest is Node3D): continue
		var rid := str(chest.get_meta("relic_id", ""))
		if world_ref.discovered_relics.has(rid):
			var cn := chest as Node3D
			var rp := _world_to_map_px(cn.global_position.x, cn.global_position.z, sz)
			map_canvas.draw_circle(rp, 5.0, Color(0.12, 0.09, 0.03, 0.92))
			map_canvas.draw_circle(rp, 3.6, Color("#ffe282"))

	# 1b. Guarded Wild Egg Nests (visible in explored Fog-of-War!)
	for wn in get_tree().get_nodes_in_group("wild_egg_nests"):
		if not (wn is Node3D): continue
		var wn3 := wn as Node3D
		var u_n := (wn3.global_position.x + ValleyWorld.HALF_SIZE) / (ValleyWorld.HALF_SIZE * 2.0)
		var v_n := (wn3.global_position.z + ValleyWorld.HALF_SIZE) / (ValleyWorld.HALF_SIZE * 2.0)
		if _sample_fog_bilinear(u_n, v_n) > 0.38:
			var np_px := _world_to_map_px(wn3.global_position.x, wn3.global_position.z, sz)
			var has_e := bool(wn3.get_meta("has_egg", true))
			map_canvas.draw_circle(np_px, 5.2, Color(0.05, 0.14, 0.14, 0.92))
			map_canvas.draw_circle(np_px, 3.6, Color("#5ef7e4") if has_e else Color("#6e7d7a"))

	# 2. Homestead Structures, Active Cabin Bed & Tier-3 Gene Crucible
	var drawn_bases: Array[Vector2] = []
	for st in get_tree().get_nodes_in_group("structures"):
		if not (st is Node3D): continue
		var sid := str(st.get_meta("struct_id", ""))
		if sid == "explorer_chest" or sid.is_empty(): continue
		var sn := st as Node3D
		var sp_px := _world_to_map_px(sn.global_position.x, sn.global_position.z, sz)
		if sid == "gene_crucible":
			map_canvas.draw_circle(sp_px, 6.8, Color(0.04, 0.14, 0.18, 0.95))
			map_canvas.draw_circle(sp_px, 4.8, Color("#4ef2ff"))
		elif sid == "cabin_bed" and bool(sn.get_meta("is_active_bed", false)):
			map_canvas.draw_circle(sp_px, 6.6, Color(0.18, 0.05, 0.11, 0.95))
			map_canvas.draw_circle(sp_px, 4.6, Color("#ff8ab8"))
		else:
			var clustered := false
			for prev_b: Vector2 in drawn_bases:
				if prev_b.distance_to(sp_px) < 12.0:
					clustered = true
					break
			if not clustered:
				drawn_bases.append(sp_px)
				map_canvas.draw_rect(Rect2(sp_px - Vector2(4.5, 4.5), Vector2(9.0, 9.0)), Color(0.12, 0.08, 0.04, 0.95), true)
				map_canvas.draw_rect(Rect2(sp_px - Vector2(3.2, 3.2), Vector2(6.4, 6.4)), Color("#f5b971"), true)

	# 3. Unconscious Wild Dinosaurs (Pulsing Violet Taming Beacons) & Tamed Dinosaurs (Emerald Pins)
	var pulse_r := 5.2 + sin(float(Time.get_ticks_msec()) * 0.008) * 1.6
	for n in get_tree().get_nodes_in_group("creatures"):
		if not (n is CreatureActor): continue
		var c := n as CreatureActor
		if c.is_dead: continue
		if not c.is_tamed and c.is_unconscious:
			var up := _world_to_map_px(c.global_position.x, c.global_position.z, sz)
			map_canvas.draw_arc(up, pulse_r + 2.5, 0.0, TAU, 20, Color(0.84, 0.55, 1.0, 0.72), 2.0)
			map_canvas.draw_circle(up, 4.2, Color("#d48cff"))
		elif c.is_tamed and (not is_instance_valid(survivor_ref) or c != survivor_ref.mounted_dino):
			var tp := _world_to_map_px(c.global_position.x, c.global_position.z, sz)
			map_canvas.draw_circle(tp, 5.4, Color(0.04, 0.15, 0.09, 0.95))
			map_canvas.draw_circle(tp, 3.8, Color("#5ef5a3"))
			var nm := str(c.dna.get("nickname", "Tame"))
			map_canvas.draw_string(font, tp + Vector2(6.0, 4.0), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#b8ffd8"))

	# 4. Lost Expedition Death-Packs & Custom Waypoint Beacon
	for dp_m in get_tree().get_nodes_in_group("death_packs"):
		if dp_m is Node3D:
			var dpm := dp_m as Node3D
			var dp_px := _world_to_map_px(dpm.global_position.x, dpm.global_position.z, sz)
			map_canvas.draw_arc(dp_px, pulse_r + 3.5, 0.0, TAU, 22, Color(1.0, 0.88, 0.28, 0.90), 2.2)
			map_canvas.draw_circle(dp_px, 4.6, Color("#ffe254"))
			map_canvas.draw_string(font, dp_px + Vector2(6.0, 4.0), "Lost Pack", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#fff2a6"))

	if world_ref.has_custom_waypoint:
		var wp_px := _world_to_map_px(world_ref.custom_waypoint.x, world_ref.custom_waypoint.y, sz)
		map_canvas.draw_arc(wp_px, pulse_r + 4.0, 0.0, TAU, 24, Color(1.0, 0.85, 0.32, 0.86), 2.2)
		map_canvas.draw_line(wp_px - Vector2(9, 0), wp_px + Vector2(9, 0), Color("#ffd859"), 1.8)
		map_canvas.draw_line(wp_px - Vector2(0, 9), wp_px + Vector2(0, 9), Color("#ffd859"), 1.8)
		map_canvas.draw_circle(wp_px, 3.6, Color("#fff3b0"))

	# 5. Live Survivor Directional Arrow (Topmost!)
	if is_instance_valid(survivor_ref):
		var pp := _world_to_map_px(survivor_ref.global_position.x, survivor_ref.global_position.z, sz)
		var cf := -survivor_ref.camera.global_transform.basis.z
		var dir2 := Vector2(cf.x, cf.z)
		if dir2.length_squared() < 0.001:
			dir2 = Vector2(0.0, -1.0)
		else:
			dir2 = dir2.normalized()
		var side2 := Vector2(-dir2.y, dir2.x)
		var arrow_out := PackedVector2Array([
			pp + dir2 * 10.5,
			pp - dir2 * 6.5 + side2 * 6.5,
			pp - dir2 * 3.2,
			pp - dir2 * 6.5 - side2 * 6.5,
		])
		map_canvas.draw_colored_polygon(arrow_out, Color(0.05, 0.08, 0.10, 0.96))
		var arrow_in := PackedVector2Array([
			pp + dir2 * 8.5,
			pp - dir2 * 5.0 + side2 * 4.8,
			pp - dir2 * 2.2,
			pp - dir2 * 5.0 - side2 * 4.8,
		])
		map_canvas.draw_colored_polygon(arrow_in, Color("#ffffff"))

func populate_map_sidebar() -> void:
	if not is_instance_valid(world_ref) or not is_instance_valid(survivor_ref):
		return
	map_clear_wp_btn.disabled = not world_ref.has_custom_waypoint
	var total_cells := ValleyWorld.FOG_GRID_RES * ValleyWorld.FOG_GRID_RES
	var explored_cnt := world_ref.get_explored_fog_count()
	var pct := (float(explored_cnt) / float(maxi(1, total_cells))) * 100.0
	var p_pos := survivor_ref.global_position
	var b_name := str(world_ref.get_biome_at(p_pos).get("name", "Primeval Valley"))

	var wp_line := "[color=#8aa69e]Custom Waypoint: None (Left-Click anywhere on Map to place)[/color]"
	if world_ref.has_custom_waypoint:
		var wp := world_ref.custom_waypoint
		var d_wp := Vector2(wp.x - p_pos.x, wp.y - p_pos.z).length()
		var card_wp := _bearing_cardinal(atan2(wp.x - p_pos.x, -(wp.y - p_pos.z)))
		wp_line = "[color=#ffe07d][b]📍 Active Waypoint:[/b] (%.0f, %.0f)  •  %.0fm %s[/color]" % [wp.x, wp.y, d_wp, card_wp]

	map_header_stats.text = "[b][color=#a2f7ce]SURVIVOR TELEMETRY[/color][/b]  •  Coords: [color=#e8f7f0](%.0f, %.0f)[/color]  •  Elev: [color=#e8f7f0]%.1fm[/color]\n" % [
		p_pos.x, p_pos.z, p_pos.y
	] + "Region: [color=#8ee8d8]%s[/color]\n" % b_name + \
		"Island Mapped: [b][color=#ffe38c]%.1f%%[/color][/b]   •   Explorer Relics: [b][color=#ffd985]%d / %d[/color][/b]\n%s" % [
		pct, world_ref.discovered_relics.size(), ValleyWorld.TOTAL_RELIC_SITES, wp_line
	]

	clear_children(map_roster_box)
	var tracked_count := 0
	for n in get_tree().get_nodes_in_group("creatures"):
		if not (n is CreatureActor): continue
		var c := n as CreatureActor
		if c.is_dead or (not c.is_tamed and not c.is_unconscious):
			continue
		tracked_count += 1
		var row_card := PanelContainer.new()
		var is_ko_wild := (not c.is_tamed and c.is_unconscious)
		row_card.add_theme_stylebox_override("panel", make_card_style(
			Color(0.11, 0.08, 0.15, 0.92) if is_ko_wild else Color(0.07, 0.11, 0.11, 0.92),
			Color(0.76, 0.50, 0.96, 0.88) if is_ko_wild else Color(0.32, 0.72, 0.56, 0.85), 7, 6
		))
		var rhb := HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 8)
		row_card.add_child(rhb)

		var d_m := Vector2(c.global_position.x - p_pos.x, c.global_position.z - p_pos.z).length()
		var dir_s := _bearing_cardinal(atan2(c.global_position.x - p_pos.x, -(c.global_position.z - p_pos.z)))
		var rtxt := RichTextLabel.new()
		rtxt.bbcode_enabled = true
		rtxt.fit_content = true
		rtxt.scroll_active = false
		rtxt.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		if is_ko_wild:
			rtxt.text = "[b][color=#e2a8ff]💤 %s (Lv %d • Unconscious)[/color][/b]\n[color=#d8c8e8]Taming %.0f%%  •  Torpor %.0f/%.0f  •  %.0fm %s[/color]" % [
				str(c.dna.get("nickname", c.species_id)), int(c.dna.get("level", 1)),
				c.taming_progress, c.torpor, c.max_torp, d_m, dir_s
			]
		else:
			var st_badge := "RIDING" if (c == survivor_ref.mounted_dino) else c.stance.to_upper()
			rtxt.text = "[b][color=#8cf5bb]🟢 %s (Lv %d %s)[/color][/b]  [color=#ffe28a][%s][/color]\n[color=#bed6cc]HP %.0f/%.0f  •  (%.0f, %.0f)  •  %.0fm %s[/color]" % [
				str(c.dna.get("nickname", c.species_id)), int(c.dna.get("level", 1)),
				"♂" if str(c.dna.get("sex", "M")) == "M" else "♀", st_badge,
				c.health, c.max_hp, c.global_position.x, c.global_position.z, d_m, dir_s
			]
		rhb.add_child(rtxt)

		var dino_pos2 := Vector2(c.global_position.x, c.global_position.z)
		var track_b := Button.new()
		track_b.text = "📍 Track"
		track_b.custom_minimum_size = Vector2(78, 32)
		track_b.pressed.connect(func():
			world_ref.custom_waypoint = dino_pos2
			world_ref.has_custom_waypoint = true
			SoundFX.play_2d("ui_click", -5.5, 1.15)
			_refresh_compass_and_aggro_targets()
			populate_map_sidebar()
			map_canvas.queue_redraw()
		)
		rhb.add_child(track_b)
		map_roster_box.add_child(row_card)

	if tracked_count == 0:
		var empty_l := Label.new()
		empty_l.text = "No tamed or unconscious dinosaurs yet.\nKnock out a dinosaur with a Club or Tranq Arrows to track it automatically!"
		empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_l.add_theme_font_size_override("font_size", 12)
		empty_l.add_theme_color_override("font_color", Color("#8ca69d"))
		map_roster_box.add_child(empty_l)
