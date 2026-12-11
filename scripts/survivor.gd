extends CharacterBody3D
class_name Survivor

signal dino_inspect_requested(dino: CreatureActor)

const WALK_SPEED := 5.6
const SPRINT_SPEED := 8.8
const SWIM_SPEED := 5.4
const SWIM_SPRINT_SPEED := 8.0
const JUMP_VELOCITY := 8.4
const MOUSE_SENS := 0.0024
const WIELDED_GEAR_SCENE := preload("res://art/wielded_gear.glb")

var world_ref: ValleyWorld = null
var ui_open := false

var health := 100.0
var max_health := 100.0
var stamina := 100.0
var max_stamina := 100.0
var hunger := 100.0
var max_hunger := 100.0
var oxygen := 100.0
var max_oxygen := 100.0
var is_swimming := false
var is_underwater := false

var hotbar: Array[String] = ["", "", "", "", "", "", "", "cooked_meat"]
var active_slot := 0
var active_arrow_type := "tranq_arrow" # Toggled via [R]: "tranq_arrow" or "stone_arrow"

var yaw := 0.0
var pitch := -0.06
var action_cooldown := 0.0
var swing_anim := 0.0
var spyglass_zoom := false
var is_monocular_scoped := false
var scope_blend := 0.0
var monocular_fov := 22.0
var scanned_distance := 0.0
const SPEAR_STAB_DURATION := 0.40

# Mounted Dinosaur & Toggleable 1st / 3rd Person Camera State
var mounted_dino: CreatureActor = null
var third_person_mount := true
var mount_cam_dist := 5.5

# Snap-grid Homestead Building State
var build_yaw_steps := 0
var build_fine_yaw := 0.0
var build_preview_active := true
var ghost_preview: MeshInstance3D = null
var ghost_dir_marker: MeshInstance3D = null
var ghost_mat := StandardMaterial3D.new()
var _ghost_mesh_cache: Dictionary = {}
var _shown_ghost_id := ""
var _prompt_accum := 0.0

# HUD Inspection State
var prompt_text := ""
var scanned_creature: CreatureActor = null

var col_shape: CollisionShape3D
var head_pivot := Node3D.new()
var camera := Camera3D.new()
var fp_rig := Node3D.new()
var fp_arm_r := Node3D.new()
var fp_tool_holder := Node3D.new()
var active_gear_mesh: MeshInstance3D = null
var shown_tool_id := "__init__"
var wielded_meshes: Dictionary = {}
var torch_light: OmniLight3D = null

func setup_survivor(world: ValleyWorld) -> void:
	world_ref = world
	add_to_group("player")
	collision_layer = 4
	collision_mask = 5
	floor_max_angle = deg_to_rad(55.0)
	floor_snap_length = 0.35
	floor_constant_speed = true

	extract_wielded_gear_library()

	col_shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.80
	col_shape.shape = cap
	col_shape.position = Vector3(0, 0.90, 0)
	add_child(col_shape)

	head_pivot.position = Vector3(0, 1.62, 0)
	add_child(head_pivot)

	camera.fov = 75.0
	camera.near = 0.06
	camera.far = 640.0
	head_pivot.add_child(camera)
	camera.make_current()

	build_first_person_arms()
	build_ghost_preview()

	var spawn_pos := Vector3(0.0, world_ref.elevation(0.0, 26.0) + 0.25, 26.0)
	global_position = spawn_pos
	yaw = 0.0 # Facing north (-Z) across the Crystal River valley!

	GameState.inventory_changed.connect(_on_inventory_changed)
	GameState.player_stats_changed.connect(_sync_player_stats_from_gamestate)
	GameState.survivor_xp_earned.connect(_on_survivor_xp_earned)
	_sync_player_stats_from_gamestate()
	refresh_held_tool_visual()

func _sync_player_stats_from_gamestate() -> void:
	var new_max_hp := GameState.get_player_max_health()
	var new_max_stam := GameState.get_player_max_stamina()
	var hp_gain := new_max_hp - max_health
	var stam_gain := new_max_stam - max_stamina
	max_health = new_max_hp
	max_stamina = new_max_stam
	if hp_gain > 0.0:
		health = minf(max_health, health + hp_gain)
	else:
		health = minf(health, max_health)
	if stam_gain > 0.0:
		stamina = minf(max_stamina, stamina + stam_gain)
	else:
		stamina = minf(stamina, max_stamina)

func _on_survivor_xp_earned(amount: float) -> void:
	if amount <= 0.0:
		return
	var share := amount * 0.42
	if is_instance_valid(mounted_dino) and mounted_dino.is_tamed and not mounted_dino.is_dead:
		mounted_dino.grant_dino_xp(share)
	for node in get_tree().get_nodes_in_group("creatures"):
		if not (node is CreatureActor) or node == mounted_dino:
			continue
		var c := node as CreatureActor
		if c.is_tamed and not c.is_dead and c.global_position.distance_to(global_position) <= 28.0:
			c.grant_dino_xp(share * 0.75)

func extract_wielded_gear_library() -> void:
	wielded_meshes.clear()
	var inst := WIELDED_GEAR_SCENE.instantiate()
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh:
			wielded_meshes[mi.name] = mi.mesh.duplicate()
	inst.free()

func build_first_person_arms() -> void:
	camera.add_child(fp_rig)
	fp_arm_r.position = Vector3(0.28, -0.26, -0.38)
	fp_rig.add_child(fp_arm_r)

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color("#c48f6b")
	skin_mat.roughness = 0.72
	var wrap_mat := StandardMaterial3D.new()
	wrap_mat.albedo_color = Color("#4a3828")
	wrap_mat.roughness = 0.88

	# Muscular ARK-inspired survivor forearm + leather wrist bracer + fist
	var forearm := CapsuleMesh.new()
	forearm.radius = 0.058
	forearm.height = 0.36
	var arm_mi := MeshInstance3D.new()
	arm_mi.mesh = forearm
	arm_mi.position = Vector3(0.04, -0.06, 0.12)
	arm_mi.rotation_degrees = Vector3(68.0, -14.0, 10.0)
	arm_mi.material_override = skin_mat
	arm_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fp_arm_r.add_child(arm_mi)

	var bracer := CylinderMesh.new()
	bracer.top_radius = 0.060
	bracer.bottom_radius = 0.064
	bracer.height = 0.13
	var br_mi := MeshInstance3D.new()
	br_mi.mesh = bracer
	br_mi.position = Vector3(0.02, -0.03, 0.05)
	br_mi.rotation_degrees = Vector3(68.0, -14.0, 10.0)
	br_mi.material_override = wrap_mat
	br_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fp_arm_r.add_child(br_mi)

	var hand := SphereMesh.new()
	hand.radius = 0.054
	hand.height = 0.11
	var h_mi := MeshInstance3D.new()
	h_mi.mesh = hand
	h_mi.position = Vector3(0.0, 0.0, -0.05)
	h_mi.material_override = skin_mat
	h_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fp_arm_r.add_child(h_mi)

	fp_tool_holder.position = Vector3(0.0, 0.02, -0.07)
	fp_arm_r.add_child(fp_tool_holder)

func build_ghost_preview() -> void:
	ghost_preview = MeshInstance3D.new()
	ghost_mat.albedo_color = Color(0.22, 0.95, 0.58, 0.42)
	ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost_preview.material_override = ghost_mat
	ghost_dir_marker = MeshInstance3D.new()
	var arrow_m := PrismMesh.new()
	arrow_m.size = Vector3(0.46, 0.55, 0.14)
	ghost_dir_marker.mesh = arrow_m
	ghost_dir_marker.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	ghost_dir_marker.position = Vector3(0.0, 0.35, -0.95)
	var arrow_mat := StandardMaterial3D.new()
	arrow_mat.albedo_color = Color(0.98, 0.92, 0.36, 0.80)
	arrow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arrow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost_dir_marker.material_override = arrow_mat
	ghost_preview.add_child(ghost_dir_marker)
	ghost_preview.hide()
	if is_instance_valid(world_ref):
		world_ref.add_child(ghost_preview)

func current_item_id() -> String:
	var id := hotbar[active_slot]
	if not id.is_empty() and GameState.count_item(id) <= 0:
		return ""
	return id

func select_hotbar_slot(idx: int) -> void:
	active_slot = clampi(idx, 0, 7)
	build_preview_active = true
	spyglass_zoom = false
	is_monocular_scoped = false
	scope_blend = 0.0
	fp_tool_holder.visible = true
	refresh_held_tool_visual()

func assign_item_to_hotbar(item_id: String, slot_idx := -1) -> void:
	var existing := hotbar.find(item_id)
	if existing != -1 and slot_idx == -1:
		select_hotbar_slot(existing)
		return
	if slot_idx >= 0 and slot_idx < 8:
		hotbar[slot_idx] = item_id
		select_hotbar_slot(slot_idx)
		return
	for i in range(8):
		if hotbar[i].is_empty() or GameState.count_item(hotbar[i]) <= 0:
			hotbar[i] = item_id
			refresh_held_tool_visual()
			return
	hotbar[active_slot] = item_id
	refresh_held_tool_visual()

func _on_inventory_changed() -> void:
	# Clean depleted consumables/structures from hotbar & auto-slot newly crafted gear!
	for i in range(8):
		if not hotbar[i].is_empty() and GameState.count_item(hotbar[i]) <= 0:
			hotbar[i] = ""
	for item_id: String in GameState.inventory.keys():
		if int(GameState.inventory[item_id]) <= 0: continue
		if hotbar.has(item_id): continue
		var cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
		if cat in ["Tool", "Structure"] or item_id == "bola":
			for s_i in range(8):
				if hotbar[s_i].is_empty():
					hotbar[s_i] = item_id
					break
	refresh_held_tool_visual()

func refresh_held_tool_visual() -> void:
	var item_id := current_item_id()
	var cur_cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
	if cur_cat != "Structure":
		build_preview_active = true
	fp_tool_holder.visible = (cur_cat != "Structure" or build_preview_active)
	if item_id == shown_tool_id:
		return
	shown_tool_id = item_id
	torch_light = null
	active_gear_mesh = null
	for ch in fp_tool_holder.get_children():
		fp_tool_holder.remove_child(ch)
		ch.queue_free()
	if item_id.is_empty():
		return

	var cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
	var mesh_key := ""
	var m_pos := Vector3(0.0, -0.01, 0.01)
	var m_rot := Vector3(8.0, 5.0, 0.0)
	var m_scl := Vector3.ONE

	match item_id:
		"stone_pick":
			mesh_key = "Weapon_StonePick"
			m_pos = Vector3(0.0, -0.02, 0.02)
			m_rot = Vector3(8.0, 6.0, 0.0)
		"metal_pick":
			mesh_key = "Weapon_MetalPick"
			m_pos = Vector3(0.0, -0.02, 0.02)
			m_rot = Vector3(8.0, 6.0, 0.0)
		"stone_hatchet":
			mesh_key = "Weapon_StoneHatchet"
			m_pos = Vector3(0.0, -0.02, 0.02)
			m_rot = Vector3(8.0, 6.0, 0.0)
		"metal_hatchet":
			mesh_key = "Weapon_MetalHatchet"
			m_pos = Vector3(0.0, -0.02, 0.02)
			m_rot = Vector3(8.0, 6.0, 0.0)
		"spear":
			mesh_key = "Weapon_WoodSpear"
			# Held upright vertically in fist at rest; levels forward & thrusts when attacking!
			m_pos = Vector3(0.0, -0.20, 0.02)
			m_rot = Vector3(68.0, 4.0, -4.0)
			m_scl = Vector3.ONE * 0.92
		"metal_spear":
			mesh_key = "Weapon_MetalSpear"
			m_pos = Vector3(0.0, -0.30, 0.02)
			m_rot = Vector3(68.0, 4.0, -4.0)
			m_scl = Vector3.ONE * 0.86
		"bow":
			mesh_key = "Weapon_Bow"
			m_pos = Vector3(-0.07, 0.05, -0.09)
			m_rot = Vector3(4.0, 10.0, 0.0)
			m_scl = Vector3.ONE * 0.90
		"crossbow":
			mesh_key = "Weapon_Crossbow"
			m_pos = Vector3(-0.04, -0.01, -0.03)
			m_rot = Vector3(3.0, 5.0, 0.0)
		"longneck_rifle":
			mesh_key = "Weapon_LongneckRifle"
			m_pos = Vector3(-0.04, -0.02, -0.02)
			m_rot = Vector3(2.0, 4.0, 0.0)
		"wooden_club":
			mesh_key = "Weapon_WoodenClub"
			m_pos = Vector3(0.0, -0.02, 0.01)
			m_rot = Vector3(10.0, 6.0, 0.0)
		"torch":
			mesh_key = "Weapon_Torch"
			m_pos = Vector3(0.0, -0.02, 0.01)
			m_rot = Vector3(10.0, 4.0, 0.0)
		"spyglass":
			mesh_key = "Weapon_Spyglass"
			m_pos = Vector3(-0.02, 0.02, -0.03)
			m_rot = Vector3(3.0, 4.0, 0.0)
		"bola":
			mesh_key = "Weapon_Bola"
			m_pos = Vector3(0.0, 0.03, -0.03)
			m_rot = Vector3(8.0, 12.0, 0.0)
		_:
			if cat == "Structure":
				mesh_key = "Weapon_BuildMallet"
				m_pos = Vector3(0.0, -0.02, 0.01)
				m_rot = Vector3(10.0, 8.0, 0.0)

	if not mesh_key.is_empty() and wielded_meshes.has(mesh_key):
		var gmi := MeshInstance3D.new()
		gmi.name = mesh_key
		gmi.mesh = wielded_meshes[mesh_key]
		gmi.position = m_pos
		gmi.rotation_degrees = m_rot
		gmi.scale = m_scl
		gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fp_tool_holder.add_child(gmi)
		active_gear_mesh = gmi

	if item_id == "wild_chimera_egg":
		var egg_m := StandardMaterial3D.new()
		egg_m.albedo_color = Color("#f2ead5")
		egg_m.roughness = 0.30
		egg_m.emission_enabled = true
		egg_m.emission = Color("#2ef2e0")
		egg_m.emission_energy_multiplier = 0.85
		var esp := SphereMesh.new(); esp.radius = 0.095; esp.height = 0.23
		var emi := MeshInstance3D.new()
		emi.mesh = esp
		emi.position = Vector3(-0.02, 0.06, -0.06)
		emi.material_override = egg_m
		emi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fp_tool_holder.add_child(emi)

	if item_id == "torch":
		var flame_m := StandardMaterial3D.new()
		flame_m.albedo_color = Color(1.0, 0.62, 0.16, 0.86)
		flame_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		flame_m.emission_enabled = true
		flame_m.emission = Color("#ff7619")
		flame_m.emission_energy_multiplier = 3.1
		var fl := SphereMesh.new(); fl.radius = 0.052; fl.height = 0.15
		var fmi := MeshInstance3D.new()
		fmi.mesh = fl
		fmi.position = Vector3(0.02, 0.45, -0.15)
		fmi.material_override = flame_m
		fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fp_tool_holder.add_child(fmi)

		torch_light = OmniLight3D.new()
		torch_light.light_color = Color("#ffa64d")
		torch_light.light_energy = 1.72
		torch_light.omni_range = 15.0
		torch_light.position = Vector3(0.02, 0.48, -0.18)
		fp_tool_holder.add_child(torch_light)

func _unhandled_input(event: InputEvent) -> void:
	if ui_open:
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mm := event as InputEventMouseMotion
		var base_fov_s := float(GameState.user_settings.get("base_fov", 75.0))
		var sens_mult := (clampf(camera.fov / base_fov_s, 0.16, 1.0) if is_monocular_scoped else 1.0) * float(GameState.user_settings.get("mouse_sens", 1.0))
		var y_sign := -1.0 if bool(GameState.user_settings.get("invert_y", false)) else 1.0
		yaw -= mm.relative.x * MOUSE_SENS * sens_mult
		pitch = clampf(pitch - mm.relative.y * MOUSE_SENS * sens_mult * y_sign, -1.28, 1.22)

	elif event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and DisplayServer.get_name() != "headless":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if spyglass_zoom and current_item_id() == "spyglass":
				monocular_fov = clampf(monocular_fov - 3.5, 11.0, 36.0)
			elif is_instance_valid(mounted_dino) and third_person_mount:
				mount_cam_dist = clampf(mount_cam_dist - 0.65, 2.8, 22.0)
			elif rotate_held_structure(1, false):
				pass
			else:
				select_hotbar_slot((active_slot + 7) % 8)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if spyglass_zoom and current_item_id() == "spyglass":
				monocular_fov = clampf(monocular_fov + 3.5, 11.0, 36.0)
			elif is_instance_valid(mounted_dino) and third_person_mount:
				mount_cam_dist = clampf(mount_cam_dist + 0.65, 2.8, 22.0)
			elif rotate_held_structure(-1, false):
				pass
			else:
				select_hotbar_slot((active_slot + 1) % 8)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			handle_primary_use()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			handle_secondary_use(true)

	elif event is InputEventMouseButton and not event.pressed:
		var mb_up := event as InputEventMouseButton
		if mb_up.button_index == MOUSE_BUTTON_RIGHT:
			handle_secondary_use(false)

	elif event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode >= KEY_1 and ke.keycode <= KEY_8:
			select_hotbar_slot(int(ke.keycode - KEY_1))
		elif ke.keycode == KEY_E:
			handle_interact()
		elif ke.keycode == KEY_F:
			handle_inspect_companion()
		elif ke.keycode in [KEY_X, KEY_DELETE, KEY_BACKSPACE]:
			handle_demolish()
		elif ke.keycode == KEY_V or (ke.keycode == KEY_C and is_instance_valid(mounted_dino) and mounted_dino.species_id != "pteranodon"):
			toggle_mounted_camera_mode()
		elif ke.keycode == KEY_R:
			handle_reload_or_rotate()
		elif ke.keycode == KEY_Q:
			if not rotate_held_structure(1, true):
				build_yaw_steps = (build_yaw_steps + 1) % 4
				build_fine_yaw = float(build_yaw_steps) * (PI * 0.5)
		elif ke.keycode == KEY_T:
			issue_whistle("target_toggle")
		elif ke.keycode == KEY_J:
			issue_whistle("all_follow")
		elif ke.keycode == KEY_U:
			issue_whistle("all_stay")
		elif ke.keycode == KEY_G:
			issue_whistle("attack_target")
		elif ke.keycode in [KEY_SEMICOLON, KEY_P]:
			issue_whistle("all_passive")

func toggle_mounted_camera_mode() -> void:
	if not is_instance_valid(mounted_dino):
		GameState.toast_requested.emit("Mount a saddled dinosaur first to toggle 1st / 3rd-Person Riding Camera!")
		return
	third_person_mount = not third_person_mount
	GameState.toast_requested.emit("Mounted Camera: %s (Scroll Wheel zooms in 3rd-Person)" % (
		"3rd-Person Orbit View" if third_person_mount else "1st-Person Saddle View"
	))

func rotate_held_structure(step_dir: int, coarse := false) -> bool:
	if is_instance_valid(mounted_dino):
		return false
	var item_id := current_item_id()
	var cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
	if cat != "Structure":
		return false
	if not build_preview_active:
		if not coarse:
			return false
		build_preview_active = true
		fp_tool_holder.visible = true
	var is_grid_ortho := item_id in ["foundation", "roof", "ramp", "wall", "window_wall", "fence", "doorway"]
	if is_grid_ortho:
		build_yaw_steps = posmod(build_yaw_steps + step_dir, 4)
		build_fine_yaw = float(build_yaw_steps) * (PI * 0.5)
	else:
		var step_ang := (PI * 0.25) if coarse else (PI / 12.0) # 15 deg per scroll notch, 45 deg on Q/R!
		build_fine_yaw = fposmod(build_fine_yaw + float(step_dir) * step_ang, TAU)
		build_yaw_steps = posmod(int(round(build_fine_yaw / (PI * 0.5))), 4)
	SoundFX.play_2d("ui_click", -12.5, 1.24 if step_dir > 0 else 1.12)
	update_ghost_building_preview()
	return true

func handle_reload_or_rotate() -> void:
	var item_id := current_item_id()
	var cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
	if cat == "Structure":
		rotate_held_structure(1, true)
		return
	active_arrow_type = "stone_arrow" if active_arrow_type == "tranq_arrow" else "tranq_arrow"
	var aname: String = str(GameState.ITEM_INFO[active_arrow_type]["name"])
	GameState.toast_requested.emit("Selected Ammo: %s (%d in inventory)" % [aname, GameState.count_item(active_arrow_type)])

func handle_primary_use() -> void:
	if is_instance_valid(mounted_dino):
		mounted_dino.perform_primary_attack()
		return
	if action_cooldown > 0.0:
		return

	var item_id := current_item_id()
	var cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))

	# 1. Place Homestead / Tech Structure on snap-grid (only while build preview outline is active!)
	if cat == "Structure" and is_instance_valid(world_ref):
		if not build_preview_active:
			item_id = ""
			cat = ""
		else:
			var place_xform := compute_build_transform(item_id)
			if GameState.remove_item(item_id, 1):
				world_ref.place_structure(item_id, place_xform)
				GameState.grant_xp(12.0)
				action_cooldown = 0.28
				swing_anim = 0.30
				GameState.toast_requested.emit("Placed %s!" % str(GameState.ITEM_INFO[item_id]["name"]))
			return

	# 2. Consume Food item on hotbar!
	if cat == "Food":
		consume_food_item(item_id)
		return

	# 3. Throw Hunting Bola!
	if item_id == "bola":
		if GameState.remove_item("bola", 1):
			action_cooldown = 0.55
			swing_anim = 0.40
			SoundFX.play_2d("spear_thrust", -9.5, 0.88)
			fire_bola_projectile()
		return

	# 3b. Place Stolen Mutated Wild Dinosaur Egg on ground to incubate & hatch!
	if item_id == "wild_chimera_egg" and is_instance_valid(world_ref):
		var egg_hit := raycast_from_camera(6.0, 3)
		var egg_pos := global_position - global_transform.basis.z * 2.2
		if not egg_hit.is_empty():
			egg_pos = (egg_hit["position"] as Vector3) + Vector3(0.0, 0.05, 0.0)
		else:
			egg_pos.y = world_ref.elevation(egg_pos.x, egg_pos.z) + 0.05
		if GameState.remove_item("wild_chimera_egg", 1):
			var stolen_dna := GameState.pop_stolen_egg()
			world_ref.spawn_incubating_egg(stolen_dna, egg_pos, 18.0)
			action_cooldown = 0.35
			swing_anim = 0.30
			SoundFX.play_2d("pickup", -3.0, 0.95)
			GameState.toast_requested.emit("Placed Stolen %s Egg (Lv %d ★Mut×%d) to incubate! (18s — or press [E] on Egg to flash-hatch!)" % [
				str(stolen_dna.get("nickname", "Mutated Dino")), int(stolen_dna.get("level", 12)), int(stolen_dna.get("mutation_count", 1))
			])
		return

	# 4. Fire Wooden Bow or Iron Tranq Crossbow!
	if item_id in ["bow", "crossbow"]:
		var chosen_arrow := active_arrow_type
		if GameState.count_item(chosen_arrow) <= 0:
			var alt := "stone_arrow" if chosen_arrow == "tranq_arrow" else "tranq_arrow"
			if GameState.count_item(alt) > 0:
				chosen_arrow = alt
				active_arrow_type = alt
			else:
				GameState.toast_requested.emit("Out of Arrows! Craft Stone Arrows or Tranq Arrows [Tab]!")
				return
		GameState.remove_item(chosen_arrow, 1)
		action_cooldown = 0.78 if item_id == "crossbow" else 0.58
		swing_anim = 0.36
		SoundFX.play_2d("bow_twang", -8.5, 0.90 if item_id == "crossbow" else 1.02)
		fire_arrow_projectile(item_id == "crossbow", chosen_arrow)
		return

	# 4b. Fire Tier-3 Precision Longneck Rifle (Bio-Tranq Darts)!
	if item_id == "longneck_rifle":
		if not GameState.remove_item("tranq_dart", 1):
			GameState.toast_requested.emit("Out of Bio-Tranq Darts! Craft Bio-Tranq Darts in [Tab]!")
			return
		action_cooldown = 0.95
		swing_anim = 0.34
		SoundFX.play_2d("rifle_crack", -7.5, 1.0)
		fire_tranq_dart_projectile()
		return

	# 5. Melee Swing / Resource Gathering (Bare Hands, Torch, Club, Pick, Hatchet, Spear, Iron Pike)
	var is_spear_atk := item_id in ["spear", "metal_spear"]
	action_cooldown = 0.42 if is_spear_atk else 0.40
	swing_anim = SPEAR_STAB_DURATION if is_spear_atk else 0.36
	var reach := 4.8 if item_id == "metal_spear" else (4.4 if item_id == "spear" else 3.6)
	var hit := raycast_from_camera(reach, 7)
	if hit.is_empty():
		SoundFX.play_2d("spear_thrust", -10.5, 1.04 if is_spear_atk else 0.94)
		return
	var target := hit["collider"] as Node3D
	if not is_instance_valid(target):
		SoundFX.play_2d("spear_thrust", -10.5, 1.04 if is_spear_atk else 0.94)
		return
	if not (target is CreatureActor) and not target.is_in_group("resource_nodes"):
		SoundFX.play_2d("spear_thrust", -11.0, 1.02 if is_spear_atk else 0.92)

	if target is CreatureActor:
		var dino := target as CreatureActor
		if dino.is_dead:
			dino.harvest_yield(item_id)
		else:
			var dmg := 10.0
			var torp := 8.0
			if item_id == "metal_spear":
				dmg = 62.0; torp = 0.0
			elif item_id == "spear":
				dmg = 30.0; torp = 0.0
			elif item_id == "wooden_club":
				dmg = 8.0; torp = 28.0
			elif item_id == "torch":
				dmg = 14.0; torp = 6.0
			elif item_id == "metal_hatchet":
				dmg = 34.0; torp = 0.0
			elif item_id == "metal_pick":
				dmg = 26.0; torp = 0.0
			elif item_id in ["stone_pick", "stone_hatchet"]:
				dmg = 18.0; torp = 0.0
			dino.take_damage_and_torpor(dmg, torp, self)
	elif target.is_in_group("resource_nodes") and is_instance_valid(world_ref):
		world_ref.hit_resource_node(target, item_id)

func handle_secondary_use(pressed: bool) -> void:
	if is_instance_valid(mounted_dino):
		if pressed:
			mounted_dino.perform_secondary_ability()
		return
	var item_id := current_item_id()
	var cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
	if cat == "Structure":
		if pressed:
			build_preview_active = not build_preview_active
			fp_tool_holder.visible = build_preview_active
			SoundFX.play_2d("ui_click", -13.0, 1.12 if build_preview_active else 0.88)
			update_ghost_building_preview()
			update_look_prompts()
		return
	if item_id == "spyglass":
		spyglass_zoom = pressed
	elif pressed and item_id in ["bow", "crossbow", "longneck_rifle"]:
		spyglass_zoom = true
	elif not pressed:
		spyglass_zoom = false

func consume_food_item(item_id: String) -> bool:
	if not GameState.remove_item(item_id, 1):
		return false
	if item_id == "cooked_meat":
		hunger = minf(max_hunger, hunger + 38.0)
		health = minf(max_health, health + 28.0)
	elif item_id in ["berries", "sweet_berries"]:
		hunger = minf(max_hunger, hunger + 12.0)
		health = minf(max_health, health + 5.0)
	else:
		hunger = minf(max_hunger, hunger + 10.0)
	action_cooldown = 0.25
	return true

func handle_inspect_companion() -> void:
	if is_instance_valid(mounted_dino):
		dino_inspect_requested.emit(mounted_dino)
		return
	var hit := raycast_from_camera(8.5, 4)
	if not hit.is_empty() and hit["collider"] is CreatureActor:
		var c := hit["collider"] as CreatureActor
		if c.is_tamed and not c.is_dead:
			dino_inspect_requested.emit(c)
			return
		elif not c.is_dead:
			GameState.toast_requested.emit("Tame %s first, then press [F] to name, level up & command it!" % str(c.dna.get("nickname", "this dinosaur")))
			return
	GameState.toast_requested.emit("Aim at a tamed dinosaur (or ride one) and press [F] to open its Companion Sheet!")

func handle_interact() -> void:
	# If currently mounted: allow toggling Double Dino Paddock Gates (or Doors) right from saddle with [E], else dismount!
	if is_instance_valid(mounted_dino):
		if is_instance_valid(world_ref):
			var gate_reach := (mount_cam_dist if third_person_mount else 0.0) + 10.5
			var m_hit := raycast_from_camera(gate_reach, 3)
			if not m_hit.is_empty() and is_instance_valid(m_hit["collider"]):
				var m_col := m_hit["collider"] as Node3D
				if m_col.is_in_group("structures") and str(m_col.get_meta("struct_id", "")) in ["dino_gate", "door"]:
					world_ref.interact_structure(m_col)
					return
		dismount()
		return

	var hit := raycast_from_camera(5.2, 7)
	if hit.is_empty():
		return
	var col := hit["collider"] as Node3D
	if not is_instance_valid(col):
		return

	if col.is_in_group("death_packs") and is_instance_valid(world_ref):
		world_ref.recover_death_pack(col)
		return

	if col.is_in_group("wild_egg_nests") and is_instance_valid(world_ref):
		world_ref.steal_wild_nest_egg(col, self)
		return

	if col.is_in_group("eggs") and is_instance_valid(world_ref):
		world_ref.hatch_egg(col)
		return

	if col is CreatureActor:
		var dino := col as CreatureActor
		if dino.is_dead:
			dino.harvest_yield(current_item_id())
		elif dino.is_unconscious and not dino.is_tamed:
			dino.try_feed_taming()
		elif dino.is_tamed:
			var status := dino.try_equip_saddle_or_imprint()
			if status == "mount_ready":
				mount_creature(dino)
		return

	if col.is_in_group("structures") and is_instance_valid(world_ref):
		world_ref.interact_structure(col)
		return

	if col.is_in_group("resource_nodes") and str(col.get_meta("res_type", "")) in ["bush", "reed_clump", "fiber_fern", "flint_deposit"] and is_instance_valid(world_ref):
		world_ref.hit_resource_node(col, current_item_id())

func handle_demolish() -> void:
	if is_instance_valid(mounted_dino) or not is_instance_valid(world_ref):
		return
	var hit := raycast_from_camera(6.2, 7)
	if hit.is_empty():
		return
	var col := hit["collider"] as Node3D
	if not is_instance_valid(col):
		return
	if col.is_in_group("structures") and str(col.get_meta("struct_id", "")) != "explorer_chest":
		if world_ref.demolish_structure(col):
			swing_anim = 0.28
			action_cooldown = 0.22

func mount_creature(dino: CreatureActor) -> void:
	if not is_instance_valid(dino) or not dino.is_tamed or not dino.is_saddled or dino.is_dead or dino.is_unconscious:
		return
	mounted_dino = dino
	dino.rider = self
	col_shape.disabled = true
	spyglass_zoom = false
	is_monocular_scoped = false
	scope_blend = 0.0
	is_swimming = false
	is_underwater = false
	oxygen = max_oxygen
	yaw = dino.rotation.y
	if dino.species_id == "brachio":
		mount_cam_dist = 15.8
	elif dino.species_id in ["rex", "spino"]:
		mount_cam_dist = 8.6
	elif dino.species_id in ["stego", "woolly_rhino"]:
		mount_cam_dist = 6.4
	elif dino.species_id in ["ceratops", "ankylo"]:
		mount_cam_dist = 5.6
	elif dino.species_id == "pteranodon":
		mount_cam_dist = 5.4
	else:
		mount_cam_dist = 4.6
	if is_instance_valid(ghost_preview):
		ghost_preview.hide()
	GameState.toast_requested.emit("Mounted %s! [V] Toggle 1st/3rd-Person Camera • [LMB] Attack/Harvest • [RMB] Ability • [E] Dismount" % str(dino.dna["nickname"]))

func dismount() -> void:
	if not is_instance_valid(mounted_dino):
		return
	var dino := mounted_dino
	mounted_dino = null
	dino.rider = null
	var side_offset := dino.global_transform.basis.x * (3.3 if dino.species_id == "brachio" else (2.2 if dino.species_id == "rex" else 1.5))
	var land_pos := dino.global_position + side_offset
	if is_instance_valid(world_ref):
		land_pos.y = maxf(dino.global_position.y + 0.2, world_ref.elevation(land_pos.x, land_pos.z) + 0.2)
	global_position = land_pos
	velocity = Vector3.ZERO
	col_shape.disabled = false
	head_pivot.position = Vector3(0, 1.62, 0)
	camera.position = Vector3.ZERO
	camera.rotation = Vector3.ZERO

func issue_whistle(cmd: String) -> void:
	if cmd == "target_toggle":
		var hit := raycast_from_camera(35.0, 4)
		if not hit.is_empty() and hit["collider"] is CreatureActor:
			var c := hit["collider"] as CreatureActor
			if c.is_tamed and not c.is_dead:
				c.set_tamed_stance("stay" if c.stance == "follow" else "follow")
				GameState.toast_requested.emit("Whistled %s -> %s!" % [str(c.dna["nickname"]), c.stance.to_upper()])
		return

	var aimed_foe: CreatureActor = null
	if cmd == "attack_target":
		var fhit := raycast_from_camera(65.0, 4)
		if not fhit.is_empty() and fhit["collider"] is CreatureActor:
			var cand := fhit["collider"] as CreatureActor
			if not cand.is_tamed and not cand.is_dead:
				aimed_foe = cand

	var affected := 0
	for node in get_tree().get_nodes_in_group("creatures"):
		if not (node is CreatureActor): continue
		var c := node as CreatureActor
		if not c.is_tamed or c.is_dead or c == mounted_dino: continue
		if c.global_position.distance_to(global_position) > 45.0: continue
		if cmd == "all_follow":
			c.stance = "follow"
			c.aggro_target = null
			affected += 1
		elif cmd == "all_stay":
			c.stance = "stay"
			c.aggro_target = null
			affected += 1
		elif cmd == "all_passive":
			c.stance = "passive"
			c.aggro_target = null
			affected += 1
		elif cmd == "attack_target" and is_instance_valid(aimed_foe):
			c.stance = "follow"
			c.aggro_target = aimed_foe
			affected += 1
		c.update_nameplate_text()

	if cmd == "attack_target":
		if is_instance_valid(aimed_foe):
			GameState.toast_requested.emit("WHISTLE ATTACK: %d Tames charging %s!" % [affected, str(aimed_foe.dna["nickname"])])
		else:
			GameState.toast_requested.emit("Aim at a wild dinosaur and press [G] to command your pack to attack!")
	else:
		GameState.toast_requested.emit("Pack Whistle (%s): %d nearby tames updated!" % [cmd.replace("all_", "").to_upper(), affected])

func fire_bola_projectile() -> void:
	if not is_instance_valid(world_ref): return
	var proj := Node3D.new()
	var stone_m := StandardMaterial3D.new()
	stone_m.albedo_color = Color("#4d5257")
	for i in range(3):
		var sp := SphereMesh.new()
		sp.radius = 0.09
		sp.height = 0.16
		var mi := MeshInstance3D.new()
		mi.mesh = sp
		var ang := float(i) * TAU / 3.0
		mi.position = Vector3(cos(ang) * 0.28, 0.0, sin(ang) * 0.28)
		mi.material_override = stone_m
		proj.add_child(mi)
	world_ref.add_child(proj)

	var fwd := -camera.global_transform.basis.z
	proj.global_position = camera.global_position + fwd * 0.8
	var vel := fwd * 25.0 + Vector3.UP * 1.8
	spawn_ballistic_runner(proj, vel, 3.5, 2.2, func(hit_dino: CreatureActor):
		if hit_dino.apply_bola_snare(14.0):
			GameState.toast_requested.emit("BOLA SNARED %s for 14s! Switch to Bow + Tranq Arrows!" % str(hit_dino.dna["nickname"]))
		else:
			GameState.toast_requested.emit("%s is too massive to snare with a Bola!" % str(hit_dino.dna["nickname"]))
	)

func fire_arrow_projectile(is_crossbow: bool, arrow_id: String) -> void:
	if not is_instance_valid(world_ref): return
	var proj := Node3D.new()
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.016
	shaft.bottom_radius = 0.016
	shaft.height = 0.65
	var mi := MeshInstance3D.new()
	mi.mesh = shaft
	mi.rotation_degrees = Vector3(90.0, 0, 0)
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color("#39e67b") if arrow_id == "tranq_arrow" else Color("#b59b76")
	if arrow_id == "tranq_arrow":
		amat.emission_enabled = true
		amat.emission = Color("#2ce06e")
		amat.emission_energy_multiplier = 1.1
	mi.material_override = amat
	proj.add_child(mi)
	world_ref.add_child(proj)

	var fwd := -camera.global_transform.basis.z
	proj.global_position = camera.global_position + fwd * 0.8
	var speed := 46.0 if is_crossbow else 33.0
	var vel := fwd * speed + Vector3.UP * (0.6 if is_crossbow else 1.2)

	var dmg := (26.0 if is_crossbow else 15.0) if arrow_id == "tranq_arrow" else (68.0 if is_crossbow else 38.0)
	var torp := (136.0 if is_crossbow else 62.0) if arrow_id == "tranq_arrow" else 0.0

	spawn_ballistic_runner(proj, vel, 4.2, 2.5, func(hit_dino: CreatureActor):
		hit_dino.take_damage_and_torpor(dmg, torp, self)
	)

func spawn_ballistic_runner(proj: Node3D, init_vel: Vector3, gravity: float, max_life: float, on_creature_hit: Callable) -> void:
	proj.set_meta("vel", init_vel)
	proj.set_meta("life", max_life)
	var t := Timer.new()
	t.wait_time = 0.02
	proj.add_child(t)
	t.timeout.connect(func():
		if not is_instance_valid(proj) or not is_instance_valid(world_ref):
			return
		var dt := 0.02
		var v: Vector3 = proj.get_meta("vel")
		v.y -= gravity * dt
		var prev_p := proj.global_position
		var next_p := prev_p + v * dt
		proj.global_position = next_p
		if v.length_squared() > 0.1:
			proj.look_at(next_p + v, Vector3.UP)
		proj.rotate_y(dt * 8.0 if gravity < 4.0 else 0.0)
		proj.set_meta("vel", v)

		# Raycast segment against Creatures & Terrain so fast arrows never tunnel!
		var space := world_ref.get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(prev_p, next_p, 5)
		q.exclude = [get_rid()]
		var res := space.intersect_ray(q)
		if not res.is_empty():
			var hit_obj := res["collider"] as Node3D
			if hit_obj is CreatureActor:
				on_creature_hit.call(hit_obj as CreatureActor)
			proj.queue_free()
			return

		# Generous proximity check against dinosaur capsules for responsive projectile feel
		for c in get_tree().get_nodes_in_group("creatures"):
			if c is CreatureActor:
				var dino := c as CreatureActor
				if dino.is_dead: continue
				var hit_r := 3.10 if dino.species_id == "brachio" else (1.85 if dino.species_id in ["rex", "spino"] else (1.45 if dino.species_id in ["stego", "ankylo", "woolly_rhino"] else 1.15))
				var center := dino.global_position + Vector3(0, 3.35 if dino.species_id == "brachio" else (1.40 if dino.species_id in ["rex", "spino"] else 0.95), 0)
				if center.distance_to(next_p) <= hit_r:
					on_creature_hit.call(dino)
					proj.queue_free()
					return

		var rem: float = float(proj.get_meta("life")) - dt
		proj.set_meta("life", rem)
		if rem <= 0.0:
			proj.queue_free()
	)
	t.start()

func fire_tranq_dart_projectile() -> void:
	if not is_instance_valid(world_ref): return
	var proj := Node3D.new()
	var dart := CylinderMesh.new(); dart.top_radius = 0.012; dart.bottom_radius = 0.016; dart.height = 0.42
	var mi := MeshInstance3D.new(); mi.mesh = dart; mi.rotation_degrees = Vector3(90.0, 0, 0)
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color("#3dff98")
	dmat.emission_enabled = true; dmat.emission = Color("#24ff8a"); dmat.emission_energy_multiplier = 1.8
	mi.material_override = dmat
	proj.add_child(mi)
	world_ref.add_child(proj)

	var fwd := -camera.global_transform.basis.z
	proj.global_position = camera.global_position + fwd * 0.85
	var vel := fwd * 68.0
	spawn_ballistic_runner(proj, vel, 1.4, 2.6, func(hit_dino: CreatureActor):
		hit_dino.take_damage_and_torpor(18.0, 245.0, self)
	)

func take_player_damage(dmg: float, attacker: Node3D = null) -> void:
	SoundFX.play_2d("hit_flesh", -7.5, 0.86)
	if is_instance_valid(attacker):
		GameState.directional_hit_received.emit(attacker.global_position, clampf(dmg / 24.0, 0.35, 1.0))
	var armor_mult := GameState.get_armor_damage_multiplier()
	if is_instance_valid(mounted_dino):
		mounted_dino.take_damage_and_torpor(dmg * 0.85, 0.0, attacker)
		health = maxf(1.0, health - dmg * 0.15 * armor_mult)
		return
	health = maxf(0.0, health - dmg * armor_mult)
	if health <= 0.0:
		respawn_at_sanctuary()

func respawn_at_sanctuary() -> void:
	var death_spot := global_position
	if is_instance_valid(mounted_dino):
		death_spot = mounted_dino.global_position
		dismount()
	var dropped_pack := false
	if not GameState.death_keep_inventory and is_instance_valid(world_ref) and not GameState.inventory.is_empty():
		var dropped_items := GameState.inventory.duplicate()
		GameState.inventory.clear()
		GameState._weight_cache_dirty = true
		GameState.inventory_changed.emit()
		var pack_n := world_ref.spawn_death_pack(death_spot, dropped_items)
		dropped_pack = is_instance_valid(pack_n)
	health = max_health
	stamina = max_stamina
	oxygen = max_oxygen
	hunger = 80.0
	is_swimming = false
	is_underwater = false
	var spawn_pt := Vector3(0.0, 3.4, 26.0)
	var used_cabin_bed := false
	if is_instance_valid(world_ref):
		var resp_info := world_ref.get_active_respawn_position()
		spawn_pt = resp_info["pos"]
		used_cabin_bed = bool(resp_info.get("has_bed", false))
	global_position = spawn_pt
	velocity = Vector3.ZERO

	# Reset ALL dinosaur aggro across the entire island on player death & keep respawn spot clear of spawn-camping predators!
	for node in get_tree().get_nodes_in_group("creatures"):
		if node is CreatureActor:
			var c := node as CreatureActor
			c.reset_aggro(5.5)
			if not c.is_tamed and not c.is_dead and c.species_id in ["raptor", "rex", "spino"]:
				if c.global_position.distance_to(spawn_pt) < 36.0 and c.home_pos != Vector3.ZERO and c.home_pos.distance_to(spawn_pt) >= 36.0:
					c.global_position = c.home_pos

	GameState.player_respawned.emit()
	if dropped_pack:
		GameState.toast_requested.emit("🎒 Respawned! Lost Expedition Pack dropped at (%.0f, %.0f) — follow the beacon on your [M] Map & Compass!" % [death_spot.x, death_spot.z])
	elif used_cabin_bed:
		GameState.toast_requested.emit("🛏 Respawned at Homestead Cabin Bed (Dinosaur aggro reset • All inventory & tamed dinosaurs preserved!)")
	else:
		GameState.toast_requested.emit("Respawned at Sanctuary Meadow (Dinosaur aggro reset • All inventory & tamed dinosaurs preserved!)")

func _physics_process(delta: float) -> void:
	action_cooldown = maxf(0.0, action_cooldown - delta)
	swing_anim = maxf(0.0, swing_anim - delta)

	# Time-respecting survival vitals
	hunger = maxf(0.0, hunger - delta * 0.16)
	if hunger > 40.0 and health < max_health:
		health = minf(max_health, health + delta * 1.4)

	var held_now := current_item_id()
	var want_monocular := spyglass_zoom and held_now == "spyglass" and not ui_open and not (is_instance_valid(mounted_dino) and third_person_mount)
	scope_blend = move_toward(scope_blend, 1.0 if want_monocular else 0.0, delta * 9.0)
	is_monocular_scoped = want_monocular and (scope_blend >= 0.58)

	var base_fov_cfg := float(GameState.user_settings.get("base_fov", 75.0))
	var target_fov := monocular_fov if want_monocular else (36.0 if (spyglass_zoom and held_now == "longneck_rifle") else (minf(56.0, base_fov_cfg - 15.0) if spyglass_zoom else base_fov_cfg))
	camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-delta * 13.0))

	var move_vec := Vector2.ZERO
	var sprinting := false
	var jump_just := false
	var dive_down := false
	if not ui_open:
		if Input.is_key_pressed(KEY_A): move_vec.x -= 1.0
		if Input.is_key_pressed(KEY_D): move_vec.x += 1.0
		if Input.is_key_pressed(KEY_W): move_vec.y -= 1.0
		if Input.is_key_pressed(KEY_S): move_vec.y += 1.0
		sprinting = Input.is_key_pressed(KEY_SHIFT)
		jump_just = Input.is_key_pressed(KEY_SPACE)
		dive_down = Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_C)

	# 1. Mounted Dinosaur Driving (Ground, Amphibious Swimming & Pteranodon 3D Flight!)
	if is_instance_valid(mounted_dino):
		if mounted_dino.is_dead or mounted_dino.is_unconscious:
			dismount()
			return
		mounted_dino.drive_mounted(delta, move_vec, yaw, sprinting, jump_just, pitch, dive_down)
		global_position = mounted_dino.get_rider_seat_global()
		rotation.y = yaw
		head_pivot.rotation = Vector3(pitch, 0.0, 0.0)

		if third_person_mount:
			fp_rig.hide()
			var pivot_y := 1.85 if mounted_dino.species_id == "brachio" else (0.95 if mounted_dino.species_id in ["rex", "spino"] else 0.55)
			var pivot_world := mounted_dino.get_rider_seat_global() + Vector3(0, pivot_y, 0)
			head_pivot.global_position = pivot_world
			var back_dir := head_pivot.global_transform.basis.z
			var desired_cam := pivot_world + back_dir * mount_cam_dist + Vector3(0, 0.45, 0)
			# Spring collision against terrain so 3rd-person orbit camera never clips under hills!
			if is_instance_valid(world_ref):
				var space := world_ref.get_world_3d().direct_space_state
				var q := PhysicsRayQueryParameters3D.create(pivot_world, desired_cam, 1)
				var hit := space.intersect_ray(q)
				if not hit.is_empty():
					var hit_p: Vector3 = hit["position"]
					desired_cam = pivot_world.lerp(hit_p, 0.86)
			camera.global_position = desired_cam
			camera.look_at(pivot_world - back_dir * 4.0, Vector3.UP)
		else:
			fp_rig.visible = (not ui_open) and (not is_monocular_scoped)
			head_pivot.global_position = mounted_dino.get_rider_seat_global() + Vector3(0, 0.72, 0)
			camera.position = Vector3.ZERO
			camera.rotation = Vector3.ZERO

		if is_instance_valid(world_ref):
			var cam_surf := world_ref.water_surface_y_at(camera.global_position.x, camera.global_position.z, camera.global_position.y)
			is_underwater = camera.global_position.y < cam_surf - 0.06
		_tick_prompts(delta)
		return

	# 2. On-Foot First-Person Movement & Full 3D Water Swimming!
	fp_rig.visible = (not ui_open) and (not is_monocular_scoped)
	rotation.y = yaw
	head_pivot.position = Vector3(0, 1.62, 0)
	head_pivot.rotation = Vector3(pitch, 0.0, 0.0)
	camera.position = Vector3.ZERO
	camera.rotation = Vector3.ZERO

	var surf_y := world_ref.water_surface_y_at(global_position.x, global_position.z, global_position.y) if is_instance_valid(world_ref) else -999.0
	var submerge := surf_y - global_position.y
	if not is_swimming and submerge > 1.18:
		is_swimming = true
		SoundFX.play_2d("splash_swim", -4.0, 1.0)
	elif is_swimming and (submerge < 0.86 or (is_on_floor() and submerge < 1.04)):
		is_swimming = false

	is_underwater = is_swimming and (camera.global_position.y < surf_y - 0.06)
	if is_underwater:
		oxygen = maxf(0.0, oxygen - delta * 3.0)
		if oxygen <= 0.0:
			health = maxf(0.0, health - delta * 6.0)
			if health <= 0.0:
				respawn_at_sanctuary()
				return
	else:
		oxygen = minf(max_oxygen, oxygen + delta * 30.0)

	var stat_spd_mult := GameState.get_player_speed_multiplier()
	var weight_spd_mult := GameState.get_encumbrance_speed_factor()
	var overencumbered := GameState.is_overencumbered()
	var stam_regen_mult := 1.0 + float(int(GameState.player_stats.get("stamina", 0))) * 0.05

	if is_swimming:
		var swim_active := move_vec.length_squared() > 0.05 or jump_just or dive_down
		var can_swim_sprint := sprinting and (not overencumbered) and stamina > 2.0 and swim_active
		var swim_spd := (SWIM_SPRINT_SPEED if can_swim_sprint else SWIM_SPEED) * stat_spd_mult * weight_spd_mult
		if can_swim_sprint:
			stamina = maxf(0.0, stamina - delta * 10.0)
		else:
			stamina = minf(max_stamina, stamina + delta * 18.0 * stam_regen_mult)

		var cam_fwd := -camera.global_transform.basis.z
		var cam_right := camera.global_transform.basis.x
		cam_right.y = 0.0
		if cam_right.length_squared() > 0.001:
			cam_right = cam_right.normalized()

		var wish_3d := cam_fwd * (-move_vec.y) + cam_right * move_vec.x
		if wish_3d.length_squared() > 0.01:
			wish_3d = wish_3d.normalized() * swim_spd
		# Keep forward surface swimming level unless pitching down to dive or pressing Space/Ctrl
		if submerge < 1.48 and wish_3d.y > 0.0 and not jump_just:
			wish_3d.y = 0.0

		if jump_just:
			if (is_on_wall() or submerge < 1.46) and submerge < 1.56 and move_vec.length_squared() > 0.04:
				wish_3d.y = 6.8 # Crisp vault out onto shoreline or river stone!
			else:
				wish_3d.y = maxf(wish_3d.y, swim_spd * 0.88)
		elif dive_down:
			wish_3d.y = minf(wish_3d.y, -swim_spd * 0.85)
		elif submerge < 1.75 and wish_3d.y > -0.75:
			# Natural surface treading buoyancy keeping head comfortably above the waves!
			var tread_y := surf_y - 1.36
			wish_3d.y += clampf((tread_y - global_position.y) * 5.5, -2.4, 3.6)
		elif wish_3d.y > -0.35:
			# Gentle natural upward buoyancy when idle underwater (diving down with Look+W or Ctrl overrides easily)
			wish_3d.y += 1.85

		if global_position.y > surf_y - 1.28 and wish_3d.y > 0.0 and not (jump_just and (is_on_wall() or move_vec.length_squared() > 0.04)):
			wish_3d.y = minf(wish_3d.y, (surf_y - 1.32 - global_position.y) * 5.0)

		velocity = velocity.lerp(wish_3d, 1.0 - exp(-delta * 8.5))
		move_and_slide()
	else:
		var can_sprint := sprinting and (not overencumbered) and stamina > 2.0 and move_vec.length_squared() > 0.05
		var top_spd := (SPRINT_SPEED if can_sprint else WALK_SPEED) * stat_spd_mult * weight_spd_mult
		if can_sprint:
			stamina = maxf(0.0, stamina - delta * 15.0)
		else:
			stamina = minf(max_stamina, stamina + delta * 20.0 * stam_regen_mult)

		var wish := (transform.basis * Vector3(move_vec.x, 0.0, move_vec.y))
		if wish.length_squared() > 0.01:
			wish = wish.normalized() * top_spd
		velocity.x = lerpf(velocity.x, wish.x, 1.0 - exp(-delta * 12.0))
		velocity.z = lerpf(velocity.z, wish.z, 1.0 - exp(-delta * 12.0))

		if not is_on_floor():
			velocity.y -= 20.0 * delta
		elif jump_just and not ui_open:
			velocity.y = JUMP_VELOCITY * (0.68 if overencumbered else 1.0)
		move_and_slide()

		# Smooth step-up assist over low ledges, ruin temple steps, logs, and foundation edges (< 0.82m)!
		if wish.length_squared() > 0.04 and is_on_wall() and velocity.y <= 1.8 and is_instance_valid(world_ref):
			var step_dir := Vector3(wish.x, 0.0, wish.z).normalized()
			var space := world_ref.get_world_3d().direct_space_state
			var probe_xy := global_position + step_dir * 0.58
			var down_q := PhysicsRayQueryParameters3D.create(probe_xy + Vector3(0, 0.90, 0), probe_xy + Vector3(0, 0.04, 0), 3)
			down_q.exclude = [get_rid()]
			var step_hit := space.intersect_ray(down_q)
			if not step_hit.is_empty() and (step_hit["normal"] as Vector3).y > 0.56:
				var step_h := float((step_hit["position"] as Vector3).y) - global_position.y
				if step_h > 0.06 and step_h <= 0.82:
					var head_q := PhysicsRayQueryParameters3D.create(
						global_position + Vector3(0, 1.72, 0),
						probe_xy + Vector3(0, 1.72 + step_h, 0), 3
					)
					head_q.exclude = [get_rid()]
					if space.intersect_ray(head_q).is_empty():
						global_position.y += minf(step_h + 0.05, delta * 11.0)
						global_position.x += step_dir.x * delta * 2.2
						global_position.z += step_dir.z * delta * 2.2

	if is_instance_valid(torch_light):
		torch_light.light_energy = 1.68 + sin(Time.get_ticks_msec() * 0.017) * 0.15

	# First-person arm bob + tool swing / spear upright-to-stab kinematics + RMB Aim-Down-Sights pose
	var h_spd := Vector2(velocity.x, velocity.z).length()
	var bob := sin(Time.get_ticks_msec() * 0.011) * 0.012 * clampf(h_spd / 5.0, 0.0, 1.3)
	var base_arm := Vector3(0.28, -0.26, -0.38)
	if held_now in ["spear", "metal_spear"]:
		update_spear_viewmodel_pose(held_now, base_arm, bob, delta)
	else:
		var sw := sin(clampf(swing_anim / 0.36, 0.0, 1.0) * PI)
		if want_monocular:
			# Smoothly raise monocular toward right eye without blocking center view before scope_blend hides fp_rig!
			base_arm = base_arm.lerp(Vector3(0.14, -0.10, -0.28), clampf(scope_blend * 1.4, 0.0, 1.0))
		elif spyglass_zoom and held_now in ["bow", "crossbow", "longneck_rifle"]:
			base_arm = Vector3(0.11, -0.20, -0.33)
		var target_arm := Vector3(base_arm.x - sw * 0.09, base_arm.y + bob - sw * 0.06, base_arm.z - sw * 0.14)
		fp_arm_r.position = fp_arm_r.position.lerp(target_arm, 1.0 - exp(-delta * 18.0))
		fp_arm_r.rotation_degrees = Vector3(-sw * 46.0, sw * 18.0, 0.0)

	update_ghost_building_preview()
	_tick_prompts(delta)

func update_spear_viewmodel_pose(spear_id: String, base_arm: Vector3, bob: float, delta: float) -> void:
	var rest_pos := Vector3(0.0, -0.30, 0.02) if spear_id == "metal_spear" else Vector3(0.0, -0.20, 0.02)
	var rest_rot := Vector3(68.0, 4.0, -4.0)
	var stab_pos := Vector3(-0.02, -0.02, -0.12)
	var stab_rot := Vector3(-16.2, 7.5, 0.0)

	var level_t := 0.0
	var thrust_t := 0.0
	if swing_anim > 0.001:
		var p := 1.0 - clampf(swing_anim / SPEAR_STAB_DURATION, 0.0, 1.0)
		if p < 0.22:
			var u := p / 0.22
			level_t = u * u * (3.0 - 2.0 * u)
		elif p < 0.68:
			level_t = 1.0
		else:
			var u2 := (p - 0.68) / 0.32
			level_t = 1.0 - u2 * u2 * (3.0 - 2.0 * u2)
		if p >= 0.10 and p <= 0.76:
			thrust_t = sin(((p - 0.10) / 0.66) * PI)

	if is_instance_valid(active_gear_mesh):
		active_gear_mesh.position = rest_pos.lerp(stab_pos, level_t)
		active_gear_mesh.rotation_degrees = rest_rot.lerp(stab_rot, level_t)

	var target_arm := Vector3(
		base_arm.x - level_t * 0.05 - thrust_t * 0.06,
		base_arm.y + bob + level_t * 0.03 + thrust_t * 0.03,
		base_arm.z - thrust_t * 0.34
	)
	if delta > 0.0:
		fp_arm_r.position = fp_arm_r.position.lerp(target_arm, 1.0 - exp(-delta * 24.0))
	else:
		fp_arm_r.position = target_arm
	fp_arm_r.rotation_degrees = Vector3(level_t * 3.5, level_t * 3.0, 0.0)

func _tick_prompts(delta: float) -> void:
	_prompt_accum += delta
	if _prompt_accum >= 0.06:
		_prompt_accum = 0.0
		update_look_prompts()

func compute_build_transform(struct_id: String) -> Transform3D:
	var hit := raycast_from_camera(7.5, 3)
	var raw_pos := global_position - global_transform.basis.z * 4.2
	if not hit.is_empty():
		raw_pos = hit["position"]
	elif is_instance_valid(world_ref):
		raw_pos.y = world_ref.elevation(raw_pos.x, raw_pos.z)
	return world_ref.snap_build_position(raw_pos, struct_id, build_yaw_steps, build_fine_yaw)

func update_ghost_building_preview() -> void:
	if not is_instance_valid(ghost_preview) or not is_instance_valid(world_ref):
		return
	var item_id := current_item_id()
	var cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
	if cat != "Structure" or not build_preview_active or ui_open:
		ghost_preview.hide()
		return

	if item_id != _shown_ghost_id:
		_shown_ghost_id = item_id
		if not _ghost_mesh_cache.has(item_id):
			if item_id in ["foundation", "roof"]:
				var bm := BoxMesh.new(); bm.size = Vector3(4.0, 0.24 if item_id == "roof" else 0.64, 4.0)
				_ghost_mesh_cache[item_id] = bm
			elif item_id in ["wall", "window_wall", "fence", "doorway"]:
				var bm := BoxMesh.new(); bm.size = Vector3(4.0, 2.6 if item_id in ["wall", "window_wall", "doorway"] else 1.3, 0.24)
				_ghost_mesh_cache[item_id] = bm
			elif item_id == "ramp":
				var bm := BoxMesh.new(); bm.size = Vector3(3.92, 0.22, 5.08)
				_ghost_mesh_cache[item_id] = bm
			elif item_id == "dino_gateframe":
				var bm := BoxMesh.new(); bm.size = Vector3(6.0, 5.3, 0.65)
				_ghost_mesh_cache[item_id] = bm
			elif item_id == "dino_gate":
				var bm := BoxMesh.new(); bm.size = Vector3(4.45, 4.72, 0.20)
				_ghost_mesh_cache[item_id] = bm
			elif item_id == "cabin_bed":
				var bm := BoxMesh.new(); bm.size = Vector3(1.38, 0.75, 2.24)
				_ghost_mesh_cache[item_id] = bm
			elif item_id == "feeding_trough":
				var bm := BoxMesh.new(); bm.size = Vector3(2.28, 0.85, 0.90)
				_ghost_mesh_cache[item_id] = bm
			elif item_id == "door":
				var bm := BoxMesh.new(); bm.size = Vector3(1.46, 2.12, 0.14)
				_ghost_mesh_cache[item_id] = bm
			elif item_id == "storage_box":
				var bm := BoxMesh.new(); bm.size = Vector3(1.2, 0.85, 0.80)
				_ghost_mesh_cache[item_id] = bm
			elif item_id == "standing_torch":
				var cm := CylinderMesh.new(); cm.top_radius = 0.14; cm.bottom_radius = 0.10; cm.height = 1.65
				_ghost_mesh_cache[item_id] = cm
			elif item_id == "gene_crucible":
				var cm := CylinderMesh.new(); cm.top_radius = 1.35; cm.bottom_radius = 1.5; cm.height = 2.6
				_ghost_mesh_cache[item_id] = cm
			else:
				var cm := CylinderMesh.new(); cm.top_radius = 0.85; cm.bottom_radius = 0.95; cm.height = 1.2
				_ghost_mesh_cache[item_id] = cm
		ghost_preview.mesh = _ghost_mesh_cache[item_id]

	var xf := compute_build_transform(item_id)
	if item_id in ["wall", "window_wall", "fence", "doorway", "forge", "gene_crucible"]:
		xf.origin.y += 1.1
	elif item_id == "ramp":
		xf.basis = xf.basis * Basis(Vector3.RIGHT, 0.6384)
		xf.origin.y += 1.31
	elif item_id in ["dino_gateframe", "dino_gate"]:
		xf.origin.y += 2.55
	elif item_id in ["cabin_bed", "feeding_trough"]:
		xf.origin.y += 0.44
	elif item_id == "door":
		xf.origin.y += 1.06
	elif item_id == "standing_torch":
		xf.origin.y += 0.82
	elif item_id == "storage_box":
		xf.origin.y += 0.42
	ghost_preview.global_transform = xf
	ghost_preview.show()

func update_look_prompts() -> void:
	prompt_text = ""
	scanned_creature = null

	# Long-range DNA Monocular Telescope scan (up to 140m!) or close-range crosshair scan
	var using_monocular := (current_item_id() == "spyglass" and (spyglass_zoom or is_monocular_scoped))
	var scan_dist := 140.0 if using_monocular else 18.0
	var dino_hit := raycast_from_camera(scan_dist, 4)
	scanned_distance = 0.0
	if not dino_hit.is_empty() and dino_hit["collider"] is CreatureActor:
		scanned_creature = dino_hit["collider"] as CreatureActor
		scanned_distance = camera.global_position.distance_to(dino_hit["position"] as Vector3)
	elif using_monocular:
		var range_hit := raycast_from_camera(240.0, 7)
		if not range_hit.is_empty():
			scanned_distance = camera.global_position.distance_to(range_hit["position"] as Vector3)

	if is_instance_valid(mounted_dino):
		var gate_hint := ""
		var gate_reach_p := (mount_cam_dist if third_person_mount else 0.0) + 10.5
		var mg_hit := raycast_from_camera(gate_reach_p, 3)
		if not mg_hit.is_empty() and is_instance_valid(mg_hit["collider"]):
			var mg_col := mg_hit["collider"] as Node3D
			if mg_col.is_in_group("structures") and str(mg_col.get_meta("struct_id", "")) == "dino_gate":
				var g_open := bool(mg_col.get_meta("gate_open", false))
				gate_hint = "  •  [E] %s Dino Gate" % ("Close" if g_open else "Open")
		var unspent_m := int(mounted_dino.dna.get("unspent_points", 0))
		var inspect_hint := ("  •  [F] ★Level Up (+%d)!" % unspent_m) if unspent_m > 0 else "  •  [F] Companion Sheet"
		if mounted_dino.species_id == "pteranodon":
			prompt_text = "Flying %s  •  [Space] Climb  •  [Ctrl/C] Land  •  [RMB] Roll%s%s%s" % [
				str(mounted_dino.dna["nickname"]), inspect_hint, gate_hint, ("" if not gate_hint.is_empty() else "  •  [E] Dismount")
			]
		else:
			prompt_text = "Riding %s  •  [V] %s Cam%s%s%s" % [
				str(mounted_dino.dna["nickname"]),
				"1st-Person" if third_person_mount else "3rd-Person",
				inspect_hint,
				gate_hint,
				("" if not gate_hint.is_empty() else "  •  [E] Dismount")
			]
		return

	var item_id := current_item_id()
	var cat: String = str(GameState.ITEM_INFO.get(item_id, {}).get("cat", ""))
	if cat == "Structure" and build_preview_active:
		var demolish_suffix := ""
		var b_hit := raycast_from_camera(6.2, 7)
		if not b_hit.is_empty() and is_instance_valid(b_hit["collider"]) and (b_hit["collider"] as Node3D).is_in_group("structures"):
			var aimed_sid := str((b_hit["collider"] as Node3D).get_meta("struct_id", ""))
			if not aimed_sid.is_empty() and aimed_sid != "explorer_chest":
				demolish_suffix = "  •  [X] Demolish Aimed"
		if item_id == "door" and is_instance_valid(world_ref):
			var d_xf := compute_build_transform("door")
			var snapped_frame := world_ref.find_nearest_unoccupied_doorway(d_xf.origin, 0.6)
			if is_instance_valid(snapped_frame):
				prompt_text = "Building Timber Cabin Door (✓ Snapped to Doorway!)  •  [LMB] Install  •  [RMB] Stop Placing" + demolish_suffix
			else:
				prompt_text = "Building Timber Cabin Door  •  Aim at a placed Cabin Doorway [LMB]  •  [RMB] Stop Placing" + demolish_suffix
		elif item_id == "dino_gate" and is_instance_valid(world_ref):
			var g_xf := compute_build_transform("dino_gate")
			var snapped_gf := world_ref.find_nearest_unoccupied_dino_gateframe(g_xf.origin, 0.8)
			if is_instance_valid(snapped_gf):
				prompt_text = "Building Double Dino Paddock Gate (✓ Snapped to Gateframe!)  •  [LMB] Install  •  [RMB] Stop Placing" + demolish_suffix
			else:
				prompt_text = "Building Double Dino Paddock Gate  •  Aim at a placed Timber Dino Gateframe [LMB]  •  [RMB] Stop Placing" + demolish_suffix
		else:
			var is_ortho_g := item_id in ["foundation", "roof", "ramp", "wall", "window_wall", "fence", "doorway"]
			var cur_deg := posmod(int(round(rad_to_deg(float(build_yaw_steps) * (PI * 0.5) if is_ortho_g else build_fine_yaw))), 360)
			prompt_text = "Building %s (%d°)  •  [LMB] Place  •  [RMB] Stop Placing  •  [Scroll / Q / R] Rotate%s" % [
				str(GameState.ITEM_INFO[item_id]["name"]), cur_deg, demolish_suffix
			]
		return

	var near_hit := raycast_from_camera(5.2, 7)
	if near_hit.is_empty():
		if is_swimming:
			prompt_text = "🌊 Swimming  •  [WASD + Look] Swim/Dive  •  [Space] Surface / Climb Shore  •  [Ctrl/C] Dive"
		elif cat == "Structure" and not build_preview_active:
			prompt_text = "%s (Build Outline Hidden)  •  [RMB] Resume Placing" % str(GameState.ITEM_INFO[item_id]["name"])
		return
	var col := near_hit["collider"] as Node3D
	if not is_instance_valid(col):
		return

	if col.is_in_group("eggs"):
		prompt_text = "[Press E] Thermal Flash-Hatch Incubating Dinosaur Egg!"
	elif col is CreatureActor:
		var c := col as CreatureActor
		if c.is_dead:
			prompt_text = "[LMB or E] Harvest %s Carcass (Meat, Hide & Mutagens)" % str(c.dna["nickname"])
		elif c.is_unconscious and not c.is_tamed:
			var food_id: String = str(Genome.SPECIES_DEFS[c.species_id]["tame_food"])
			prompt_text = "[Press E] Feed %s to Tame %s (%.0f%%)" % [
				str(GameState.ITEM_INFO[food_id]["name"]), str(c.dna["nickname"]), c.taming_progress
			]
		elif c.is_tamed:
			var f_suffix := ("  •  [F] ★Level Up (+%d) / Inspect" % int(c.dna.get("unspent_points", 0))) if int(c.dna.get("unspent_points", 0)) > 0 else "  •  [F] Inspect / Forage / Rename"
			if c.is_juvenile:
				prompt_text = "[Press E] Imprint & Bond with Juvenile %s (%.0f%% Grown)%s" % [str(c.dna["nickname"]), c.growth_progress * 100.0, f_suffix]
			elif not c.is_saddled:
				var sad_id: String = str(Genome.SPECIES_DEFS[c.species_id]["saddle_item"])
				prompt_text = "[Press E] Equip %s on %s%s" % [str(GameState.ITEM_INFO[sad_id]["name"]), str(c.dna["nickname"]), f_suffix]
			else:
				prompt_text = "[Press E] Mount & Ride %s  •  [T] Follow/Stay%s" % [str(c.dna["nickname"]), f_suffix]
	elif col.has_meta("label"):
		prompt_text = str(col.get_meta("label"))
		if col.is_in_group("structures") and str(col.get_meta("struct_id", "")) != "explorer_chest":
			prompt_text += "  •  [X] Demolish & Refund"

func raycast_from_camera(max_dist: float, mask: int) -> Dictionary:
	if not is_instance_valid(world_ref):
		return {}
	var space := world_ref.get_world_3d().direct_space_state
	var from := camera.global_position
	var to := from - camera.global_transform.basis.z * max_dist
	var q := PhysicsRayQueryParameters3D.create(from, to, mask)
	var excl: Array[RID] = [get_rid()]
	if is_instance_valid(mounted_dino):
		excl.append(mounted_dino.get_rid())
	q.exclude = excl
	return space.intersect_ray(q)
