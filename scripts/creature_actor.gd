extends CharacterBody3D
class_name CreatureActor

const MODELS := {
	"raptor": preload("res://art/velox_raptor.glb"),
	"ceratops": preload("res://art/ceratops_charger.glb"),
	"rex": preload("res://art/rex_titan.glb"),
	"stego": preload("res://art/stego_plate.glb"),
	"pteranodon": preload("res://art/ptera_sky.glb"),
	"ankylo": preload("res://art/ankylo_tank.glb"),
	"woolly_rhino": preload("res://art/woolly_rhino.glb"),
	"spino": preload("res://art/spino_leviathan.glb"),
	"brachio": preload("res://art/brachio_titan.glb"),
}
const COAT_SHADER := preload("res://shaders/creature_coat.gdshader")

var dna: Dictionary = {}
var species_id := "raptor"
var is_tamed := false
var is_saddled := false
var is_unconscious := false
var is_dead := false
var is_juvenile := false
var growth_progress := 1.0 # 0.32 at hatch -> 1.0 adult in 45s!

var health := 200.0
var max_hp := 200.0
var stamina := 150.0
var max_stam := 150.0
var torpor := 0.0
var max_torp := 160.0
var taming_progress := 0.0 # 0..100
var snare_timer := 0.0     # Bola snare immobilize
var poison_timer := 0.0
var roar_buff_timer := 0.0
var is_flying := false
var is_in_water := false
var hydration_buff_timer := 0.0
var rhino_charge_momentum := 0.0
var browse_timer := 0.0
var browse_rustle_cd := 0.0
var browse_tree_target: Node3D = null
var stomp_anim := 0.0

# Tamed Whistle Stances: "follow", "stay", "forage", "attack_target", "passive"
var stance := "follow"
var rider: Node3D = null
var aggro_target: Node3D = null
var world_ref: Node3D = null
var forage_bag: Dictionary = {}
var forage_accum := 0.0
var ride_xp_accum := 0.0
var trough_growth_boost_timer := 0.0

var model_root: Node3D
var joints: Dictionary = {}
var coat_mat := ShaderMaterial.new()
var nameplate := Label3D.new()
var snare_visual: Node3D

var base_hips_y := 1.06
var anim_phase := 0.0
var anim_time := 0.0
var bite_anim := 0.0
var attack_cooldown := 0.0
var ai_timer := 0.0
var wander_goal := Vector3.ZERO
var home_pos := Vector3.ZERO
var lod_accum := 0.0
var cached_player_ref: Node3D = null
var _last_np_txt := ""
var _warned_aggro := false

func setup_creature(new_dna: Dictionary, world_node: Node3D, tamed := false, juvenile := false) -> void:
	dna = new_dna
	world_ref = world_node
	species_id = str(dna.get("species", "raptor"))
	is_tamed = tamed
	is_juvenile = juvenile
	growth_progress = 0.34 if juvenile else 1.0

	max_hp = Genome.max_health(dna)
	health = max_hp
	max_stam = Genome.max_stamina(dna)
	stamina = max_stam
	max_torp = Genome.max_torpor(dna)
	torpor = 0.0
	stance = "stay" if tamed else "wild"

	collision_layer = 4
	collision_mask = 5 # Terrain (1) + Creatures/Player (4)
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.45

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	if species_id == "brachio":
		cap.radius = 1.75
		cap.height = 6.8
		col.position = Vector3(0, 3.45, 0)
	elif species_id in ["rex", "spino"]:
		cap.radius = 1.05
		cap.height = 3.2
		col.position = Vector3(0, 1.65, 0)
	elif species_id in ["stego", "woolly_rhino"]:
		cap.radius = 0.90
		cap.height = 2.4
		col.position = Vector3(0, 1.22, 0)
	elif species_id in ["ceratops", "ankylo"]:
		cap.radius = 0.86
		cap.height = 2.1
		col.position = Vector3(0, 1.08, 0)
	else:
		cap.radius = 0.54
		cap.height = 1.72
		col.position = Vector3(0, 0.88, 0)
	col.shape = cap
	add_child(col)

	build_visual_rig()
	build_snare_visual()
	build_nameplate()
	refresh_visual_dna()
	add_to_group("creatures")

func build_visual_rig() -> void:
	if is_instance_valid(model_root):
		model_root.queue_free()
	joints.clear()
	var packed: PackedScene = MODELS.get(species_id, MODELS["raptor"])
	model_root = packed.instantiate()
	add_child(model_root)
	for jname: String in ["Hips", "Torso", "Neck", "NeckMid", "Head", "Jaw", "Tail1", "Tail2", "RiderSeat",
			"WingL", "WingR", "WingOuterL", "WingOuterR",
			"ArmL", "ArmR", "ForeL", "ForeR", "HandL", "HandR",
			"ThighL", "ThighR", "ShinL", "ShinR", "FootL", "FootR"]:
		var found := model_root.find_child(jname, true, false) as Node3D
		if found:
			joints[jname] = found
	if joints.has("Hips"):
		base_hips_y = (joints["Hips"] as Node3D).position.y

	coat_mat.shader = COAT_SHADER
	for mi: MeshInstance3D in model_root.find_children("*", "MeshInstance3D", true, false):
		if not mi.mesh: continue
		for s_i in mi.mesh.get_surface_count():
			var base_m := mi.mesh.surface_get_material(s_i)
			var mname := base_m.resource_name if base_m else ""
			if mname == "Hide":
				mi.set_surface_override_material(s_i, coat_mat)

func build_snare_visual() -> void:
	snare_visual = Node3D.new()
	add_child(snare_visual)
	var rope_mat := StandardMaterial3D.new()
	rope_mat.albedo_color = Color("#6e5338")
	rope_mat.roughness = 0.85
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color("#4c5054")
	for r_i in 2:
		var torus := TorusMesh.new()
		torus.inner_radius = 0.42
		torus.outer_radius = 0.48
		var mi := MeshInstance3D.new()
		mi.mesh = torus
		mi.position = Vector3(0, 0.45 + r_i * 0.22, 0)
		mi.rotation.z = 0.15 * (1 if r_i == 0 else -1)
		mi.material_override = rope_mat
		snare_visual.add_child(mi)
	for s_i in 3:
		var ang := TAU * float(s_i) / 3.0
		var sp := SphereMesh.new()
		sp.radius = 0.11
		sp.height = 0.20
		var sm := MeshInstance3D.new()
		sm.mesh = sp
		sm.position = Vector3(cos(ang) * 0.50, 0.45, sin(ang) * 0.50)
		sm.material_override = stone_mat
		snare_visual.add_child(sm)
	snare_visual.hide()

func build_nameplate() -> void:
	nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.pixel_size = 0.0068
	nameplate.font_size = 26
	nameplate.outline_size = 9
	nameplate.outline_modulate = Color("#141816")
	nameplate.visibility_range_end = 78.0 if species_id == "brachio" else 48.0
	var np_y := 2.25
	if species_id == "brachio": np_y = 7.65
	elif species_id == "spino": np_y = 4.05
	elif species_id == "rex": np_y = 3.55
	elif species_id in ["stego", "woolly_rhino"]: np_y = 2.75
	elif species_id == "ankylo": np_y = 1.95
	nameplate.position = Vector3(0, np_y, 0)
	add_child(nameplate)

func refresh_visual_dna() -> void:
	if not is_instance_valid(model_root): return
	var coat: Dictionary = dna.get("coat", {})
	coat_mat.set_shader_parameter("primary_color", coat.get("primary", Color("#3b5234")))
	coat_mat.set_shader_parameter("underbelly_color", coat.get("underbelly", Color("#8c8266")))
	coat_mat.set_shader_parameter("pattern_color", coat.get("pattern_col", Color("#1a2418")))
	coat_mat.set_shader_parameter("biolum_color", coat.get("biolum_col", Color("#24e0f5")))
	coat_mat.set_shader_parameter("pattern_type", int(coat.get("pattern_type", 1)))
	coat_mat.set_shader_parameter("biolum_strength", float(coat.get("biolum_strength", 0.0)))
	coat_mat.set_shader_parameter("hide_wrinkle_relief", 1.78 if species_id == "brachio" else (1.32 if species_id in ["woolly_rhino", "ankylo", "rex"] else 1.0))
	coat_mat.set_shader_parameter("hide_coord_scale", 0.62 if species_id == "brachio" else 1.0)

	# Apply Continuous Bone-Proportion Morph Genes + Juvenile Growth Scale!
	var morph: Dictionary = dna.get("morph", {})
	var b_scale := float(morph.get("body_scale", 1.0)) * growth_progress
	model_root.scale = Vector3.ONE * b_scale
	if joints.has("Head"):
		(joints["Head"] as Node3D).scale = Vector3.ONE * float(morph.get("head_scale", 1.0))
	if joints.has("Tail1"):
		(joints["Tail1"] as Node3D).scale = Vector3.ONE * float(morph.get("tail_scale", 1.0))

	# Toggle 3D Physical Mutation Organs & Saddle!
	var muts: Array = dna.get("mutations", [])
	var organ_map := {
		"MutHorns": muts.has("horns"),
		"MutVenomFangs": muts.has("venom_fangs"),
		"MutCrest": muts.has("crest"),
		"MutSail": muts.has("dorsal_sail"),
		"MutOsteoderms": muts.has("osteoderms"),
		"MutTailClub": muts.has("tail_club"),
		"MutTailStinger": muts.has("tail_stinger"),
		"Saddle": is_saddled,
	}
	for node_name: String in organ_map.keys():
		var organ := model_root.find_child(node_name, true, false) as Node3D
		if organ:
			organ.visible = bool(organ_map[node_name])

	max_hp = Genome.max_health(dna)
	max_stam = Genome.max_stamina(dna)
	health = minf(health, max_hp)
	update_nameplate_text()

func update_nameplate_text() -> void:
	var new_txt := ""
	var new_col := Color.WHITE
	if is_dead:
		new_txt = "☠ %s (Press LMB with Pick/Hatchet to Harvest)" % str(dna.get("nickname", "Carcass"))
		new_col = Color("#b89e92")
	else:
		var mut_badge := ("  ★Mut×%d" % int(dna.get("mutation_count", 0))) if int(dna.get("mutation_count", 0)) > 0 else ""
		var sex_tag := "♂" if str(dna.get("sex", "M")) == "M" else "♀"
		var header := "%s %s  Lv %d%s" % [sex_tag, str(dna.get("nickname", "Dino")), int(dna.get("level", 1)), mut_badge]
		if is_unconscious:
			if is_tamed:
				new_txt = "%s\n[UNCONSCIOUS  •  Torpor %.0f/%.0f]" % [header, torpor, max_torp]
				new_col = Color("#ffd17a")
			else:
				var food_id: String = str(Genome.SPECIES_DEFS[species_id]["tame_food"])
				var food_name: String = str(GameState.ITEM_INFO[food_id]["name"])
				new_txt = "%s\n[UNCONSCIOUS  •  Taming %.0f%%  •  Press E to Feed %s]" % [header, taming_progress, food_name]
				new_col = Color("#7cf2ff")
		elif is_tamed:
			var grow_txt := ("  •  Growing %.0f%% (Press E to Imprint!)" % (growth_progress * 100.0)) if is_juvenile else ""
			var sad_txt := " [Saddled]" if is_saddled else ""
			var unspent_pts := int(dna.get("unspent_points", 0))
			var lvl_badge := ("  ★+%d LVL [F]" % unspent_pts) if unspent_pts > 0 else ""
			var f_tot := forage_bag_total()
			var bag_badge := ("  📦%d" % f_tot) if (f_tot > 0 or stance == "forage") else ""
			new_txt = "[TAMED • %s]%s %s%s%s%s\nHP %.0f/%.0f" % [stance.to_upper(), sad_txt, header, lvl_badge, bag_badge, grow_txt, health, max_hp]
			new_col = Color("#ffe678") if unspent_pts > 0 else (Color("#8ef59b") if not is_juvenile else Color("#a6e8ff"))
		else:
			var is_alpha := bool(get_meta("is_alpha_boss", false)) or int(dna.get("mutation_count", 0)) >= 4
			var alpha_tag := "👑 " if is_alpha else ""
			var snare_txt := "\n[BOLA SNARED %.0fs!]" % snare_timer if snare_timer > 0.0 else ""
			new_txt = "%s%s%s\nHP %.0f/%.0f" % [alpha_tag, header, snare_txt, health, max_hp]
			new_col = Color("#ff5e3a") if is_alpha else (Color("#ff8f7a") if species_id in ["raptor", "rex", "spino"] else Color("#f0e5c9"))
	if new_txt != _last_np_txt:
		_last_np_txt = new_txt
		nameplate.text = new_txt
	nameplate.modulate = new_col

func apply_bola_snare(duration := 14.0) -> bool:
	if is_dead or species_id in ["rex", "spino", "stego", "ankylo", "woolly_rhino", "brachio"]:
		return false # Heavy megafauna & apex predators are too massive for a primitive bola!
	is_flying = false
	snare_timer = maxf(snare_timer, duration)
	snare_visual.show()
	velocity.x = 0.0
	velocity.z = 0.0
	update_nameplate_text()
	return true

func take_damage_and_torpor(dmg: float, torpor_add: float, attacker: Node3D = null) -> void:
	if is_dead:
		if attacker and attacker.has_method("harvest_carcass"):
			attacker.harvest_carcass(self)
		return

	var muts: Array = dna.get("mutations", [])
	var final_dmg := dmg
	if muts.has("osteoderms"):
		final_dmg *= 0.70
		if is_instance_valid(attacker) and attacker is CreatureActor and attacker != self:
			(attacker as CreatureActor).health = maxf(1.0, (attacker as CreatureActor).health - dmg * 0.20)

	health = maxf(0.0, health - final_dmg)
	SoundFX.play_3d("hit_flesh", global_position + Vector3(0, 1.15, 0), -7.5, randf_range(0.92, 1.08), 36.0)
	if final_dmg >= 0.5:
		var is_player_hit := is_instance_valid(attacker) and attacker.is_in_group("player")
		var jitter := Vector3(randf_range(-0.22, 0.22), 1.85, randf_range(-0.22, 0.22))
		GameState.combat_number_spawned.emit(global_position + jitter, "-%.0f" % final_dmg, Color("#ffd166") if is_player_hit else Color("#ff7d66"), 1.0)
	if torpor_add >= 0.5:
		var t_jitter := Vector3(randf_range(-0.18, 0.18), 2.32, randf_range(-0.18, 0.18))
		GameState.combat_number_spawned.emit(global_position + t_jitter, "+%.0f TORPOR" % torpor_add, Color("#d58cff"), 0.96)

	if health <= 0.0:
		die(attacker)
		return

	if torpor_add > 0.0:
		torpor = minf(max_torp, torpor + torpor_add)
		if not is_unconscious and torpor >= max_torp * 0.98:
			fall_unconscious()

	if not is_unconscious and is_instance_valid(attacker):
		if not is_tamed:
			aggro_target = attacker
			# Alert nearby same-species pack/herd mates!
			for mate in get_tree().get_nodes_in_group("creatures"):
				if mate is CreatureActor and mate != self and not mate.is_tamed and not mate.is_dead and not mate.is_unconscious:
					if mate.species_id == species_id and mate.global_position.distance_to(global_position) < 22.0:
						mate.aggro_target = attacker
		elif stance != "passive" and attacker != rider and not (attacker is CreatureActor and attacker.is_tamed):
			aggro_target = attacker
	update_nameplate_text()

func reset_aggro(cooldown_pause := 3.8) -> void:
	aggro_target = null
	_warned_aggro = false
	velocity.x = 0.0
	velocity.z = 0.0
	if not is_tamed:
		wander_goal = home_pos if home_pos != Vector3.ZERO else global_position
		ai_timer = maxf(ai_timer, cooldown_pause)

func fall_unconscious() -> void:
	is_unconscious = true
	is_flying = false
	aggro_target = null
	_warned_aggro = false
	velocity.x = 0.0
	velocity.z = 0.0
	if is_instance_valid(rider) and rider.has_method("dismount"):
		rider.dismount()
	SoundFX.play_3d("torpor_ko", global_position + Vector3(0, 1.2, 0), -5.5, 1.0, 48.0)
	GameState.combat_number_spawned.emit(global_position + Vector3(0, 2.75, 0), "💤 KNOCKED OUT!", Color("#7ef7ff"), 1.25)
	GameState.toast_requested.emit("%s knocked unconscious! Approach & press E to feed & tame!" % str(dna.get("nickname", "Dinosaur")))
	update_nameplate_text()

func try_feed_taming() -> bool:
	if is_dead or not is_unconscious or is_tamed:
		return false
	var def: Dictionary = Genome.SPECIES_DEFS[species_id]
	var prime_id: String = str(def["prime_food"])
	var normal_id: String = str(def["tame_food"])

	var gain := 0.0
	var used_name := ""
	if GameState.remove_item(prime_id, 1):
		gain = 32.0 if species_id in ["rex", "spino", "brachio"] else (45.0 if species_id in ["stego", "ankylo", "woolly_rhino"] else 55.0)
		used_name = str(GameState.ITEM_INFO[prime_id]["name"])
	elif GameState.remove_item(normal_id, 1):
		gain = 16.0 if species_id in ["rex", "spino", "brachio"] else (22.0 if species_id in ["stego", "ankylo", "woolly_rhino"] else 28.0)
		used_name = str(GameState.ITEM_INFO[normal_id]["name"])
	else:
		# Also allow administering Narcotic/Narcoberries if player only wants to top up Torpor
		if GameState.remove_item("narcotic", 1):
			torpor = minf(max_torp, torpor + 75.0)
			GameState.toast_requested.emit("Fed Narcotic (+75 Torpor)")
			update_nameplate_text()
			return true
		var need_label: String = str(GameState.ITEM_INFO[normal_id]["name"])
		GameState.toast_requested.emit("Need %s (or %s) to tame %s!" % [need_label, str(GameState.ITEM_INFO[prime_id]["name"]), str(def["name"])])
		return false

	torpor = minf(max_torp, torpor + 22.0) # Active feeding keeps torpor stable
	taming_progress = minf(100.0, taming_progress + gain)
	GameState.toast_requested.emit("Fed %s  •  Taming %.0f%%" % [used_name, taming_progress])
	if taming_progress >= 100.0:
		complete_taming()
	else:
		update_nameplate_text()
	return true

func complete_taming() -> void:
	is_tamed = true
	is_unconscious = false
	torpor = 0.0
	snare_timer = 0.0
	snare_visual.hide()
	stance = "follow"
	# Bonus ARK taming effectiveness levels!
	var bonus_lv := maxi(1, int(round(float(dna.get("level", 1)) * 0.45)))
	dna["level"] = int(dna["level"]) + bonus_lv
	dna["stat_points"]["hp"] = int(dna["stat_points"]["hp"]) + maxi(1, bonus_lv / 2)
	dna["stat_points"]["melee"] = int(dna["stat_points"]["melee"]) + maxi(1, bonus_lv / 2)
	max_hp = Genome.max_health(dna)
	health = max_hp
	refresh_visual_dna()
	SoundFX.play_2d("tame_chime", -2.5, 1.0)
	GameState.grant_xp(65.0 + float(dna["level"]) * 6.0)
	var sad_id: String = str(Genome.SPECIES_DEFS[species_id]["saddle_item"])
	home_pos = global_position
	GameState.toast_requested.emit("TAMED %s (Lv %d)! Press [F] to inspect/name or craft a %s to ride!" % [str(dna["nickname"]), int(dna["level"]), str(GameState.ITEM_INFO[sad_id]["name"])])

func xp_for_next_dino_level() -> float:
	return 45.0 + float(int(dna.get("tamed_levels", 0))) * 32.0

func grant_dino_xp(amount: float) -> void:
	if not is_tamed or is_dead or amount <= 0.0:
		return
	var cur_xp := float(dna.get("dino_xp", 0.0)) + amount
	var t_lv := int(dna.get("tamed_levels", 0))
	var unspent := int(dna.get("unspent_points", 0))
	var leveled := false
	while cur_xp >= (45.0 + float(t_lv) * 32.0):
		cur_xp -= (45.0 + float(t_lv) * 32.0)
		t_lv += 1
		unspent += 1
		dna["level"] = int(dna.get("level", 1)) + 1
		leveled = true
	dna["dino_xp"] = cur_xp
	dna["tamed_levels"] = t_lv
	dna["unspent_points"] = unspent
	if leveled:
		SoundFX.play_2d("tame_chime", -4.0, 1.18)
		GameState.combat_number_spawned.emit(global_position + Vector3(0, 2.8, 0), "★ DINO LV %d! [F]" % int(dna["level"]), Color("#7effa8"), 1.2)
		GameState.toast_requested.emit("★ %s reached Lv %d! Press [F] to spend %d Dino Level-Up Point(s)!" % [str(dna.get("nickname", "Dino")), int(dna["level"]), unspent])
		update_nameplate_text()

func spend_dino_level_point(stat_key: String) -> bool:
	if not is_tamed or not (stat_key in ["hp", "stamina", "melee", "speed"]):
		return false
	var unspent := int(dna.get("unspent_points", 0))
	if unspent <= 0:
		return false
	dna["unspent_points"] = unspent - 1
	var old_max_hp := max_hp
	var old_max_stam := max_stam
	dna["stat_points"][stat_key] = int(dna["stat_points"].get(stat_key, 0)) + 2
	max_hp = Genome.max_health(dna)
	max_stam = Genome.max_stamina(dna)
	if stat_key == "hp":
		health = minf(max_hp, health + maxf(18.0, max_hp - old_max_hp))
	elif stat_key == "stamina":
		stamina = minf(max_stam, stamina + maxf(12.0, max_stam - old_max_stam))
	SoundFX.play_2d("ui_click", -3.0, 1.25)
	update_nameplate_text()
	return true

func set_custom_nickname(new_name: String) -> void:
	var clean := new_name.strip_edges().substr(0, 26)
	if clean.is_empty():
		return
	dna["nickname"] = clean
	update_nameplate_text()
	GameState.toast_requested.emit("Renamed companion to '%s'!" % clean)

func set_tamed_stance(new_stance: String) -> void:
	stance = new_stance
	if new_stance in ["stay", "forage", "passive"]:
		aggro_target = null
	if new_stance in ["stay", "forage"]:
		home_pos = global_position
	update_nameplate_text()

func feed_to_heal() -> bool:
	if not is_tamed or is_dead:
		return false
	if health >= max_hp - 0.5 and stamina >= max_stam - 0.5:
		GameState.toast_requested.emit("%s is already at full Health & Stamina!" % str(dna.get("nickname", "Dino")))
		return false
	var diet := str(Genome.SPECIES_DEFS[species_id].get("diet", "herbivore"))
	var heal_amt := 0.0
	var stam_amt := 0.0
	var used_food := ""
	if diet == "carnivore":
		if GameState.remove_item("cooked_meat", 1):
			heal_amt = 95.0; stam_amt = 45.0; used_food = "Cooked Meat"
		elif GameState.remove_item("prime_meat", 1):
			heal_amt = 115.0; stam_amt = 50.0; used_food = "Prime Meat"
		elif GameState.remove_item("raw_meat", 1):
			heal_amt = 65.0; stam_amt = 30.0; used_food = "Raw Meat"
	else:
		if GameState.remove_item("sweet_berries", 1):
			heal_amt = 85.0; stam_amt = 45.0; used_food = "Mejoberries"
		elif GameState.remove_item("berries", 1):
			heal_amt = 52.0; stam_amt = 28.0; used_food = "Tintoberries"
	if heal_amt <= 0.0:
		GameState.toast_requested.emit("Need %s in inventory to feed %s!" % ["Meat" if diet == "carnivore" else "Berries", str(dna.get("nickname", "Dino"))])
		return false
	health = minf(max_hp, health + heal_amt)
	stamina = minf(max_stam, stamina + stam_amt)
	SoundFX.play_2d("eat", -3.0, 1.05)
	GameState.combat_number_spawned.emit(global_position + Vector3(0, 2.3, 0), "+%.0f HP" % heal_amt, Color("#7eff9e"), 1.0)
	update_nameplate_text()
	return true

func forage_bag_total() -> int:
	var tot := 0
	for k in forage_bag.keys():
		tot += int(forage_bag[k])
	return tot

func _add_forage_item(item_id: String, amt: int, cap := 120) -> void:
	if amt <= 0:
		return
	var room := cap - forage_bag_total()
	if room <= 0:
		return
	var actual := mini(amt, room)
	forage_bag[item_id] = int(forage_bag.get(item_id, 0)) + actual

func _produce_forage_tick() -> void:
	if not is_tamed or is_dead or is_unconscious or is_juvenile:
		return
	if forage_bag_total() >= 120:
		return
	match species_id:
		"ankylo":
			_add_forage_item("stone", randi_range(3, 5))
			_add_forage_item("flint", randi_range(3, 6))
			_add_forage_item("metal_ore", randi_range(2, 3))
			if randf() < 0.35:
				_add_forage_item("crystal", 1)
		"brachio":
			_add_forage_item("wood", randi_range(4, 7))
			_add_forage_item("thatch", randi_range(4, 6))
			_add_forage_item("berries", randi_range(3, 5))
			_add_forage_item("fiber", randi_range(3, 5))
			if randf() < 0.28:
				_add_forage_item("amber_resin", 1)
		"stego", "ceratops":
			_add_forage_item("berries", randi_range(4, 6))
			_add_forage_item("fiber", randi_range(3, 5))
			_add_forage_item("thatch", randi_range(2, 3))
			_add_forage_item("sweet_berries", randi_range(1, 2))
			if randf() < 0.65:
				_add_forage_item("narcoberries", randi_range(1, 2))
		"woolly_rhino":
			_add_forage_item("wood", randi_range(3, 5))
			_add_forage_item("thatch", randi_range(3, 5))
			_add_forage_item("berries", randi_range(2, 4))
			_add_forage_item("fiber", randi_range(2, 3))
			if randf() < 0.65:
				_add_forage_item("flint", randi_range(1, 3))
		_:
			# Carnivores & Pteranodons hunt small critters & scavenge nearby!
			_add_forage_item("raw_meat", randi_range(2, 4))
			_add_forage_item("hide", randi_range(2, 3))
			if randf() < 0.35:
				_add_forage_item("keratin", 1)
			if randf() < 0.25:
				_add_forage_item("prime_meat", 1)
	update_nameplate_text()

func collect_foraged_loot() -> int:
	var tot := forage_bag_total()
	if tot <= 0:
		return 0
	for item_id: String in forage_bag.keys():
		var cnt := int(forage_bag[item_id])
		if cnt > 0:
			GameState.add_item(item_id, cnt)
	forage_bag.clear()
	SoundFX.play_2d("pickup", -3.0, 1.08)
	update_nameplate_text()
	GameState.toast_requested.emit("Collected %d foraged resource(s) from %s!" % [tot, str(dna.get("nickname", "Dino"))])
	return tot

func try_equip_saddle_or_imprint() -> String:
	if not is_tamed or is_dead or is_unconscious:
		return "none"
	if is_juvenile:
		if not bool(dna.get("imprinted", false)):
			dna["imprinted"] = true
			growth_progress = minf(1.0, growth_progress + 0.36)
			if growth_progress >= 0.99:
				is_juvenile = false
				growth_progress = 1.0
			refresh_visual_dna()
			health = max_hp
			GameState.grant_xp(45.0)
			GameState.toast_requested.emit("Imprinted on %s! (+20%% HP/Melee Rider Bond!)" % str(dna["nickname"]))
			return "imprinted"
		GameState.toast_requested.emit("%s is still growing (%.0f%%) — almost ready to saddle!" % [str(dna["nickname"]), growth_progress * 100.0])
		return "growing"
	if not is_saddled:
		var sad_id: String = str(Genome.SPECIES_DEFS[species_id]["saddle_item"])
		if GameState.remove_item(sad_id, 1):
			is_saddled = true
			refresh_visual_dna()
			GameState.toast_requested.emit("Equipped %s! Press E again to mount & ride!" % str(GameState.ITEM_INFO[sad_id]["name"]))
			return "saddled"
		GameState.toast_requested.emit("Craft a %s (Press Tab) to ride %s!" % [str(GameState.ITEM_INFO[sad_id]["name"]), str(dna["nickname"])])
		return "need_saddle"
	return "mount_ready"

func die(killer: Node3D = null) -> void:
	if is_dead: return
	is_dead = true
	is_unconscious = false
	aggro_target = null
	snare_visual.hide()
	if is_instance_valid(rider) and rider.has_method("dismount"):
		rider.dismount()
	if is_instance_valid(model_root):
		var tw := create_tween()
		tw.tween_property(model_root, "rotation:z", 1.48, 0.38)
		tw.parallel().tween_property(model_root, "position:y", 0.25, 0.38)
	if killer and not is_tamed:
		var xp_reward := 32.0 + float(dna.get("level", 1)) * 4.5
		GameState.grant_xp(xp_reward)
		if killer is CreatureActor and (killer as CreatureActor).is_tamed:
			(killer as CreatureActor).grant_dino_xp(xp_reward * 0.95)
		var is_alpha_champ := bool(get_meta("is_alpha_boss", false)) or int(dna.get("mutation_count", 0)) >= 4
		if is_alpha_champ:
			GameState.grant_xp(220.0)
			GameState.engram_points += 6
			GameState.engrams_changed.emit()
			GameState.add_item("apex_marrow", 2)
			GameState.add_item("crystal", 2)
			GameState.add_item("venom_gland", 1)
			GameState.add_item("biolume_spore", 1)
			if killer is CreatureActor and (killer as CreatureActor).is_tamed:
				(killer as CreatureActor).grant_dino_xp(180.0)
			SoundFX.play_2d("tame_chime", -1.5, 0.88)
			GameState.combat_number_spawned.emit(global_position + Vector3(0, 3.4, 0), "🏆 ALPHA SLAIN! +6 EP", Color("#ffd559"), 1.38)
			GameState.toast_requested.emit("🏆 ALPHA CHAMPION SLAIN: %s! (+220 XP, +6 Bonus Engram Points & Rare Mutagens!)" % str(dna.get("nickname", "Alpha Champion")))
	update_nameplate_text()

func harvest_yield(tool_id: String) -> void:
	if not is_dead: return
	var meat_mult := 3 if tool_id == "metal_pick" else (2 if tool_id in ["stone_pick", "stone_hatchet", "metal_hatchet"] else 1)
	var hide_mult := 4 if tool_id == "metal_hatchet" else (3 if tool_id in ["stone_hatchet", "metal_pick"] else (2 if tool_id == "stone_pick" else 1))
	var is_heavy := species_id in ["rex", "spino", "stego", "ankylo", "woolly_rhino", "brachio"]
	var meat_amt := (11 if species_id == "brachio" else (8 if species_id in ["rex", "spino"] else (6 if is_heavy else (5 if species_id == "ceratops" else 3)))) * meat_mult
	var hide_amt := (12 if species_id == "brachio" else (9 if species_id in ["rex", "spino", "woolly_rhino"] else (6 if is_heavy else (5 if species_id == "ceratops" else 3)))) * hide_mult
	GameState.add_item("raw_meat", meat_amt)
	GameState.add_item("hide", hide_amt)
	if species_id in ["ceratops", "rex", "stego", "ankylo", "woolly_rhino", "pteranodon", "spino", "brachio"]:
		GameState.add_item("keratin", (4 if species_id == "brachio" else (3 if species_id in ["ankylo", "woolly_rhino", "stego"] else 2)) * hide_mult)
		GameState.add_item("prime_meat", (4 if species_id == "brachio" else (3 if species_id in ["rex", "spino"] else 1)) * (2 if tool_id == "metal_pick" else 1))
	if species_id in ["raptor", "rex", "spino"] and (species_id in ["rex", "spino"] or randf() < 0.55):
		GameState.add_item("venom_gland", 1)
	if species_id in ["rex", "spino", "woolly_rhino", "brachio"] or int(dna.get("mutation_count", 0)) >= 2:
		GameState.add_item("apex_marrow", 3 if species_id == "brachio" else 2)
	GameState.grant_xp(18.0)
	queue_free()

func get_rider_seat_global() -> Vector3:
	if joints.has("RiderSeat") and is_instance_valid(joints["RiderSeat"]):
		return (joints["RiderSeat"] as Node3D).global_position
	return global_position + Vector3(0, 1.6, 0)

func perform_primary_attack() -> void:
	if attack_cooldown > 0.0 or is_unconscious or is_dead:
		return
	attack_cooldown = 0.86 if species_id == "brachio" else (0.52 if species_id == "raptor" else 0.72)
	bite_anim = 0.42
	var muts: Array = dna.get("mutations", [])
	var base_dmg := Genome.melee_damage(dna) * (1.30 if roar_buff_timer > 0.0 else 1.0)
	if species_id == "spino" and hydration_buff_timer > 0.0:
		base_dmg *= 1.25
	if species_id == "woolly_rhino":
		base_dmg *= (1.0 + rhino_charge_momentum * 1.15)
	if muts.has("horns"): base_dmg *= 1.35
	var torp_dmg := base_dmg * 1.45 if (muts.has("venom_fangs") or muts.has("tail_stinger")) else 0.0

	var forward := -global_transform.basis.z
	var hit_origin := global_position + Vector3(0, 1.8 if species_id == "brachio" else 1.1, 0) + forward * (3.8 if species_id == "brachio" else (2.7 if species_id in ["rex", "spino"] else 1.9))
	var hit_rad := 5.6 if species_id == "brachio" else (3.4 if species_id in ["rex", "spino", "stego", "ankylo"] else 2.4)

	# 1. Hit enemy/wild creatures or harvest carcasses!
	for node in get_tree().get_nodes_in_group("creatures"):
		if node == self or not (node is CreatureActor): continue
		var other := node as CreatureActor
		if is_tamed and other.is_tamed: continue
		if other.global_position.distance_to(hit_origin) <= hit_rad:
			if other.is_dead and is_tamed and species_id in ["raptor", "rex", "spino", "pteranodon"]:
				other.harvest_yield("metal_pick")
			elif not other.is_dead:
				other.take_damage_and_torpor(base_dmg, torp_dmg, self)
				if is_tamed:
					grant_dino_xp(14.0)
				if muts.has("horns") or species_id in ["ceratops", "woolly_rhino", "stego", "ankylo", "brachio"]:
					var kb := 13.5 if species_id == "brachio" else 9.5
					other.velocity += (forward * kb + Vector3.UP * 2.8)

	# 2. Mounted dinosaur resource harvesting (just like ARK!)
	if is_tamed and is_instance_valid(rider) and is_instance_valid(world_ref) and world_ref.has_method("harvest_nearby_nodes"):
		var power := species_id
		if muts.has("tail_club"): power = "ankylo_club"
		elif muts.has("horns") and not (species_id in ["ceratops", "stego", "ankylo", "woolly_rhino"]): power = "horn_smash"
		var gathered_cnt := int(world_ref.harvest_nearby_nodes(hit_origin, hit_rad + 1.0, power))
		if gathered_cnt > 0:
			grant_dino_xp(5.5 * float(gathered_cnt))

func perform_secondary_ability() -> void:
	if attack_cooldown > 0.0 or is_unconscious or is_dead:
		return
	var muts: Array = dna.get("mutations", [])
	# Mutation Ability 1: Pressurized Acid Spit Projectile!
	if muts.has("acid_spit") and stamina >= 18.0:
		stamina -= 18.0
		attack_cooldown = 0.85
		bite_anim = 0.45
		fire_acid_bolt()
		return
	# Mutation Ability 2: Resonant Alpha Crest / Apex Tyrannus & Spino Pack Roar!
	if muts.has("crest") or species_id in ["rex", "spino"]:
		attack_cooldown = 1.2
		bite_anim = 0.65
		roar_buff_timer = 12.0
		for ally in get_tree().get_nodes_in_group("creatures"):
			if ally is CreatureActor and ally.is_tamed and ally.global_position.distance_to(global_position) < 25.0:
				ally.roar_buff_timer = 12.0
		GameState.toast_requested.emit("ALPHA PACK ROAR! (+30% Pack Melee & Speed for 12s!)")
		return
	# Brachiosaurus Earth-Shaking Forelimb Seismic Stomp (360-deg Shockwave + Concussive Torpor + Mass Canopy Harvest)!
	if species_id == "brachio" and stamina >= 24.0:
		stamina -= 24.0
		attack_cooldown = 1.30
		stomp_anim = 0.68
		SoundFX.play_3d("stone_mine", global_position, -4.0, 0.62, 56.0)
		var stomp_dmg := Genome.melee_damage(dna) * 1.18
		for node in get_tree().get_nodes_in_group("creatures"):
			if node == self or not (node is CreatureActor): continue
			var foe := node as CreatureActor
			if foe.is_dead or (is_tamed and foe.is_tamed): continue
			var d_st := foe.global_position.distance_to(global_position)
			if d_st <= 9.5 and absf(foe.global_position.y - global_position.y) <= 5.5:
				foe.take_damage_and_torpor(stomp_dmg, stomp_dmg * 0.85, self)
				var push_dir := (foe.global_position - global_position)
				push_dir.y = 0.0
				if push_dir.length_squared() > 0.01:
					foe.velocity += push_dir.normalized() * 14.0 + Vector3.UP * 3.8
		if is_tamed and is_instance_valid(rider) and is_instance_valid(world_ref) and world_ref.has_method("harvest_nearby_nodes"):
			world_ref.harvest_nearby_nodes(global_position, 8.5, "brachio")
		GameState.toast_requested.emit("SEISMIC FORELIMB STOMP! (360° Concussive Shockwave & Canopy Harvest!)")
		return

	# Pteranodon Aerial Corkscrew Barrel-Roll Strike (or Takeoff Launch)!
	if species_id == "pteranodon" and stamina >= 13.0:
		stamina -= 13.0
		is_flying = true
		attack_cooldown = 0.85
		bite_anim = 0.45
		var p_fwd := -global_transform.basis.z
		velocity = p_fwd * 21.0 + Vector3.UP * 2.2
		perform_primary_attack()
		return
	# Default species secondary: Raptor Leap-Pounce, Woolly Rhino Gore-Charge, or Heavy Slam!
	if stamina >= 20.0:
		stamina -= 20.0
		attack_cooldown = 0.95
		var fwd := -global_transform.basis.z
		if species_id == "woolly_rhino":
			rhino_charge_momentum = 1.0
		velocity = fwd * (16.5 if species_id in ["raptor", "woolly_rhino"] else 12.5) + Vector3.UP * (5.2 if species_id == "raptor" else 1.5)
		perform_primary_attack()

func fire_acid_bolt() -> void:
	if not is_instance_valid(world_ref): return
	var bolt := Area3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.24
	sp.height = 0.48
	var mi := MeshInstance3D.new()
	mi.mesh = sp
	var bmat := StandardMaterial3D.new()
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.albedo_color = Color("#57ff4a")
	mi.material_override = bmat
	bolt.add_child(mi)
	world_ref.add_child(bolt)
	var fwd := -global_transform.basis.z
	if is_instance_valid(rider) and "camera" in rider:
		fwd = -(rider.camera as Camera3D).global_transform.basis.z
	bolt.global_position = global_position + Vector3(0, 1.55, 0) + fwd * 1.6
	var dmg := Genome.melee_damage(dna) * 1.45
	var life := 2.2
	var vel := fwd * 28.0
	bolt.set_meta("vel", vel)
	bolt.set_meta("life", life)
	var timer := Timer.new()
	timer.wait_time = 0.03
	bolt.add_child(timer)
	timer.timeout.connect(func():
		if not is_instance_valid(bolt): return
		var dt := 0.03
		var v: Vector3 = bolt.get_meta("vel")
		v.y -= 5.5 * dt
		bolt.global_position += v * dt
		bolt.set_meta("vel", v)
		var rem: float = float(bolt.get_meta("life")) - dt
		bolt.set_meta("life", rem)
		for node in get_tree().get_nodes_in_group("creatures"):
			if node != self and node is CreatureActor and not node.is_dead:
				if is_tamed and node.is_tamed: continue
				if node.global_position.distance_to(bolt.global_position) < 2.2:
					(node as CreatureActor).take_damage_and_torpor(dmg, dmg * 0.65, self)
					bolt.queue_free()
					return
		if rem <= 0.0:
			bolt.queue_free()
	)
	timer.start()

func drive_mounted(delta: float, move_input: Vector2, look_yaw: float, sprinting: bool, jump_pressed: bool, look_pitch := 0.0, descend_pressed := false) -> void:
	if is_unconscious or is_dead: return
	rotation.y = lerp_angle(rotation.y, look_yaw, 1.0 - exp(-delta * 8.5))
	var def: Dictionary = Genome.SPECIES_DEFS[species_id]
	var spd_mult := Genome.speed_multiplier(dna) * (1.22 if roar_buff_timer > 0.0 else 1.0)
	if species_id == "spino" and hydration_buff_timer > 0.0:
		spd_mult *= 1.24

	# 1. Pteranodon True 3D Sky Flight!
	if species_id == "pteranodon":
		if not is_flying and jump_pressed and stamina > 5.0:
			is_flying = true
			velocity.y = 7.8
		if is_flying:
			var actively_moving := move_input.length_squared() > 0.04 or jump_pressed
			var fly_sprint := sprinting and stamina > 2.0 and actively_moving
			var f_spd: float = (float(def.get("fly_sprint", 18.4)) if fly_sprint else float(def.get("fly_speed", 11.2))) * spd_mult
			if fly_sprint:
				stamina = maxf(0.0, stamina - delta * 4.2)
			elif actively_moving:
				stamina = maxf(0.0, stamina - delta * 0.85)
			else:
				stamina = maxf(0.0, stamina - delta * 0.35)

			var look_basis := Basis.from_euler(Vector3(look_pitch, rotation.y, 0.0))
			var fly_wish := look_basis * Vector3(move_input.x, 0.0, move_input.y)
			if fly_wish.length_squared() > 0.01:
				fly_wish = fly_wish.normalized() * f_spd
			if jump_pressed and stamina > 1.0:
				fly_wish.y += 7.8
			elif descend_pressed:
				fly_wish.y -= 8.2
			elif stamina <= 0.5:
				fly_wish.y = -5.0 # Gentle glide landing when out of flight stamina

			velocity = velocity.lerp(fly_wish, 1.0 - exp(-delta * 7.5))
			move_and_slide()
			if is_on_floor() and (descend_pressed or stamina <= 0.5 or fly_wish.y < -1.5):
				is_flying = false
				velocity.y = 0.0
			if actively_moving and is_tamed:
				ride_xp_accum += delta * (3.2 if fly_sprint else 1.8)
				if ride_xp_accum >= 4.5:
					grant_dino_xp(ride_xp_accum)
					ride_xp_accum = 0.0
			animate_rig(delta, velocity.length())
			return

	# 2. Ground & Amphibious Swimming Mount Locomotion!
	var can_sprint := sprinting and stamina > 2.0 and move_input.length_squared() > 0.05
	var top_spd: float = (float(def["sprint_speed"]) if can_sprint else float(def["walk_speed"])) * spd_mult
	if species_id == "woolly_rhino":
		rhino_charge_momentum = clampf(rhino_charge_momentum + (delta * 0.55 if can_sprint else -delta * 1.4), 0.0, 1.0)
		top_spd *= (1.0 + rhino_charge_momentum * 0.32)

	var surf_y := -999.0
	if is_instance_valid(world_ref) and world_ref.has_method("water_surface_y_at"):
		surf_y = float(world_ref.call("water_surface_y_at", global_position.x, global_position.z, global_position.y))
	var swim_depth := 3.65 if species_id == "brachio" else (1.48 if species_id in ["rex", "spino"] else 1.08)
	var sub_d := surf_y - global_position.y
	is_in_water = (sub_d > swim_depth)
	if sub_d > 0.35 and species_id == "spino":
		hydration_buff_timer = 20.0

	if can_sprint:
		stamina = maxf(0.0, stamina - delta * (8.5 if (species_id == "spino" and is_in_water) else 14.0))
	else:
		var base_regen := 24.0 if species_id == "pteranodon" else 16.0
		var sail_regen := 2.0 if ((dna.get("mutations", []) as Array).has("dorsal_sail") or species_id == "spino") else 1.0
		stamina = minf(max_stam, stamina + delta * base_regen * sail_regen)

	if is_in_water and species_id == "spino":
		top_spd *= 1.38 # Spinosaurus surges swiftly through rivers & deep lagoons!

	var wish := (Vector3(move_input.x, 0, move_input.y)).rotated(Vector3.UP, rotation.y)
	if wish.length_squared() > 0.01:
		wish = wish.normalized() * top_spd
	velocity.x = lerpf(velocity.x, wish.x, 1.0 - exp(-delta * 10.0))
	velocity.z = lerpf(velocity.z, wish.z, 1.0 - exp(-delta * 10.0))

	if is_in_water:
		var float_y := surf_y - (swim_depth - 0.14)
		var target_vy := clampf((float_y - global_position.y) * 5.5, -3.5, 4.8)
		if jump_pressed and (is_on_wall() or sub_d < swim_depth + 0.35):
			target_vy = 6.8
		velocity.y = lerpf(velocity.y, target_vy, 1.0 - exp(-delta * 8.0))
	elif not is_on_floor():
		velocity.y -= 20.0 * delta
	elif jump_pressed and species_id == "raptor":
		velocity.y = 7.6
	move_and_slide()
	var horiz_spd := Vector2(velocity.x, velocity.z).length()
	if is_tamed and horiz_spd > 1.2:
		ride_xp_accum += delta * (3.0 if can_sprint else 1.6)
		if ride_xp_accum >= 4.5:
			grant_dino_xp(ride_xp_accum)
			ride_xp_accum = 0.0
	animate_rig(delta, horiz_spd)

func _physics_process(delta: float) -> void:
	anim_time += delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	bite_anim = maxf(0.0, bite_anim - delta)
	stomp_anim = maxf(0.0, stomp_anim - delta)
	browse_rustle_cd = maxf(0.0, browse_rustle_cd - delta)
	roar_buff_timer = maxf(0.0, roar_buff_timer - delta)
	hydration_buff_timer = maxf(0.0, hydration_buff_timer - delta)
	trough_growth_boost_timer = maxf(0.0, trough_growth_boost_timer - delta)

	if is_dead:
		return

	# Juvenile fast time-respecting growth (34% -> 100% adult in ~45 seconds, or 2.2x faster near a stocked Feeding Trough!)
	if is_juvenile:
		var grow_mult := 2.2 if trough_growth_boost_timer > 0.0 else 1.0
		growth_progress = minf(1.0, growth_progress + delta * 0.015 * grow_mult)
		if growth_progress >= 1.0:
			is_juvenile = false
			refresh_visual_dna()
			GameState.toast_requested.emit("%s has reached full adulthood!" % str(dna["nickname"]))
		else:
			if is_instance_valid(model_root):
				model_root.scale = Vector3.ONE * float(dna["morph"]["body_scale"]) * growth_progress
			update_nameplate_text()

	if snare_timer > 0.0:
		snare_timer = maxf(0.0, snare_timer - delta)
		if snare_timer <= 0.0:
			snare_visual.hide()
			update_nameplate_text()

	if is_unconscious:
		# Torpor drains slowly while unconscious; wakes up if neglected completely
		torpor = maxf(0.0, torpor - delta * 2.4)
		if torpor <= 0.0:
			is_unconscious = false
			taming_progress = maxf(0.0, taming_progress - 20.0)
			update_nameplate_text()
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor(): velocity.y -= 20.0 * delta
		move_and_slide()
		animate_rig(delta, 0.0)
		return

	if torpor > 0.0:
		torpor = maxf(0.0, torpor - delta * 4.5)

	# If actively ridden by the player, survivor.gd drives movement via drive_mounted()
	if is_instance_valid(rider):
		return

	# Distance AI & Bone-Animation LOD: step distant (>62m) non-combat creatures at 14 Hz instead of 60 Hz!
	if not is_instance_valid(cached_player_ref):
		cached_player_ref = get_tree().get_first_node_in_group("player") as Node3D
	if is_instance_valid(cached_player_ref) and not is_instance_valid(aggro_target) and snare_timer <= 0.0:
		var lod_d2 := 9025.0 if species_id == "brachio" else 3844.0
		if global_position.distance_squared_to(cached_player_ref.global_position) > lod_d2:
			lod_accum += delta
			if lod_accum < 0.07:
				return
			var step_d := lod_accum
			lod_accum = 0.0
			step_ai(step_d)
			return

	# Autonomous Wild Ecology & Tamed Pack AI!
	step_ai(delta)

func step_ai(delta: float) -> void:
	var def: Dictionary = Genome.SPECIES_DEFS[species_id]
	var spd := float(def["walk_speed"]) * Genome.speed_multiplier(dna)
	var move_dir := Vector3.ZERO

	if snare_timer > 0.0:
		velocity.x = 0.0
		velocity.z = 0.0
	elif is_tamed:
		var player_node := get_tree().get_first_node_in_group("player") as Node3D
		if stance != "passive" and is_instance_valid(aggro_target):
			if (aggro_target is CreatureActor and ((aggro_target as CreatureActor).is_dead or (aggro_target as CreatureActor).is_unconscious)):
				aggro_target = null
			else:
				var full_to_foe := aggro_target.global_position - global_position
				var to_foe := Vector3(full_to_foe.x, 0.0, full_to_foe.z)
				var dist := to_foe.length()
				var t_max_up := 4.4 if species_id in ["rex", "spino"] else 2.9
				var t_vert_ok := (absf(full_to_foe.y) <= 2.6) if (species_id == "pteranodon" and is_flying) else (full_to_foe.y >= -2.4 and full_to_foe.y <= t_max_up)
				if dist > 2.4:
					move_dir = to_foe.normalized()
					spd = float(def["sprint_speed"]) * Genome.speed_multiplier(dna)
				elif t_vert_ok and full_to_foe.length() <= 4.6:
					perform_primary_attack()
				face_direction(to_foe, delta)
		elif stance == "follow" and is_instance_valid(player_node):
			var to_p := player_node.global_position - global_position
			to_p.y = 0.0
			if to_p.length() > 4.6:
				move_dir = to_p.normalized()
				if to_p.length() > 10.0:
					spd = float(def["sprint_speed"]) * Genome.speed_multiplier(dna)
				face_direction(to_p, delta)
		elif stance == "forage":
			if home_pos == Vector3.ZERO:
				home_pos = global_position
			forage_accum += delta
			if forage_accum >= 6.5:
				forage_accum -= 6.5
				_produce_forage_tick()
			ai_timer -= delta
			if ai_timer <= 0.0:
				ai_timer = randf_range(4.0, 8.0)
				if randf() < 0.70:
					wander_goal = home_pos + Vector3(randf_range(-13.0, 13.0), 0.0, randf_range(-13.0, 13.0))
				else:
					wander_goal = global_position
			var to_fg := wander_goal - global_position
			to_fg.y = 0.0
			if to_fg.length() > 1.8:
				move_dir = to_fg.normalized()
				spd *= 0.52
				face_direction(to_fg, delta)
	else:
		# WILD ECOLOGY AI: Predators hunt herbivores or intruders; Herbivores graze in herds & defend when provoked!
		ai_timer -= delta
		if not is_instance_valid(aggro_target) or (aggro_target is CreatureActor and ((aggro_target as CreatureActor).is_dead or (aggro_target as CreatureActor).is_unconscious)):
			aggro_target = null
			_warned_aggro = false
			if species_id in ["raptor", "rex", "spino"] and ai_timer <= 0.0:
				# Scan for player or wild prey within aggro radius!
				var player_n := get_tree().get_first_node_in_group("player") as Node3D
				var aggro_range := 22.0 if species_id in ["rex", "spino"] else 16.5
				var max_aggro_alt := 22.0 if species_id == "pteranodon" else 9.5
				if is_instance_valid(player_n) and player_n.global_position.distance_to(global_position) < aggro_range and (player_n.global_position.y - global_position.y) <= max_aggro_alt:
					aggro_target = player_n
				else:
					# Wild predator-prey ecology: Raptors occasionally stalk nearby Ceratops!
					for c in get_tree().get_nodes_in_group("creatures"):
						if c is CreatureActor and c != self and not c.is_dead and not c.is_tamed and c.species_id == "ceratops":
							if c.global_position.distance_to(global_position) < 18.0 and randf() < 0.25:
								aggro_target = c
								break

		if is_instance_valid(aggro_target):
			if not _warned_aggro and aggro_target.is_in_group("player"):
				_warned_aggro = true
				if species_id in ["raptor", "rex", "spino"]:
					var gr_pitch := 0.72 if species_id in ["rex", "spino"] else 1.18
					SoundFX.play_3d("predator_growl", global_position + Vector3(0, 1.4, 0), -6.0, gr_pitch, 46.0)
			var full_gap := aggro_target.global_position - global_position
			var vert_diff := full_gap.y
			var gap := Vector3(full_gap.x, 0.0, full_gap.z)
			var d := gap.length()
			var dist_3d := full_gap.length()
			var escaped_into_sky := (species_id != "pteranodon") and (vert_diff > 13.5)
			if dist_3d > 48.0 or escaped_into_sky:
				aggro_target = null
				_warned_aggro = false
			else:
				face_direction(gap, delta)
				var reach := 4.8 if species_id == "brachio" else (3.3 if species_id in ["rex", "spino"] else 2.4)
				var max_up_reach := 6.2 if species_id == "brachio" else (4.4 if species_id in ["rex", "spino"] else 2.9)
				var min_down_reach := -2.6 if species_id in ["rex", "spino", "brachio"] else -2.0
				var in_vert_reach := (absf(vert_diff) <= 2.6) if (species_id == "pteranodon" and is_flying) else (vert_diff >= min_down_reach and vert_diff <= max_up_reach)
				if d > reach:
					move_dir = gap.normalized()
					spd = float(def["sprint_speed"]) * Genome.speed_multiplier(dna) * 0.86
				elif in_vert_reach and dist_3d <= (reach + 1.5):
					if aggro_target.has_method("take_player_damage"):
						if attack_cooldown <= 0.0:
							attack_cooldown = 0.95
							bite_anim = 0.42
							aggro_target.take_player_damage(Genome.melee_damage(dna) * 0.42, self)
					else:
						perform_primary_attack()
		else:
			if species_id == "brachio" and browse_timer > 0.0:
				browse_timer = maxf(0.0, browse_timer - delta)
				if is_instance_valid(browse_tree_target):
					var to_tr := browse_tree_target.global_position - global_position
					to_tr.y = 0.0
					face_direction(to_tr, delta)
					if browse_rustle_cd <= 0.0:
						browse_rustle_cd = 1.45
						SoundFX.play_3d("bush_rustle", global_position + Vector3(0, 14.5, 0), -5.0, randf_range(0.76, 0.94), 52.0)
				else:
					browse_timer = 0.0
			else:
				if ai_timer <= 0.0:
					ai_timer = randf_range(3.5, 7.5)
					if species_id == "pteranodon":
						# Wild Pteranodons alternate between soaring overhead and perching on ground so players can Bola/Tame them!
						is_flying = (randf() < 0.55)
						var p_off := Vector3(randf_range(-24.0, 24.0), randf_range(5.5, 12.5) if is_flying else 0.0, randf_range(-24.0, 24.0))
						wander_goal = (home_pos if home_pos != Vector3.ZERO else global_position) + p_off
					elif species_id == "brachio":
						browse_tree_target = _find_nearby_browse_tree(46.0)
						if is_instance_valid(browse_tree_target):
							var t_pos := browse_tree_target.global_position
							var stand_dir := (global_position - t_pos)
							stand_dir.y = 0.0
							if stand_dir.length_squared() < 0.05:
								stand_dir = Vector3(1.0, 0.0, 0.0)
							# Stand ~6.4m from trunk so the +25% taller Brachiosaurus's +6.2m forward / +14.9m tall head reaches directly into the foliage crown!
							wander_goal = t_pos + stand_dir.normalized() * 6.4
							ai_timer = 11.0
						else:
							var b_off := Vector3(randf_range(-18.0, 18.0), 0.0, randf_range(-18.0, 18.0))
							wander_goal = (home_pos if home_pos != Vector3.ZERO else global_position) + b_off
					elif randf() < 0.65:
						var offset := Vector3(randf_range(-14.0, 14.0), 0, randf_range(-14.0, 14.0))
						wander_goal = (home_pos if home_pos != Vector3.ZERO else global_position) + offset
					else:
						wander_goal = global_position
				var to_w := wander_goal - global_position
				to_w.y = 0.0
				if to_w.length() > (2.1 if species_id == "brachio" else 1.6):
					move_dir = to_w.normalized()
					spd = float(def.get("fly_speed", 11.0)) * 0.72 if (species_id == "pteranodon" and is_flying) else (spd * (0.72 if species_id == "brachio" else 0.55))
					face_direction(to_w, delta)
				elif species_id == "brachio" and is_instance_valid(browse_tree_target):
					browse_timer = randf_range(5.5, 8.8)
					ai_timer = browse_timer + randf_range(2.0, 4.0)
					var look_tr := browse_tree_target.global_position - global_position
					look_tr.y = 0.0
					face_direction(look_tr, delta)

	velocity.x = lerpf(velocity.x, move_dir.x * spd, 1.0 - exp(-delta * 8.0))
	velocity.z = lerpf(velocity.z, move_dir.z * spd, 1.0 - exp(-delta * 8.0))
	var ai_surf_y := -999.0
	if is_instance_valid(world_ref) and world_ref.has_method("water_surface_y_at"):
		ai_surf_y = float(world_ref.call("water_surface_y_at", global_position.x, global_position.z, global_position.y))
	var ai_swim_d := 3.65 if species_id == "brachio" else (1.48 if species_id in ["rex", "spino"] else 1.08)
	if species_id == "pteranodon" and is_flying and snare_timer <= 0.0:
		var target_alt := maxf(wander_goal.y, ai_surf_y + 4.5)
		velocity.y = lerpf(velocity.y, clampf((target_alt - global_position.y) * 2.4, -4.5, 4.5), 1.0 - exp(-delta * 5.0))
	elif ai_surf_y - global_position.y > ai_swim_d:
		is_in_water = true
		if species_id == "spino":
			hydration_buff_timer = 20.0
		var fl_y := ai_surf_y - (ai_swim_d - 0.14)
		velocity.y = lerpf(velocity.y, clampf((fl_y - global_position.y) * 5.0, -3.0, 4.0), 1.0 - exp(-delta * 7.0))
	elif not is_on_floor():
		is_in_water = false
		velocity.y -= 20.0 * delta
	else:
		is_in_water = false
	move_and_slide()
	animate_rig(delta, Vector2(velocity.x, velocity.z).length())

func _find_nearby_browse_tree(max_radius: float) -> Node3D:
	if not is_instance_valid(world_ref) or not ("resources_root" in world_ref):
		return null
	var r_root := world_ref.get("resources_root") as Node3D
	if not is_instance_valid(r_root):
		return null
	var best_canopy: Node3D = null
	var best_canopy_score := 999999.0
	var best_any: Node3D = null
	var best_any_d := max_radius
	var anchor := home_pos if home_pos != Vector3.ZERO else global_position
	for ch in r_root.get_children():
		if not (ch is Node3D) or str(ch.get_meta("res_type", "")) != "tree":
			continue
		if bool(ch.get_meta("is_burnt", false)):
			continue
		var tn := ch as Node3D
		if tn == browse_tree_target and randf() < 0.72:
			continue
		var d_here := global_position.distance_to(tn.global_position)
		if d_here > max_radius or tn.global_position.distance_to(anchor) > max_radius * 1.45:
			continue
		if bool(tn.get_meta("is_sauropod_canopy", false)):
			var sc := d_here + randf_range(0.0, 12.0)
			if sc < best_canopy_score:
				best_canopy_score = sc
				best_canopy = tn
		elif d_here < best_any_d:
			best_any_d = d_here
			best_any = tn
	return best_canopy if is_instance_valid(best_canopy) else best_any

func face_direction(dir: Vector3, delta: float) -> void:
	if dir.length_squared() < 0.01: return
	var goal_yaw := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, goal_yaw, 1.0 - exp(-delta * 6.5))

func _eval_limb_gait(phase: float) -> Vector3:
	# Asymmetric realistic animal gait cycle (u in 0..1):
	#   0.00 .. 0.58 = Stance Phase (foot planted firmly on ground, linear constant-speed backward sweep + mid-stance weight cushion!)
	#   0.58 .. 1.00 = Swing Phase  (deep knee/wrist flexion lifting foot clear off ground, swinging forward & extending to strike!)
	var u := fposmod(phase, TAU) / TAU
	var hip_norm := 0.0
	var knee_flex := 0.0
	var ankle_flex := 0.0

	if u < 0.58:
		var st := u / 0.58
		# Constant-velocity ground sweep with soft turnaround easing at contact (0.0) and toe-off (1.0)
		var lin := 1.0 - 2.0 * st
		var sm := cos(st * PI)
		hip_norm = lerpf(lin, sm, 0.18)
		# Weight-acceptance knee cushion at mid-stance + crisp extension at toe-off
		knee_flex = sin(st * PI) * 0.20 + smoothstep(0.82, 1.0, st) * 0.22
		ankle_flex = sin(st * PI) * 0.12 - smoothstep(0.70, 1.0, st) * 0.26
	else:
		var sw := (u - 0.58) / 0.42
		hip_norm = -cos(sw * PI)
		# Broad, high knee/carpus bend peaking in early-to-mid swing so feet visibly lift & never skate!
		var lift_bell := pow(maxf(0.0, sin(sw * PI)), 0.72)
		var early_bias := 1.0 + 0.22 * cos(sw * PI * 0.5)
		knee_flex = lift_bell * early_bias
		ankle_flex = sin(sw * PI) * 0.92 - smoothstep(0.75, 1.0, sw) * 0.18

	return Vector3(hip_norm, knee_flex, ankle_flex)

func _smooth01(e0: float, e1: float, x: float) -> float:
	var t := clampf((x - e0) / maxf(0.0001, e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func animate_rig(delta: float, ground_speed: float) -> void:
	if not is_instance_valid(model_root) or joints.is_empty(): return
	if is_unconscious:
		model_root.rotation.z = lerpf(model_root.rotation.z, 1.38, 1.0 - exp(-delta * 6.0))
		model_root.position.y = lerpf(model_root.position.y, 0.22, 1.0 - exp(-delta * 6.0))
		return
	model_root.rotation.z = lerpf(model_root.rotation.z, 0.0, 1.0 - exp(-delta * 8.0))
	model_root.position.y = lerpf(model_root.position.y, 0.0, 1.0 - exp(-delta * 8.0))

	var is_quad := species_id in ["ceratops", "stego", "ankylo", "woolly_rhino", "brachio"]
	var is_sauropod := (species_id == "brachio")
	var def: Dictionary = Genome.SPECIES_DEFS.get(species_id, Genome.SPECIES_DEFS["raptor"])
	var walk_ref := maxf(1.5, float(def.get("walk_speed", 3.6)))
	var sprint_ref := maxf(walk_ref + 1.0, float(def.get("sprint_speed", 8.0)))

	# Full step amplitude engages as soon as creature begins walking (no tiny stiff micro-shuffles!)
	var move_w := 0.0 if is_flying else _smooth01(0.05, 0.45, ground_speed)
	var sprint_t := 0.0 if is_flying else _smooth01(walk_ref * 0.85, sprint_ref, ground_speed)

	var hip_amp := (lerpf(0.32, 0.46, sprint_t) if is_sauropod else lerpf(0.46 if is_quad else 0.50, 0.66 if is_quad else 0.72, sprint_t)) * move_w
	var knee_amp := (lerpf(0.50, 0.68, sprint_t) if is_sauropod else lerpf(0.70 if is_quad else 0.82, 0.90 if is_quad else 1.04, sprint_t)) * move_w
	var ankle_amp := (lerpf(0.32, 0.46, sprint_t) if is_sauropod else lerpf(0.44, 0.62, sprint_t)) * move_w

	# Physics-locked zero-slip stride frequency: matches planted foot backward speed to actual ground_speed!
	if not is_flying and ground_speed > 0.04:
		var m_scale := maxf(0.32, model_root.scale.y)
		var eff_leg_h := maxf(0.42, base_hips_y * m_scale * (0.86 if is_quad else 0.92))
		var ref_amp := maxf(0.42, hip_amp)
		var stance_chord := maxf(0.24, 2.0 * eff_leg_h * sin(ref_amp) * 1.16)
		var phase_omega := (0.58 * TAU * ground_speed) / stance_chord
		anim_phase = fposmod(anim_phase + delta * phase_omega, TAU)

	var cyc := sin(anim_phase)
	var cyc2 := sin(anim_phase * 2.0)
	var breathe := sin(anim_time * 2.4) * 0.025
	var blend_k := 1.0 - exp(-delta * 16.0)

	# 1. Articulated 2-Segment Pteranodon Wing Flapping (Flight) vs Folded Wing Posture (Grounded)
	if species_id == "pteranodon":
		if is_flying:
			var w_freq := 6.8
			var flap_in := sin(anim_time * w_freq) * 0.54
			var flap_out := sin(anim_time * w_freq - 0.72) * 0.48 - 0.10
			if joints.has("WingL"):
				(joints["WingL"] as Node3D).rotation = (joints["WingL"] as Node3D).rotation.lerp(Vector3(0.0, 0.0, -flap_in), blend_k)
			if joints.has("WingR"):
				(joints["WingR"] as Node3D).rotation = (joints["WingR"] as Node3D).rotation.lerp(Vector3(0.0, 0.0, flap_in), blend_k)
			if joints.has("WingOuterL"):
				(joints["WingOuterL"] as Node3D).rotation = (joints["WingOuterL"] as Node3D).rotation.lerp(Vector3(0.0, 0.10, -flap_out), blend_k)
			if joints.has("WingOuterR"):
				(joints["WingOuterR"] as Node3D).rotation = (joints["WingOuterR"] as Node3D).rotation.lerp(Vector3(0.0, -0.10, flap_out), blend_k)
		else:
			var w_sway := cyc * 0.06 * move_w
			if joints.has("WingL"):
				(joints["WingL"] as Node3D).rotation = (joints["WingL"] as Node3D).rotation.lerp(Vector3(0.12, 0.46 + w_sway, 0.18), blend_k)
			if joints.has("WingR"):
				(joints["WingR"] as Node3D).rotation = (joints["WingR"] as Node3D).rotation.lerp(Vector3(0.12, -0.46 - w_sway, -0.18), blend_k)
			if joints.has("WingOuterL"):
				(joints["WingOuterL"] as Node3D).rotation = (joints["WingOuterL"] as Node3D).rotation.lerp(Vector3(0.0, 0.72, -0.22), blend_k)
			if joints.has("WingOuterR"):
				(joints["WingOuterR"] as Node3D).rotation = (joints["WingOuterR"] as Node3D).rotation.lerp(Vector3(0.0, -0.72, 0.22), blend_k)

	# 2. Weighty Pelvis Bob, Lateral Hip Roll, Spine Sway & S-Wave Tail Undulation
	if joints.has("Hips"):
		var h_node := joints["Hips"] as Node3D
		var bob_amp := (0.048 if is_quad else 0.072) * move_w * (1.0 + 0.35 * sprint_t)
		h_node.position.y = lerpf(h_node.position.y, base_hips_y - (0.5 - 0.5 * cyc2) * bob_amp, blend_k)
		h_node.rotation.z = lerpf(h_node.rotation.z, cyc * (0.038 if is_quad else 0.048) * move_w, blend_k)
	if joints.has("Torso"):
		var t_node := joints["Torso"] as Node3D
		var stomp_rear := sin(clampf(stomp_anim / 0.68, 0.0, 1.0) * PI) * 0.24 if is_sauropod else 0.0
		var pitch_rock := (sin(anim_phase + 0.6) * 0.032 * move_w if is_quad else (-0.04 * sprint_t * move_w)) + stomp_rear
		var spine_yaw := -cyc * (0.042 if is_quad else 0.032) * move_w
		t_node.rotation = t_node.rotation.lerp(Vector3(pitch_rock, spine_yaw, 0.0), blend_k)

	var swim_wave := 1.65 if (species_id == "spino" and is_in_water) else 1.0
	if joints.has("Tail1"):
		(joints["Tail1"] as Node3D).rotation.y = sin(anim_time * 1.9 + anim_phase) * (0.09 + 0.16 * move_w) * swim_wave
	if joints.has("Tail2"):
		(joints["Tail2"] as Node3D).rotation.y = sin(anim_time * 1.9 + anim_phase - 0.85) * (0.14 + 0.22 * move_w) * swim_wave
	if joints.has("Neck"):
		var head_bob := cyc2 * (0.026 if is_sauropod else 0.045) * move_w
		var browse_w := 1.0 if (is_sauropod and browse_timer > 0.0 and move_w < 0.25) else 0.0
		var neck_x := breathe - 0.06 * sprint_t * move_w + head_bob + sin(bite_anim * PI / 0.42) * 0.22 + browse_w * (0.12 + sin(anim_time * 1.4) * 0.05)
		var neck_y := (sin(anim_time * 0.85) * 0.14 * browse_w + sin(anim_time * 1.1) * 0.04 * (1.0 - browse_w)) if is_sauropod else 0.0
		(joints["Neck"] as Node3D).rotation = (joints["Neck"] as Node3D).rotation.lerp(Vector3(neck_x, neck_y, 0.0), blend_k)
	if joints.has("NeckMid"):
		var br_m := 1.0 if (is_sauropod and browse_timer > 0.0 and move_w < 0.25) else 0.0
		var nm_x := -0.08 * br_m + sin(anim_time * 2.1) * 0.07 * br_m + breathe * 0.8
		var nm_y := sin(anim_time * 0.85 - 0.55) * 0.16 * br_m + sin(anim_time * 1.1 - 0.6) * 0.05 * (1.0 - br_m)
		(joints["NeckMid"] as Node3D).rotation = (joints["NeckMid"] as Node3D).rotation.lerp(Vector3(nm_x, nm_y, 0.0), blend_k)
	if is_sauropod and joints.has("Head"):
		var br_h := 1.0 if (browse_timer > 0.0 and move_w < 0.25) else 0.0
		var hd_x := sin(anim_time * 3.0) * 0.13 * br_h
		(joints["Head"] as Node3D).rotation.x = lerpf((joints["Head"] as Node3D).rotation.x, hd_x, blend_k)
	if joints.has("Jaw"):
		var chew_open := absf(sin(anim_time * 3.8)) * 0.34 if (is_sauropod and browse_timer > 0.0 and move_w < 0.25) else 0.0
		var jaw_open := maxf(chew_open, sin(clampf(bite_anim / 0.42, 0.0, 1.0) * PI) * 0.58)
		(joints["Jaw"] as Node3D).rotation.x = -jaw_open

	# 3. 3-Segment Hindlimb & Forelimb Kinematics with Deep Knee, Hock, Elbow & Carpus Flexion!
	for side_i in 2:
		var tag := "L" if side_i == 0 else "R"
		if species_id == "pteranodon" and is_flying:
			if joints.has("Thigh" + tag):
				(joints["Thigh" + tag] as Node3D).rotation.x = lerpf((joints["Thigh" + tag] as Node3D).rotation.x, -0.82, blend_k)
			if joints.has("Shin" + tag):
				(joints["Shin" + tag] as Node3D).rotation.x = lerpf((joints["Shin" + tag] as Node3D).rotation.x, -0.35, blend_k)
			if joints.has("Foot" + tag):
				(joints["Foot" + tag] as Node3D).rotation.x = lerpf((joints["Foot" + tag] as Node3D).rotation.x, 0.45, blend_k)
			continue

		# Hindleg phase: Left = 0.0, Right = PI (0.5 cycle offset)
		var hind_phase := anim_phase + (0.0 if side_i == 0 else PI)
		var hg := _eval_limb_gait(hind_phase)
		var th_target := hg.x * hip_amp
		var sh_target := -hg.y * knee_amp
		var ft_target := hg.z * ankle_amp - th_target * 0.22

		if joints.has("Thigh" + tag):
			var th_n := joints["Thigh" + tag] as Node3D
			th_n.rotation.x = lerpf(th_n.rotation.x, th_target, blend_k)
		if joints.has("Shin" + tag):
			var sh_n := joints["Shin" + tag] as Node3D
			sh_n.rotation.x = lerpf(sh_n.rotation.x, sh_target, blend_k)
		if joints.has("Foot" + tag):
			var ft_n := joints["Foot" + tag] as Node3D
			ft_n.rotation.x = lerpf(ft_n.rotation.x, ft_target, blend_k)

		if is_quad:
			# True 4-beat lateral-sequence quadruped walk (0.25 cycle lead), shifting smoothly toward diagonal trot (0.44) at sprint!
			var front_lead := lerpf(0.26, 0.44, sprint_t) * TAU
			var front_phase := hind_phase + front_lead
			var fg := _eval_limb_gait(front_phase)
			var arm_amp := hip_amp * 0.92
			var fore_amp := knee_amp * 0.88
			var hand_amp := ankle_amp * 0.85

			var arm_target := fg.x * arm_amp
			# Flex carpus/forearm sharply backward (-rotation.x) during forward swing so front hooves lift high & arc forward!
			var fore_target := -fg.y * fore_amp
			var hand_target := -fg.z * hand_amp * 0.75 - arm_target * 0.18

			if joints.has("Arm" + tag):
				var ar_n := joints["Arm" + tag] as Node3D
				ar_n.rotation.x = lerpf(ar_n.rotation.x, arm_target, blend_k)
			if joints.has("Fore" + tag):
				var fo_n := joints["Fore" + tag] as Node3D
				fo_n.rotation.x = lerpf(fo_n.rotation.x, fore_target, blend_k)
			if joints.has("Hand" + tag):
				var hd_n := joints["Hand" + tag] as Node3D
				hd_n.rotation.x = lerpf(hd_n.rotation.x, hand_target, blend_k)
		else:
			var arm_sw := -hg.x * 0.22 * move_w + breathe * 1.4
			if joints.has("Arm" + tag):
				var ba_n := joints["Arm" + tag] as Node3D
				ba_n.rotation.x = lerpf(ba_n.rotation.x, arm_sw, blend_k)
			if joints.has("Fore" + tag):
				var bf_n := joints["Fore" + tag] as Node3D
				bf_n.rotation.x = lerpf(bf_n.rotation.x, 0.18 * move_w + absf(breathe) * 1.2, blend_k)
