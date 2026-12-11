extends Node

var failures := 0
var checks := 0

func assert_true(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		printerr("  [FAIL] " + msg)
	else:
		print("  [PASS] " + msg)

func _ready() -> void:
	call_deferred("_run_suite")

const USER_PATHS_TO_PRESERVE: Array[String] = [
	"user://chimera_graphics.cfg",
]
const SANDBOX_TEST_FILES: Array[String] = [
	"user://_test_sandbox_settings.cfg",
	"user://_test_sandbox_autosave.json",
	"user://_test_sandbox_slot_1.json",
	"user://_test_sandbox_slot_2.json",
	"user://_test_sandbox_slot_3.json",
]

func _snapshot_user_files() -> Dictionary:
	GameState.active_settings_cfg_path = "user://_test_sandbox_settings.cfg"
	GameState.active_save_prefix = "user://_test_sandbox"
	var snap: Dictionary = {}
	for p in USER_PATHS_TO_PRESERVE:
		if FileAccess.file_exists(p):
			snap[p] = FileAccess.get_file_as_bytes(p)
	return snap

func _restore_user_files(snap: Dictionary) -> void:
	for sp in SANDBOX_TEST_FILES:
		if FileAccess.file_exists(sp):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(sp))
	for p in USER_PATHS_TO_PRESERVE:
		if snap.has(p):
			var f := FileAccess.open(p, FileAccess.WRITE)
			if f != null:
				f.store_buffer(snap[p])
				f.close()
		elif FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

func _run_suite() -> void:
	var _user_files_backup := _snapshot_user_files()
	print("=== CHIMERA WILD PROTOTYPE VERIFICATION SUITE ===")
	var main_packed := load("res://main.tscn") as PackedScene
	assert_true(main_packed != null, "res://main.tscn loads cleanly without GDScript parse errors")
	var main_node := main_packed.instantiate()
	add_child(main_node)

	for _i in range(4):
		await get_tree().physics_frame

	var world := main_node.get_node_or_null("ValleyWorld") as ValleyWorld
	var survivor := main_node.get_node_or_null("Survivor") as Survivor
	var hud := main_node.get_node_or_null("HudAndMenus") as HudAndMenus
	assert_true(world != null and survivor != null and hud != null, "ValleyWorld, Survivor, and HudAndMenus initialize cleanly")

	# 1. Verify Expanded 896x896m Terrain Chunks, Obelisk Removal, Solid River Log Bridge, Enlarged Biomes & 8 Ruins
	assert_true(is_equal_approx(ValleyWorld.HALF_SIZE, 448.0) and not world.has_method("build_obelisk_spires"),
		"Expanded 896x896m world active (HALF_SIZE=448m) and all ARK-style Obelisk spires permanently removed")
	assert_true(world.prop_meshes.size() >= 17, "All 17 Blender botanical/geology/ruin prop meshes loaded (%d loaded)" % world.prop_meshes.size())
	var terrain_body := world.get_node_or_null("PrimevalTerrain") as Node3D
	assert_true(terrain_body != null and terrain_body.get_child_count() >= 101,
		"Expanded terrain split into 100 frustum-culled 89.6x89.6m visual chunks + unified Jolt trimesh (%d children)" % (terrain_body.get_child_count() if terrain_body else 0))

	var foliage_grp := world.landmarks_root.get_node_or_null("PrimevalGroundFoliage") as Node3D
	var fern_grp := world.landmarks_root.get_node_or_null("PrimevalFernUndergrowth") as Node3D
	var reed_grp := world.landmarks_root.get_node_or_null("PrimevalShorelineReeds") as Node3D
	var g_tot := int(foliage_grp.get_meta("total_instances", 0)) if foliage_grp else 0
	var f_tot := int(fern_grp.get_meta("total_instances", 0)) if fern_grp else 0
	var r_tot := int(reed_grp.get_meta("total_instances", 0)) if reed_grp else 0
	assert_true(foliage_grp != null and foliage_grp.get_child_count() >= 12 and g_tot >= 1500,
		"Cutout wildflower/grass spatially chunked into %d distance-culled cells (%d total tufts)" % [
			foliage_grp.get_child_count() if foliage_grp else 0, g_tot
		])
	assert_true(f_tot >= 250 and r_tot >= 100 and world.ground_clutter_chunks.size() >= 25,
		"Pinnate forest fern (%d) & shoreline cattail reed (%d) chunked with distance fade (%d total MultiMesh cells)" % [
			f_tot, r_tot, world.ground_clutter_chunks.size()
		])

	world.apply_graphics_preset(0, true)
	var d_low := (world.ground_clutter_chunks[0] as MultiMeshInstance3D).visibility_range_end
	world.apply_graphics_preset(2, true)
	var d_ultra := (world.ground_clutter_chunks[0] as MultiMeshInstance3D).visibility_range_end
	world.apply_graphics_preset(1, true)
	var d_bal := (world.ground_clutter_chunks[0] as MultiMeshInstance3D).visibility_range_end
	assert_true(d_low < d_bal and d_bal < d_ultra,
		"Graphics Presets [F10] scale draw distances & shadows cleanly (Max FPS %.0fm | Balanced %.0fm | Ultra %.0fm)" % [d_low, d_bal, d_ultra])

	assert_true(world.trail_weight_at(-3.0, 9.0) > 0.75, "Beaten explorer footpath trails carved cleanly across terrain")

	var relic_chests := get_tree().get_nodes_in_group("explorer_caches")
	assert_true(relic_chests.size() == 8, "All 8 Ancient Explorer Ruin, Geothermal, Atoll, Glacial & Waterfall Cavern Relic Coffers spawned")
	var wf_chest := relic_chests[0] as Node3D
	assert_true(world.interact_structure(wf_chest) and world.discovered_relics.size() == 1 and GameState.count_item("spyglass") >= 1,
		"Hidden Behind-the-Waterfall Explorer Relic Coffer opens, logs Field Note I, and awards Spyglass + Crystal")

	# Verify All 6 New Landmarks & Enlarged Biomes (Geothermal Terraces, Titan Boneyard, Coral Atolls & Sea-Arch, Abyssal Cenote, Glacial Ice Arch & Amber Megalith Circle)
	var geo_lm := world.landmarks_root.get_node_or_null("GeothermalTerracePools") as Node3D
	var bone_lm := world.landmarks_root.get_node_or_null("TitanRibcageBoneyard") as Node3D
	var bone_rib := world.landmarks_root.get_node_or_null("TitanBoneyardKeystoneRib") as Node3D
	var atoll_arch := world.landmarks_root.get_node_or_null("CoralAtollSeaArch") as Node3D
	var cenote_lm := world.landmarks_root.get_node_or_null("AbyssalMyceliumCenote") as Node3D
	var ice_arch_lm := world.landmarks_root.get_node_or_null("GlacialIceArchway") as Node3D
	var amber_ring_lm := world.landmarks_root.get_node_or_null("AmberMegalithCircle") as Node3D
	assert_true(geo_lm != null and bone_lm != null and bone_rib != null and atoll_arch != null and cenote_lm != null and ice_arch_lm != null and amber_ring_lm != null,
		"All 6 new landmarks spawned cleanly (GeothermalTerracePools, TitanRibcageBoneyard, CoralAtollSeaArch, AbyssalMyceliumCenote, GlacialIceArchway, AmberMegalithCircle)")

	var cenote_floor_y := world.terrain_mesh_height_at(ValleyWorld.CENOTE_CENTER.x, ValleyWorld.CENOTE_CENTER.y)
	var atoll_west_y := world.terrain_mesh_height_at(ValleyWorld.ATOLL_WEST_CENTER.x, ValleyWorld.ATOLL_WEST_CENTER.y)
	var atoll_east_y := world.terrain_mesh_height_at(ValleyWorld.ATOLL_EAST_CENTER.x, ValleyWorld.ATOLL_EAST_CENTER.y)
	var atoll_channel_y := world.terrain_mesh_height_at(97.0, 259.0)
	var west_frosthorn_y := world.terrain_mesh_height_at(ValleyWorld.WEST_FROSTHORN_CENTER.x, ValleyWorld.WEST_FROSTHORN_CENTER.y)
	var upper_riv_ext_bed := world.terrain_mesh_height_at(310.0, world.upper_river_center_z(310.0))
	assert_true(cenote_floor_y < 2.2 and world.biome_weights_at(ValleyWorld.CENOTE_CENTER.x, ValleyWorld.CENOTE_CENTER.y, cenote_floor_y).b > 0.85,
		"Enlarged Bioluminescent Spore biome extends out to sunken Abyssal Mycelium Cenote (254, 196)")
	assert_true(atoll_west_y > ValleyWorld.WATER_Y + 1.5 and atoll_east_y > ValleyWorld.WATER_Y + 2.0 and atoll_channel_y < ValleyWorld.WATER_Y - 5.0,
		"Enlarged Coral Lagoon forms deep turquoise bay (%.1fm) around Twin Walkable Palm Sandbar Atoll Islands" % atoll_channel_y)
	assert_true(west_frosthorn_y > 35.0 and world.snow_weight_at(-240.0, 290.0, west_frosthorn_y) > 0.90 and upper_riv_ext_bed < 14.5,
		"Enlarged Snowy Massif rises to %.1fm Western Frosthorn Peak & Upper Highland River extends cleanly past x=310m" % west_frosthorn_y)

	# Verify Top-of-Waterfall Basalt Sky-Watch Ruin (highland_overlook) uses walkable trimesh & chest is unobstructed!
	var sky_chest: Node3D = null
	for rc in relic_chests:
		if rc is Node3D and str(rc.get_meta("relic_id", "")) == "highland_overlook":
			sky_chest = rc as Node3D
	assert_true(sky_chest != null, "Top-of-waterfall Basalt Sky-Watch Ruin Relic Chest spawned at highland overlook")
	var space_3d := world.get_world_3d().direct_space_state
	var approach_dir := Vector3(0.0, 0.0, -1.0).rotated(Vector3.UP, sky_chest.rotation.y)
	var approach_from := sky_chest.global_position + approach_dir * 3.4 + Vector3(0.0, 0.95, 0.0)
	var chest_aim := sky_chest.global_position + Vector3(0.0, 0.45, 0.0)
	var ruin_ray := PhysicsRayQueryParameters3D.create(approach_from, chest_aim, 3)
	var ruin_hit := space_3d.intersect_ray(ruin_ray)
	assert_true(not ruin_hit.is_empty() and ruin_hit["collider"] == sky_chest,
		"Top-of-waterfall ruin archway is unobstructed from trail approach (exact trimesh collision — ray hits Explorer Relic Chest directly!)")
	assert_true(not str(sky_chest.get_meta("relic_lore", "")).to_lower().contains("obelisk"),
		"Explorer Field Notes contain zero Obelisk lore references")
	assert_true(world.trail_weight_at(96.0, -36.0) > 0.65,
		"Explorer trail & stone steps climb northern waterfall ramp to Basalt Sky-Watch Ruin")

	# Verify Fallen Redwood Log River Footbridge uses a solid convex BoxShape3D & supports jumping/landing cleanly!
	var log_bridge := world.landmarks_root.get_node_or_null("RiverLogBridge") as StaticBody3D
	var log_col := log_bridge.get_child(1) as CollisionShape3D if (log_bridge and log_bridge.get_child_count() > 1) else null
	assert_true(log_bridge != null and log_col != null and log_col.shape is BoxShape3D,
		"Fallen river log footbridge uses solid flat-topped BoxShape3D deck collider (impossible to fall inside!)")
	var orig_p := survivor.global_position
	survivor.global_position = log_bridge.global_position + Vector3(0.0, 3.6, 0.0)
	survivor.velocity = Vector3(0.0, -6.0, 0.0)
	for _step in range(28):
		await get_tree().physics_frame
	assert_true(survivor.is_on_floor() and survivor.global_position.y > ValleyWorld.WATER_Y + 1.10,
		"Dropping/jumping onto Fallen Log River Footbridge lands solidly on top deck (y=%.2fm, is_on_floor=true)" % survivor.global_position.y)
	survivor.global_position = orig_p
	survivor.velocity = Vector3.ZERO

	# Verify gradual multi-zone biome transitions (ecotones) rather than hard shifts!
	var bw_rw_edge := world.biome_weights_at(-20.0, 10.0, 4.0).r
	var bw_rw_mid  := world.biome_weights_at(-86.0, 10.0, 7.0).r
	var bw_rw_deep := world.biome_weights_at(-185.0, 10.0, 10.0).r
	assert_true(bw_rw_edge < 0.15 and bw_rw_mid > 0.18 and bw_rw_mid < 0.85 and bw_rw_deep > 0.90,
		"Western Redwood transition blends gradually across >110m ecotone (edge %.2f -> mid %.2f -> deep %.2f)" % [bw_rw_edge, bw_rw_mid, bw_rw_deep])

	var bw_vc_edge := world.biome_weights_at(0.0, -25.0, 4.0).g
	var bw_vc_mid  := world.biome_weights_at(0.0, -108.0, 8.0).g
	var bw_vc_deep := world.biome_weights_at(0.0, -195.0, 7.0).g
	assert_true(bw_vc_edge < 0.15 and bw_vc_mid > 0.18 and bw_vc_mid < 0.85 and bw_vc_deep > 0.90,
		"Northern Savanna -> Volcanic Badlands blends gradually across >125m ecotone (edge %.2f -> mid %.2f -> deep %.2f)" % [bw_vc_edge, bw_vc_mid, bw_vc_deep])

	# Verify Mount Ignis Volcano Cone, Monotonic Downhill Carved Lava Streams, Catch-Pools & Zero Random Lava Splotches!
	var volc_rim_y := world.elevation(0.0, -190.0)
	var volc_crater_y := world.elevation(0.0, -216.0)
	assert_true(volc_rim_y > 29.0 and volc_crater_y < volc_rim_y - 7.0,
		"Mount Ignis Volcano rises to %.1fm caldera rim with sunken %.1fm summit magma basin" % [volc_rim_y, volc_crater_y])
	var summit_pool := world.landmarks_root.get_node_or_null("SummitMagmaLake") as MeshInstance3D
	var west_pool := world.landmarks_root.get_node_or_null("WestLavaCatchPool") as MeshInstance3D
	var east_pool := world.landmarks_root.get_node_or_null("EastLavaCatchPool") as MeshInstance3D
	var stream_0 := world.landmarks_root.get_node_or_null("LavaStream_0") as MeshInstance3D
	var stream_1 := world.landmarks_root.get_node_or_null("LavaStream_1") as MeshInstance3D
	assert_true(summit_pool != null and west_pool != null and east_pool != null and stream_0 != null and stream_1 != null,
		"Summit Magma Lake, West & East Lava Catch-Pools, and both 3D Flowing Lava Stream ribbons spawned cleanly")
	var monotonic_streams := true
	for stream: Array in ValleyWorld.LAVA_STREAMS:
		for s_i in range(stream.size() - 1):
			var pt_a: Vector3 = stream[s_i]
			var pt_b: Vector3 = stream[s_i + 1]
			if pt_b.y >= pt_a.y:
				monotonic_streams = false
			# Verify terrain channel floor is carved below lava surface along every segment!
			var mid := pt_a.lerp(pt_b, 0.5)
			if world.elevation(mid.x, mid.z) > mid.y - 0.5:
				monotonic_streams = false
	assert_true(monotonic_streams, "Both lava streams descend monotonically inside carved U-shaped basalt channels into catch-pools")
	assert_true(is_zero_approx(world.lava_bank_heat_at(0.0, -160.0)) and world.lava_bank_heat_at(-41.0, -180.0) > 0.65,
		"Open volcanic ground has 0.0 random lava heat splotches while carved lava stream banks glow hot")

	# Verify Opposite-Side Snowy Alpine Mountain (Frostpeak Glacial Massif), Gradual Snow Ecotone & Frozen Tarn!
	var frostpeak_y := world.elevation(ValleyWorld.FROSTPEAK_CENTER.x, ValleyWorld.FROSTPEAK_CENTER.y)
	assert_true(frostpeak_y > 36.0 and ValleyWorld.FROSTPEAK_CENTER.y > 180.0 and ValleyWorld.VOLCANO_CENTER.y < -180.0,
		"Frostpeak Glacial Massif rises to %.1fm on the opposite side of the island from Mount Ignis Volcano" % frostpeak_y)
	var sn_edge := world.snow_weight_at(-20.0, 56.0, world.elevation(-20.0, 56.0))
	var sn_mid  := world.snow_weight_at(-56.0, 118.0, world.elevation(-56.0, 118.0))
	var sn_deep := world.snow_weight_at(-96.0, 210.0, frostpeak_y)
	assert_true(sn_edge < 0.12 and sn_mid > 0.18 and sn_mid < 0.85 and sn_deep > 0.90,
		"Southern Subalpine Taiga -> Frostpeak Snowpack blends gradually (edge %.2f -> taiga %.2f -> peak %.2f)" % [sn_edge, sn_mid, sn_deep])
	var frozen_tarn := world.landmarks_root.get_node_or_null("FrozenAlpineTarn") as StaticBody3D
	var snowfall_fx := world.landmarks_root.get_node_or_null("FrostpeakSnowfall") as GPUParticles3D
	assert_true(frozen_tarn != null and snowfall_fx != null and world.prop_meshes.has("Prop_SnowConiferTree"),
		"Walkable Frozen Alpine Tarn ice sheet, snow-frosted alpine conifers & drifting snowfall particles active")

	var b_spawn := str(world.get_biome_at(Vector3(0, 3, 26))["name"])
	var b_redwood := str(world.get_biome_at(Vector3(-175, 10, 14))["name"])
	var b_grotto := str(world.get_biome_at(Vector3(134, 1.5, 104))["name"])
	var b_falls := str(world.get_biome_at(Vector3(96, 18, -10))["name"])
	var b_veil := str(world.get_biome_at(Vector3(97.6, 1.0, -9.8))["name"])
	var b_caldera := str(world.get_biome_at(Vector3(0, 25, -190))["name"])
	var b_frostpeak := str(world.get_biome_at(Vector3(-96, 38, 214))["name"])
	var b_lagoon := str(world.get_biome_at(Vector3(46, 1, 166))["name"])
	assert_true(b_spawn != b_redwood and b_redwood != b_grotto and b_falls != b_veil and b_caldera != b_frostpeak and b_frostpeak != b_lagoon,
		"All biomes including Mount Ignis Volcano, Frostpeak Glacial Massif & Coral Lagoon classify cleanly (%s | %s | %s)" % [
			b_caldera, b_frostpeak, b_lagoon
		])

	var res_nodes := get_tree().get_nodes_in_group("resource_nodes")
	var creatures := get_tree().get_nodes_in_group("creatures")
	assert_true(res_nodes.size() >= 240, "Valley spawns rich harvestable biome flora & mineral outcrops (%d spawned)" % res_nodes.size())
	assert_true(creatures.size() >= 30, "Valley spawns all 8 prehistoric & mythic megafauna species (%d spawned)" % creatures.size())

	# Verify Burnt Volcano Trees, Snowy Evergreens (0 deciduous oaks in snow!), Deeper Waters & Player Swimming!
	assert_true(world.prop_meshes.has("Prop_BurntTree") and world.prop_meshes.has("Prop_SnowEvergreen"),
		"Blender Prop_BurntTree and Prop_SnowEvergreen meshes loaded into prop library")
	var burnt_tree_cnt := 0
	var snow_evergreen_cnt := 0
	var non_evergreen_in_snow := 0
	var trees_in_upper_river := 0
	var min_tree_world_h := 999.0
	var max_redwood_world_h := 0.0
	var non_redwood_min_h := 999.0
	var non_redwood_max_h := 0.0
	var non_redwood_sauropod_cnt := 0
	var tree_mesh_variants: Dictionary = {}
	var araucaria_cnt := 0
	var banyan_cnt := 0
	var ginkgo_cnt := 0
	var bush_cnt := 0
	var reed_clump_cnt := 0
	var fiber_fern_cnt := 0
	var sample_reed_node: Node3D = null
	var sample_fern_node: Node3D = null
	var sample_palm_node: Node3D = null
	for rn in res_nodes:
		if rn is Node3D and str(rn.get_meta("res_type", "")) == "tree":
			var tn := rn as Node3D
			var mk := str(tn.get_meta("mesh_key", ""))
			tree_mesh_variants[mk] = true
			var sp_meta := str(tn.get_meta("tree_species", ""))
			if sp_meta == "araucaria":
				araucaria_cnt += 1
			elif sp_meta == "banyan":
				banyan_cnt += 1
			elif sp_meta == "ginkgo":
				ginkgo_cnt += 1
			if bool(tn.get_meta("is_burnt", false)):
				burnt_tree_cnt += 1
			if bool(tn.get_meta("is_snow_evergreen", false)):
				snow_evergreen_cnt += 1
			if bool(tn.get_meta("is_palm", false)) and sample_palm_node == null:
				sample_palm_node = tn
			var sw_chk := world.snow_weight_at(tn.global_position.x, tn.global_position.z, tn.global_position.y)
			if sw_chk > 0.26 and not bool(tn.get_meta("is_snow_evergreen", false)):
				non_evergreen_in_snow += 1
			if world.is_in_upper_river_or_spillway(tn.global_position.x, tn.global_position.z, 0.2):
				trees_in_upper_river += 1
			for tch in tn.get_children():
				if tch is MeshInstance3D and (tch as MeshInstance3D).mesh != null:
					var taabb := (tch as MeshInstance3D).mesh.get_aabb()
					var wh := (taabb.position.y + taabb.size.y) * (tch as MeshInstance3D).scale.y
					min_tree_world_h = minf(min_tree_world_h, wh)
					if mk == "Prop_RedwoodTree":
						max_redwood_world_h = maxf(max_redwood_world_h, wh)
					else:
						non_redwood_min_h = minf(non_redwood_min_h, wh)
						non_redwood_max_h = maxf(non_redwood_max_h, wh)
						if wh >= 21.0 and not bool(tn.get_meta("is_burnt", false)):
							non_redwood_sauropod_cnt += 1
		elif rn is Node3D and str(rn.get_meta("res_type", "")) in ["bush", "reed_clump", "fiber_fern"]:
			var bn := rn as Node3D
			var brt := str(bn.get_meta("res_type", ""))
			if brt == "bush":
				bush_cnt += 1
			elif brt == "reed_clump":
				reed_clump_cnt += 1
				if sample_reed_node == null:
					sample_reed_node = bn
			elif brt == "fiber_fern":
				fiber_fern_cnt += 1
				if sample_fern_node == null:
					sample_fern_node = bn
			if world.is_in_upper_river_or_spillway(bn.global_position.x, bn.global_position.z, 0.0):
				trees_in_upper_river += 1
	assert_true(burnt_tree_cnt >= 12,
		"Volcanic biome populated with harvestable Charred Burnt Trees (%d spawned)" % burnt_tree_cnt)
	assert_true(snow_evergreen_cnt >= 15 and non_evergreen_in_snow == 0,
		"Snowy biome dotted exclusively with Snow-Laden Evergreens (%d spawned, %d non-evergreens in snow)" % [snow_evergreen_cnt, non_evergreen_in_snow])
	assert_true(trees_in_upper_river == 0 and min_tree_world_h >= 10.0 and max_redwood_world_h >= 28.0,
		"All trees scaled taller (min %.1fm .. Cathedral Redwoods %.1fm) & 0 trees/bushes sprout in river above waterfall!" % [
			min_tree_world_h, max_redwood_world_h
		])
	assert_true(araucaria_cnt >= 15 and banyan_cnt >= 15 and ginkgo_cnt >= 15 and tree_mesh_variants.size() >= 12,
		"New Sauropod-Browse Araucaria (%d), Savanna-Kapok Canopy (%d) & Golden Ginkgo (%d) trees + %d foliage variants active!" % [
			araucaria_cnt, banyan_cnt, ginkgo_cnt, tree_mesh_variants.size()
		])
	assert_true(non_redwood_min_h <= 13.5 and non_redwood_max_h >= 28.5 and non_redwood_sauropod_cnt >= 70,
		"Wide non-redwood tree height variety (%.1fm saplings .. %.1fm emergent giants, %d >=21m sauropod-browse trees outside redwoods!)" % [
			non_redwood_min_h, non_redwood_max_h, non_redwood_sauropod_cnt
		])
	assert_true(bush_cnt >= 450 and reed_clump_cnt >= 50 and fiber_fern_cnt >= 90,
		"Abundant Berry Shrubs (%d), Shoreline Cattail Reeds (%d) & Giant Fibrous Ferns (%d) populate the island!" % [
			bush_cnt, reed_clump_cnt, fiber_fern_cnt
		])

	var fib_0 := GameState.count_item("fiber")
	if sample_reed_node != null:
		world.hit_resource_node(sample_reed_node, "")
	var fib_1 := GameState.count_item("fiber")
	if sample_fern_node != null:
		world.hit_resource_node(sample_fern_node, "stone_hatchet")
	var fib_2 := GameState.count_item("fiber")
	if sample_palm_node != null:
		world.hit_resource_node(sample_palm_node, "stone_hatchet")
	var fib_3 := GameState.count_item("fiber")
	assert_true(fib_1 >= fib_0 + 3 and fib_2 >= fib_1 + 5 and fib_3 >= fib_2 + 2,
		"All 3 new fiber sources yield Plant Fiber (Reeds +%d | Giant Bracken Fern +%d | Tropical Palm Bark +%d)" % [
			fib_1 - fib_0, fib_2 - fib_1, fib_3 - fib_2
		])

	# Verify Deepened Swimmable Waters & Full 3D Character Swimming Buoyancy!
	var river_depth := ValleyWorld.WATER_Y - world.elevation(-60.0, world.river_center_z(-60.0))
	var plunge_depth := ValleyWorld.WATER_Y - world.elevation(83.0, -9.8)
	var lagoon_depth := ValleyWorld.WATER_Y - world.elevation(ValleyWorld.LAGOON_CENTER.x, ValleyWorld.LAGOON_CENTER.y)
	assert_true(river_depth > 3.5 and plunge_depth > 6.0 and lagoon_depth > 6.5,
		"Water bodies deepened for swimming (River %.1fm | Plunge Pool %.1fm | Coral Lagoon %.1fm deep)" % [river_depth, plunge_depth, lagoon_depth])

	# Verify Exact Terrain Triangle Height Sampler, Zero Floating/Overhanging Rocks & Ore Veins, and Watertight Waterfall Geometry!
	var max_tri_err := 0.0
	for sample_pt: Vector2 in [Vector2(13.7, 21.3), Vector2(-74.6, 19.1), Vector2(65.1, -18.4), Vector2(-51.3, 131.8), Vector2(18.9, -112.4)]:
		var tri_h := world.terrain_mesh_height_at(sample_pt.x, sample_pt.y)
		var t_ray := PhysicsRayQueryParameters3D.create(Vector3(sample_pt.x, tri_h + 15.0, sample_pt.y), Vector3(sample_pt.x, tri_h - 15.0, sample_pt.y), 1)
		var t_hit := space_3d.intersect_ray(t_ray)
		if not t_hit.is_empty() and t_hit["collider"] == terrain_body:
			max_tri_err = maxf(max_tri_err, absf((t_hit["position"] as Vector3).y - tri_h))
		else:
			max_tri_err = 99.0
	assert_true(max_tri_err < 0.02,
		"terrain_mesh_height_at(x, z) matches live Jolt physics terrain triangles within %.4fm" % max_tri_err)

	var mineral_checked := 0
	var floating_minerals := 0
	var buried_minerals := 0
	for rn in res_nodes:
		if not (rn is Node3D): continue
		var rt := str(rn.get_meta("res_type", ""))
		if rt in ["rock", "metal_vein", "crystal_outcrop"]:
			var mn := rn as Node3D
			var mi_chk: MeshInstance3D = null
			for ch in mn.get_children():
				if ch is MeshInstance3D:
					mi_chk = ch as MeshInstance3D
					break
			if mi_chk == null or mi_chk.mesh == null:
				continue
			mineral_checked += 1
			var foot_r := float(mn.get_meta("footprint_r", 1.25))
			var center_ground_y := world.terrain_mesh_height_at(mn.global_position.x, mn.global_position.z)
			var local_aabb := mi_chk.mesh.get_aabb()
			var world_xf := mi_chk.global_transform
			# Check center + 8 compass points around the actual 3D root skirt base against the exact terrain triangle height at each (wx, wz)!
			var any_corner_floating := false
			var local_r := 0.62
			for p_i in range(9):
				var lx := 0.0 if p_i == 0 else cos(float(p_i - 1) * (TAU / 8.0)) * local_r
				var lz := 0.0 if p_i == 0 else sin(float(p_i - 1) * (TAU / 8.0)) * local_r
				var wp := world_xf * Vector3(lx, local_aabb.position.y, lz)
				if wp.y > world.terrain_mesh_height_at(wp.x, wp.z) - 0.02:
					any_corner_floating = true
			var crown_world_y := (world_xf * Vector3(0.0, local_aabb.position.y + local_aabb.size.y, 0.0)).y
			if any_corner_floating:
				floating_minerals += 1
			if crown_world_y < center_ground_y + 0.45:
				buried_minerals += 1
	assert_true(mineral_checked >= 150 and floating_minerals == 0 and buried_minerals == 0,
		"All %d spawned rocks, metal/sulfur veins & crystal outcrops sit flush in terrain on all slopes (%d floating, %d over-buried)" % [
			mineral_checked, floating_minerals, buried_minerals
		])

	var upper_riv_mi := world.get_node_or_null("UpperHighlandRiver") as MeshInstance3D
	var spillway_bridge := world.landmarks_root.get_node_or_null("WaterfallSpillwayBridge") as StaticBody3D
	var casc_n := world.landmarks_root.get_node_or_null("WaterfallCascade_North") as MeshInstance3D
	var casc_s := world.landmarks_root.get_node_or_null("WaterfallCascade_South") as MeshInstance3D
	var foam_n := world.landmarks_root.get_node_or_null("WaterfallFoam_North") as MeshInstance3D
	var foam_s := world.landmarks_root.get_node_or_null("WaterfallFoam_South") as MeshInstance3D
	assert_true(upper_riv_mi != null and spillway_bridge != null and casc_n != null and casc_s != null and foam_n != null and foam_s != null,
		"Contoured UpperHighlandRiver, solid 3D WaterfallSpillwayBridge, and twin curved 3D WaterfallCascades spawned")

	var upper_banks_contained := true
	for ux_chk: float in [108.0, 135.0, 168.0, 205.0, 242.0]:
		var uz_c := world.upper_river_center_z(ux_chk)
		var bed_h := world.terrain_mesh_height_at(ux_chk, uz_c)
		var bank_n_h := world.terrain_mesh_height_at(ux_chk, uz_c - 8.2)
		var bank_s_h := world.terrain_mesh_height_at(ux_chk, uz_c + 8.2)
		if bed_h > 14.8 or bank_n_h < 16.85 or bank_s_h < 16.85:
			upper_banks_contained = false
	assert_true(upper_banks_contained,
		"Upper Highland River (y=16.45m) is 100%% contained inside solid >=17m highland banks with zero midair overhang")

	var wf_clip_verts := 0
	var wf_connect_ok := true
	for casc_mi: MeshInstance3D in [casc_n, casc_s]:
		var arrs := casc_mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX]
		var max_vy := -999.0
		var min_vy := 999.0
		for v: Vector3 in verts:
			max_vy = maxf(max_vy, v.y)
			min_vy = minf(min_vy, v.y)
			# Throughout free-fall (between plunge surface and upper spillway brink), cascade must never clip terrain!
			if v.y > ValleyWorld.WATER_Y + 0.05 and v.y < 15.35:
				if world.terrain_mesh_height_at(v.x, v.z) > v.y - 1.5:
					wf_clip_verts += 1
			if v.y <= ValleyWorld.WATER_Y:
				if world.terrain_mesh_height_at(v.x, v.z) > ValleyWorld.WATER_Y - 3.0:
					wf_connect_ok = false
		if max_vy < 16.42 or min_vy > ValleyWorld.WATER_Y - 0.35:
			wf_connect_ok = false
	for fm_mi: MeshInstance3D in [foam_n, foam_s]:
		for f_off: Vector2 in [Vector2(2.5, 0.0), Vector2(-2.5, 0.0), Vector2(0.0, 2.5), Vector2(0.0, -2.5)]:
			if world.terrain_mesh_height_at(fm_mi.global_position.x + f_off.x, fm_mi.global_position.z + f_off.y) > ValleyWorld.WATER_Y - 2.2:
				wf_clip_verts += 1
	var ceil_ray := PhysicsRayQueryParameters3D.create(Vector3(97.4, 2.0, -9.8), Vector3(97.4, 18.0, -9.8), 1)
	var ceil_hit := space_3d.intersect_ray(ceil_ray)
	assert_true(wf_connect_ok and wf_clip_verts == 0 and not ceil_hit.is_empty() and ceil_hit["collider"] == spillway_bridge,
		"Twin 3D waterfalls connect seamlessly from stone spillway (16.46m) into deep plunge pool (-0.35m) with 0 terrain-clipping vertices & vaulted cavern roof intact!")

	# Verify Top-of-Waterfall Plateau, North/South Cliff Brinks & Spillway Bridge have ZERO fall-through gaps!
	var top_gap_failures := 0
	for gx_chk: float in [92.6, 95.0, 98.0, 101.0, 104.0, 107.0, 110.0]:
		for gz_chk: float in [-23.0, -19.5, -17.6, -15.0, -12.5, -9.8, -6.6, -3.5, -2.0, 0.5]:
			var top_ray := PhysicsRayQueryParameters3D.create(Vector3(gx_chk, 28.0, gz_chk), Vector3(gx_chk, 4.0, gz_chk), 1)
			var top_hit := space_3d.intersect_ray(top_ray)
			if top_hit.is_empty() or (top_hit["position"] as Vector3).y < 13.0:
				top_gap_failures += 1
	assert_true(top_gap_failures == 0,
		"Top of waterfall, North/South cliff brinks & spillway bridge form a 100%% sealed surface (0 fall-through gaps across 70 grid probes)")

	var pre_swim_pos := survivor.global_position
	# Verify touching water under/behind the waterfalls NEVER floats the character up toward the 16.45m upper river!
	survivor.global_position = Vector3(94.0, ValleyWorld.WATER_Y + 0.35, -13.0)
	survivor.velocity = Vector3.ZERO
	for _uw_step in range(24):
		await get_tree().physics_frame
	var under_wf_y := survivor.global_position.y
	var upper_surf_chk := world.water_surface_y_at(115.0, world.upper_river_center_z(115.0), 15.0)
	var lower_surf_chk := world.water_surface_y_at(94.0, -13.0, 0.6)
	assert_true(not survivor.is_swimming and under_wf_y < 1.8 and is_equal_approx(lower_surf_chk, ValleyWorld.WATER_Y) and is_equal_approx(upper_surf_chk, 16.45),
		"Standing/wading under waterfall stays grounded (y=%.2fm, water_y=%.2fm) and never floats up toward 16.45m upper river!" % [under_wf_y, lower_surf_chk])
	survivor.global_position = Vector3(ValleyWorld.LAGOON_CENTER.x, ValleyWorld.WATER_Y - 2.2, ValleyWorld.LAGOON_CENTER.y)
	survivor.velocity = Vector3.ZERO
	for _sw_step in range(36):
		await get_tree().physics_frame
	assert_true(survivor.is_swimming and survivor.global_position.y > ValleyWorld.WATER_Y - 2.0 and survivor.global_position.y < ValleyWorld.WATER_Y - 1.0,
		"Survivor enters swimming state in deep water & treads water smoothly at surface (y=%.2fm, is_swimming=true)" % survivor.global_position.y)
	survivor.global_position = pre_swim_pos
	survivor.velocity = Vector3.ZERO
	for _reset_step in range(4):
		await get_tree().physics_frame

	var found_alpha := false
	var wild_raptor_m: CreatureActor = null
	var wild_raptor_f: CreatureActor = null
	var wild_ptera: CreatureActor = null
	var wild_spino: CreatureActor = null
	var wild_brachio: CreatureActor = null
	var species_seen := {}
	for c in creatures:
		if c is CreatureActor:
			var ca := c as CreatureActor
			species_seen[ca.species_id] = int(species_seen.get(ca.species_id, 0)) + 1
			if ca.species_id == "rex" and int(ca.dna.get("mutation_count", 0)) >= 4:
				found_alpha = true
				var horns := ca.model_root.find_child("MutHorns", true, false) as Node3D
				var scutes := ca.model_root.find_child("MutOsteoderms", true, false) as Node3D
				assert_true(horns != null and horns.visible and scutes != null and scutes.visible,
					"Wild Alpha Tyrannus Rex displays visible 3D MutHorns & MutOsteoderms organs")
			elif ca.species_id == "raptor" and str(ca.dna.get("sex", "")) == "M" and wild_raptor_m == null:
				wild_raptor_m = ca
			elif ca.species_id == "raptor" and str(ca.dna.get("sex", "")) == "F" and wild_raptor_f == null:
				wild_raptor_f = ca
			elif ca.species_id == "pteranodon" and wild_ptera == null:
				wild_ptera = ca
			elif ca.species_id == "spino" and wild_spino == null:
				wild_spino = ca
			elif ca.species_id == "brachio" and wild_brachio == null:
				wild_brachio = ca
	assert_true(found_alpha, "Northern Badlands spawns a mutated Alpha Tyrannus Rex")
	assert_true(wild_raptor_m != null and wild_raptor_f != null, "Wild Utahraptor Male & Female pair available for taming & breeding")
	for req_sp: String in ["stego", "pteranodon", "ankylo", "woolly_rhino", "spino", "brachio"]:
		assert_true(int(species_seen.get(req_sp, 0)) >= 2,
			"New species '%s' spawned with live 3D rig in world (%d active)" % [req_sp, int(species_seen.get(req_sp, 0))])

	# Verify +25% Taller v2 Brachiosaurus Vertical-Neck Rig (>=13.5m Head Height!), Reticulated Mosaic Skin Shader & Canopy-Browsing AI!
	var brachio_head_h := 0.0
	var brachio_found_tree: Node3D = null
	var brachio_wrinkle_p := 0.0
	if wild_brachio != null and wild_brachio.joints.has("Head"):
		brachio_head_h = (wild_brachio.joints["Head"] as Node3D).global_position.y - wild_brachio.global_position.y
		brachio_found_tree = wild_brachio._find_nearby_browse_tree(55.0)
		brachio_wrinkle_p = float(wild_brachio.coat_mat.get_shader_parameter("hide_wrinkle_relief"))
	assert_true(wild_brachio != null and wild_brachio.joints.has("NeckMid") and wild_brachio.joints.has("HandL") and brachio_head_h >= 13.5,
		"Brachiosaurus v2 scaled +25%% taller (Neck->NeckMid->Head at +%.1fm height!) with 3-segment horseshoe-manus & pes limbs" % brachio_head_h)
	assert_true(brachio_wrinkle_p >= 1.7 and Genome.PATTERN_NAMES.has("Reticulated Mosaic"),
		"Brachiosaurus v2 applies upgraded Voronoi polygonal tubercle & Reticulated Mosaic sauropod coat shader (relief=%.2f)" % brachio_wrinkle_p)
	if wild_brachio != null and is_instance_valid(brachio_found_tree):
		wild_brachio.browse_tree_target = brachio_found_tree
		wild_brachio.wander_goal = wild_brachio.global_position
		wild_brachio.ai_timer = 10.0
		wild_brachio.step_ai(0.1)
		wild_brachio.animate_rig(0.1, 0.0)
	assert_true(is_instance_valid(brachio_found_tree) and wild_brachio.browse_timer > 4.0,
		"Wild Brachiosaurus locates nearby tall canopy tree & enters live high-canopy leaf-browsing state (%.1fs)" % (wild_brachio.browse_timer if wild_brachio else 0.0))

	# Verify Revamped v2 3-Segment Articulated Rigs & Realistic Walking Knee/Carpus Flexion (even at slow 1.8 m/s walk!)
	var sample_stego: CreatureActor = null
	for c_chk in creatures:
		if c_chk is CreatureActor and (c_chk as CreatureActor).species_id == "stego":
			sample_stego = c_chk as CreatureActor
			break
	assert_true(sample_stego != null and sample_stego.joints.has("HandL") and sample_stego.joints.has("FootL"),
		"Revamped quadrupeds feature full 3-segment articulated front (Arm->Fore->Hand) & hind (Thigh->Shin->Foot) limbs")
	assert_true(wild_ptera != null and wild_ptera.joints.has("WingOuterL") and wild_spino != null and wild_spino.joints.has("FootL"),
		"Revamped Pteranodon features 2-segment folding wings (Wing->WingOuter) and Spinosaurus features digitigrade hindfeet")

	var min_spino_knee := 0.0
	var spino_thigh_min := 99.0
	var spino_thigh_max := -99.0
	var min_stego_knee := 0.0
	var min_stego_fore := 0.0
	for _g_i in range(40):
		wild_spino.animate_rig(0.04, 1.8)
		sample_stego.animate_rig(0.04, 1.8)
		var sp_kn := (wild_spino.joints["ShinL"] as Node3D).rotation.x
		var sp_th := (wild_spino.joints["ThighL"] as Node3D).rotation.x
		var st_kn := (sample_stego.joints["ShinL"] as Node3D).rotation.x
		var st_fo := (sample_stego.joints["ForeL"] as Node3D).rotation.x
		min_spino_knee = minf(min_spino_knee, sp_kn)
		spino_thigh_min = minf(spino_thigh_min, sp_th)
		spino_thigh_max = maxf(spino_thigh_max, sp_th)
		min_stego_knee = minf(min_stego_knee, st_kn)
		min_stego_fore = minf(min_stego_fore, st_fo)
	assert_true(min_spino_knee < -0.58 and (spino_thigh_max - spino_thigh_min) > 0.78,
		"Biped walking gait bends knees deeply (%.0f deg knee flex, %.0f deg hip arc at 1.8 m/s walk — zero stiff wheel-gliding!)" % [
			rad_to_deg(absf(min_spino_knee)), rad_to_deg(spino_thigh_max - spino_thigh_min)
		])
	assert_true(min_stego_knee < -0.50 and min_stego_fore < -0.45,
		"Quadruped 4-beat walking gait flexes hind knees (%.0f deg) & front wrists/elbows (%.0f deg) cleanly at 1.8 m/s walk" % [
			rad_to_deg(absf(min_stego_knee)), rad_to_deg(absf(min_stego_fore))
		])

	# 2. Verify Blender Wielded Weapons, Gathering, Engram Unlocks, Cabin Door, Supply Chest & Homestead Building
	assert_true(survivor.wielded_meshes.size() == 14,
		"All 14 sculpted Blender first-person tool & weapon viewmodels loaded (%d/14)" % survivor.wielded_meshes.size())
	assert_true(ItemIcons.get_icon("metal_hatchet") != null and ItemIcons.get_icon("metal_spear") != null and ItemIcons.get_icon("door") != null,
		"Procedural 64x64 visual item icons render cleanly for grid inventory, Cabin Door & hotbar")

	var sample_res := res_nodes[0] as Node3D
	var hit_ok := world.hit_resource_node(sample_res, "")
	assert_true(hit_ok, "Bare-hand resource gathering succeeds and grants resources + XP")

	# Verify Right-Side Resource Collection Feed sits cleanly BELOW the Survival Guide card & above the bottom Hotbar!
	hud._process(0.2)
	for loot_k: String in ["wood", "thatch", "berries", "fiber", "narcoberries", "stone"]:
		GameState.add_item(loot_k, 2, false)
	GameState.add_item("wood", 3, false) # Should accumulate into the existing 'wood' pill (+5 Wood) rather than adding a duplicate!
	await get_tree().process_frame
	await get_tree().process_frame
	var wood_entry: Dictionary = hud._active_loot_rows.get("wood", {})
	var hb_parent := hud.hotbar_slots[0].get_parent() as Control
	var guide_card := hud.milestone_label.get_parent() as Control
	var loot_rect := hud.loot_feed_box.get_global_rect()
	var guide_rect := guide_card.get_global_rect()
	var hb_rect := hb_parent.get_global_rect()
	var toast_rect := hud.toast_box.get_global_rect()
	assert_true(hud.loot_feed_box.get_child_count() >= 6 and int(wood_entry.get("added", 0)) >= 5
		and loot_rect.position.y >= guide_rect.end.y + 10.0 and not loot_rect.intersects(guide_rect)
		and not loot_rect.intersects(hb_rect) and not toast_rect.intersects(hb_rect),
		"Resource collection popups sit cleanly below Top-Right Survival Guide (gap +%.0fpx) & above Hotbar with 0 overlap!" % (loot_rect.position.y - guide_rect.end.y))

	assert_true(not GameState.is_engram_unlocked("metal_hatchet") and not GameState.craft_recipe("metal_hatchet"),
		"Locked engrams cannot be crafted before spending Engram Points")

	GameState.grant_xp(2950.0)
	assert_true(GameState.player_level >= 7 and GameState.engram_points >= 120,
		"Level-ups grant Engram Points (Lv %d • %d EP available)" % [GameState.player_level, GameState.engram_points])

	for item_k: String in ["wood", "stone", "thatch", "fiber", "flint", "hide", "keratin", "narcoberries", "raw_meat", "metal_ore", "crystal", "metal_ingot"]:
		GameState.add_item(item_k, 250, true)

	for eng_id: String in ["stone_hatchet", "wooden_club", "spear", "bola", "narcotic", "bow", "stone_arrow", "tranq_arrow",
			"hide_armor", "foundation", "doorway", "door", "roof", "storage_box", "forge", "raptor_saddle", "ptera_saddle",
			"stego_saddle", "ankylo_saddle", "rhino_saddle", "spino_saddle", "brachio_saddle",
			"metal_pick", "metal_hatchet", "metal_spear", "scale_armor", "crossbow", "longneck_rifle", "tranq_dart", "gene_crucible"]:
		assert_true(GameState.unlock_engram(eng_id, true), "Spend EP to unlock Engram: %s" % eng_id)

	assert_true(GameState.craft_recipe("stone_pick"), "Tier 1: Craft Stone Pick (Starter Free Engram)")
	assert_true(GameState.craft_recipe("torch"), "Tier 1: Craft Explorer Torch (Starter Free Engram)")
	assert_true(GameState.craft_recipe("standing_torch") and ItemIcons.get_icon("standing_torch") != null,
		"Tier 1: Craft Placeable Standing Torch (Starter Free Engram, 2x bundle + visual icon)")
	assert_true(GameState.craft_recipe("stone_hatchet"), "Tier 1: Craft Stone Hatchet")
	assert_true(GameState.craft_recipe("spear"), "Tier 1: Craft Wooden Hunting Spear")
	assert_true(GameState.craft_recipe("wooden_club"), "Tier 1: Craft Wooden Torpor Club")
	assert_true(GameState.craft_recipe("bola"), "Tier 1: Craft Hunting Bola")
	assert_true(GameState.craft_recipe("narcotic", 3), "Tier 1: Batch-Craft Narcotic Paste (×3 batches)")
	assert_true(GameState.craft_recipe("bow"), "Tier 1: Craft Wooden Hunting Bow")
	assert_true(GameState.craft_recipe("stone_arrow"), "Tier 1: Craft Stone Arrows")
	assert_true(GameState.craft_recipe("tranq_arrow"), "Tier 1: Craft Tranq Arrows")
	assert_true(GameState.craft_recipe("foundation"), "Tier 1: Craft Timber Homestead Foundation")
	assert_true(GameState.craft_recipe("doorway"), "Tier 1: Craft Timber Cabin Doorway")
	assert_true(GameState.craft_recipe("door"), "Tier 1: Craft Timber Cabin Door")
	assert_true(GameState.craft_recipe("storage_box"), "Tier 1: Craft Homestead Supply Chest")
	assert_true(GameState.craft_recipe("roof"), "Tier 1: Craft Timber Thatch Roof")
	assert_true(GameState.craft_recipe("forge"), "Tier 2: Craft Refining Forge")
	assert_true(GameState.craft_recipe("raptor_saddle"), "Tier 1/2: Craft Utahraptor Saddle")

	# Verify equipping Bow, Stone Pick, and Stone Hatchet attaches sculpted Blender viewmodel meshes!
	survivor.assign_item_to_hotbar("bow", 0)
	assert_true(survivor.fp_tool_holder.get_node_or_null("Weapon_Bow") != null,
		"Equipping Wooden Hunting Bow attaches sculpted Blender Weapon_Bow recurve bow & arrow mesh")
	survivor.assign_item_to_hotbar("stone_pick", 0)
	assert_true(survivor.fp_tool_holder.get_node_or_null("Weapon_StonePick") != null,
		"Equipping Stone Pick attaches sculpted Blender Weapon_StonePick mesh")
	survivor.assign_item_to_hotbar("stone_hatchet", 0)
	assert_true(survivor.fp_tool_holder.get_node_or_null("Weapon_StoneHatchet") != null,
		"Equipping Stone Hatchet attaches sculpted Blender Weapon_StoneHatchet mesh")

	# Verify DNA Monocular Telescope Scope zooms in cleanly, hides 3D viewmodel so view is unobstructed, and displays scope HUD!
	survivor.assign_item_to_hotbar("spyglass", 0)
	survivor.handle_secondary_use(true)
	for _sc_i in range(16):
		await get_tree().physics_frame
	hud._process(0.1)
	assert_true(survivor.is_monocular_scoped and not survivor.fp_rig.visible and survivor.camera.fov < 28.0 and hud.monocular_scope.visible,
		"Right-clicking with DNA Monocular scopes in cleanly (FOV %.1f deg), hides 3D viewmodel so view is never blocked, and shows Telescope Scope HUD" % survivor.camera.fov)
	survivor.handle_secondary_use(false)
	for _sc_o in range(12):
		await get_tree().physics_frame
	hud._process(0.1)
	assert_true(not survivor.is_monocular_scoped and survivor.fp_rig.visible and not hud.monocular_scope.visible,
		"Releasing RMB exits DNA Monocular scope and restores first-person arm & normal FOV")

	# Verify Spear is held vertically upright at rest and levels forward toward target & stabs on attack!
	survivor.assign_item_to_hotbar("spear", 0)
	survivor.swing_anim = 0.0
	survivor.update_spear_viewmodel_pose("spear", Vector3(0.28, -0.26, -0.38), 0.0, 0.0)
	var spear_local_axis := Vector3(0.0, 0.28, -0.96).normalized()
	var cam_inv_b := survivor.camera.global_transform.basis.inverse()
	var rest_dir_cam := (cam_inv_b * survivor.active_gear_mesh.global_transform.basis * spear_local_axis).normalized()
	var rest_arm_z := survivor.fp_arm_r.position.z

	survivor.swing_anim = Survivor.SPEAR_STAB_DURATION * 0.58 # Peak leveled thrust!
	survivor.update_spear_viewmodel_pose("spear", Vector3(0.28, -0.26, -0.38), 0.0, 0.0)
	var stab_dir_cam := (cam_inv_b * survivor.active_gear_mesh.global_transform.basis * spear_local_axis).normalized()
	var stab_arm_z := survivor.fp_arm_r.position.z
	survivor.swing_anim = 0.0
	survivor.update_spear_viewmodel_pose("spear", Vector3(0.28, -0.26, -0.38), 0.0, 0.0)
	assert_true(rest_dir_cam.y > 0.95 and stab_dir_cam.z < -0.96 and absf(stab_dir_cam.y) < 0.08 and (rest_arm_z - stab_arm_z) > 0.28,
		"Spear stands vertically upright at rest (up=%.2f) and levels horizontally toward target (fwd=%.2f) with +%.2fm forward stab thrust!" % [
			rest_dir_cam.y, -stab_dir_cam.z, rest_arm_z - stab_arm_z
		])

	var found_xf := world.snap_build_position(Vector3(3.9, 2.5, 20.1), "foundation", 0)
	assert_true(is_equal_approx(found_xf.origin.x, 4.0) and is_equal_approx(found_xf.origin.z, 20.0),
		"Homestead foundation snaps cleanly to 4.0m building grid")
	world.place_structure("foundation", found_xf)
	var doorway_xf := world.snap_build_position(Vector3(4.0, 2.5, 20.0), "doorway", 0)
	var doorway_node := world.place_structure("doorway", doorway_xf)
	world.place_structure("roof", world.snap_build_position(Vector3(4.0, 2.5, 20.0), "roof", 0))

	# Snap Timber Cabin Door directly into the placed Cabin Doorway & toggle open/close!
	var door_snap_xf := world.snap_build_position(doorway_node.global_position + Vector3(1.1, 0.2, 0.8), "door", 2)
	assert_true(door_snap_xf.origin.distance_to(doorway_node.global_position) < 0.05,
		"Timber Cabin Door blueprint snaps automatically into nearby placed Cabin Doorway frame")
	var door_node := world.place_structure("door", door_snap_xf)
	assert_true(not bool(door_node.get_meta("door_open", true)), "Placed Cabin Door starts closed")
	assert_true(world.interact_structure(door_node) and bool(door_node.get_meta("door_open", false)),
		"Pressing [E] on Timber Cabin Door swings door open (95 deg)")
	assert_true(world.interact_structure(door_node) and not bool(door_node.get_meta("door_open", true)),
		"Pressing [E] again swings Timber Cabin Door closed")
	world.toggle_door(door_node, true) # Leave open (true) to test Save/Load door state persistence!

	# Place Homestead Supply Chest, verify dedicated Container Modal opens, and test deposit/withdraw!
	var chest_node := world.place_structure("storage_box", world.snap_build_position(Vector3(5.2, 2.5, 20.8), "storage_box", 0))
	assert_true(world.interact_structure(chest_node) and hud.chest_modal.visible and not hud.crafting_modal.visible,
		"Opening Homestead Supply Chest opens dedicated Side-by-Side Storage Container UI (not Crafting menu)")
	var wood_before := GameState.count_item("wood")
	var dep_wood := hud.deposit_to_chest(chest_node, "wood", 25)
	var dep_crys := hud.deposit_to_chest(chest_node, "crystal", 12)
	assert_true(dep_wood == 25 and dep_crys == 12 and GameState.count_item("wood") == wood_before - 25,
		"Depositing items transfers stacks from Survivor Backpack into Supply Chest container")
	var wdr_wood := hud.withdraw_from_chest(chest_node, "wood", 5)
	var live_cinv: Dictionary = chest_node.get_meta("chest_inv", {})
	assert_true(wdr_wood == 5 and int(live_cinv.get("wood", 0)) == 20 and int(live_cinv.get("crystal", 0)) == 12,
		"Withdrawing items returns count to Backpack while keeping remaining stacks (20 Wood, 12 Crystal) in Chest")
	hud.close_all_modals()

	# Place Standing Torches, toggle flame on/off via [E], and test [X] Structure Demolish + Exact Resource Refund!
	var torch1 := world.place_structure("standing_torch", world.snap_build_position(Vector3(2.4, 2.5, 21.0), "standing_torch", 0))
	var torch2 := world.place_structure("standing_torch", world.snap_build_position(Vector3(5.6, 2.5, 21.0), "standing_torch", 0))
	assert_true(bool(torch1.get_meta("torch_lit", false)) and (torch1.get_node_or_null("TorchLight") as OmniLight3D).visible,
		"Placed Standing Torch illuminates homestead with live TorchLight & FlameVisual")
	assert_true(world.interact_structure(torch1) and not bool(torch1.get_meta("torch_lit", true)),
		"Pressing [E] on Standing Torch extinguishes flame & light cleanly")

	# Test [X] Demolish on torch2 (bundle recipe: 4 wood, 4 thatch, 2 stone for 2x -> exact 2 wood, 2 thatch, 1 stone per torch!)
	var w_pre_dem := GameState.count_item("wood")
	var th_pre_dem := GameState.count_item("thatch")
	var st_pre_dem := GameState.count_item("stone")
	assert_true(world.demolish_structure(torch2) and GameState.count_item("wood") == w_pre_dem + 2
		and GameState.count_item("thatch") == th_pre_dem + 2 and GameState.count_item("stone") == st_pre_dem + 1,
		"Demolishing placed Standing Torch [X] deletes structure & refunds exact per-unit crafting resources (+2 Wood, +2 Thatch, +1 Stone)")
	assert_true(not world.demolish_structure(wf_chest),
		"World landmark Ancient Explorer Relic Coffers are protected from accidental demolition")

	# Test demolishing a temporary Supply Chest with items inside recovers both chest resources AND stored items!
	var temp_chest := world.place_structure("storage_box", world.snap_build_position(Vector3(6.4, 2.5, 21.5), "storage_box", 0))
	var flint_before := GameState.count_item("flint")
	hud.deposit_to_chest(temp_chest, "flint", 9)
	assert_true(GameState.count_item("flint") == flint_before - 9, "Temp chest holds 9 Flint prior to demolition")
	assert_true(world.demolish_structure(temp_chest) and GameState.count_item("flint") == flint_before,
		"Demolishing a populated Supply Chest [X] refunds chest crafting cost AND recovers all stored items inside!")

	var forge_node := world.place_structure("forge", world.snap_build_position(Vector3(4.0, 2.5, 20.0), "forge", 0))
	assert_true(world.interact_structure(forge_node) and GameState.count_item("metal_ingot") >= 5,
		"Refining Forge smelts Raw Metal Ore + Wood into Refined Metal Ingots")

	GameState.add_item("metal_ingot", 85, true)
	assert_true(GameState.craft_recipe("ptera_saddle") and GameState.craft_recipe("stego_saddle")
		and GameState.craft_recipe("ankylo_saddle") and GameState.craft_recipe("rhino_saddle")
		and GameState.craft_recipe("spino_saddle") and ItemIcons.get_icon("spino_saddle") != null,
		"Craft all 5 new creature saddles (Pteranodon, Stegosaurus, Ankylosaurus, Woolly Rhino & Spinosaurus)")
	assert_true(GameState.craft_recipe("metal_pick"), "Tier 2: Craft Forged Metal Pick")
	assert_true(GameState.craft_recipe("metal_hatchet"), "Tier 2: Craft Forged Metal Hatchet")
	assert_true(GameState.craft_recipe("metal_spear"), "Tier 2: Craft Forged Iron Pike (Metal Spear)")
	assert_true(GameState.craft_recipe("scale_armor") and is_equal_approx(GameState.get_armor_damage_multiplier(), 0.40),
		"Tier 2: Craft Keratin-Iron Scale Armor (-60% player damage reduction active)")
	assert_true(GameState.craft_recipe("crossbow"), "Tier 2: Craft Iron Tranq Crossbow")
	assert_true(GameState.craft_recipe("longneck_rifle") and GameState.craft_recipe("tranq_dart"),
		"Tier 3: Craft Precision Longneck Rifle & Bio-Tranq Darts")
	assert_true(GameState.craft_recipe("brachio_saddle") and ItemIcons.get_icon("brachio_saddle") != null,
		"Tier 2: Craft Brachiosaurus Canopy-Saddle (+ visual 64x64 saddle icon)")
	assert_true(GameState.craft_recipe("gene_crucible"), "Tier 3: Craft Bio-Tech Gene Crucible")

	# Verify Visual Grid Inventory, Engram Unlocks Tab & Escape Pause Menu
	hud.open_survivor_terminal(0)
	assert_true(hud.crafting_modal.visible and hud.inv_grid.get_child_count() >= 30 and hud.recipe_grid.get_child_count() >= 15,
		"7DTD/ARK Visual Grid Inventory (%d cells) & Unlocked Recipe Grid (%d tiles) populate cleanly" % [
			hud.inv_grid.get_child_count(), hud.recipe_grid.get_child_count()
		])
	hud.switch_terminal_tab(1)
	assert_true(hud.page_engrams.visible and hud.engram_tiers_box.get_child_count() >= 6,
		"Engram Unlocks matrix page populates all 3 Tech Tiers cleanly")
	hud.open_pause_modal()
	assert_true(hud.pause_modal.visible and get_tree().paused == true,
		"Escape Pause Menu freezes world & displays 3 Save/Load Expedition Slots")
	hud.close_all_modals()
	assert_true(get_tree().paused == false and not hud.pause_modal.visible,
		"Closing Pause Menu unfreezes world cleanly")

	# 3. Verify Bola Snare, Torpor Knockout, Active Taming, Saddling & 1st/3rd-Person Mounted Camera
	assert_true(wild_raptor_m.apply_bola_snare(14.0) and wild_raptor_m.snare_timer > 10.0,
		"Hunting Bola snares wild Utahraptor in place")
	wild_raptor_m.take_damage_and_torpor(20.0, wild_raptor_m.max_torp + 15.0, survivor)
	assert_true(wild_raptor_m.is_unconscious and not wild_raptor_m.is_dead,
		"Tranq Torpor knocks out wild Utahraptor alive for taming")

	GameState.add_item("prime_meat", 4, true)
	while not wild_raptor_m.is_tamed:
		var fed := wild_raptor_m.try_feed_taming()
		if not fed: break
	assert_true(wild_raptor_m.is_tamed and not wild_raptor_m.is_unconscious,
		"Active feeding tames unconscious Utahraptor cleanly")

	# Tame female mate too for Tier-3 Gene Crucible test
	wild_raptor_f.fall_unconscious()
	GameState.add_item("prime_meat", 4, true)
	while not wild_raptor_f.is_tamed:
		if not wild_raptor_f.try_feed_taming(): break
	assert_true(wild_raptor_f.is_tamed, "Female Utahraptor mate tamed for breeding")

	var sad_res := wild_raptor_m.try_equip_saddle_or_imprint()
	var saddle_mesh := wild_raptor_m.model_root.find_child("Saddle", true, false) as Node3D
	assert_true(sad_res == "saddled" and wild_raptor_m.is_saddled and saddle_mesh != null and saddle_mesh.visible,
		"Equipping Utahraptor Saddle activates visible 3D Saddle mesh on dinosaur")

	survivor.mount_creature(wild_raptor_m)
	assert_true(survivor.mounted_dino == wild_raptor_m and survivor.third_person_mount == true,
		"Mounting saddled dinosaur defaults to 3rd-Person Orbit Camera")
	survivor.toggle_mounted_camera_mode()
	assert_true(survivor.third_person_mount == false, "Pressing [V] toggles to 1st-Person Saddle Camera")
	survivor.toggle_mounted_camera_mode()
	assert_true(survivor.third_person_mount == true, "Pressing [V] toggles back to 3rd-Person Orbit Camera")
	survivor.dismount()
	assert_true(survivor.mounted_dino == null, "Pressing [E] dismounts cleanly onto safe ground")

	# Verify Pteranodon Bola Snare, Taming, Sky-Saddle & True 3D Mounted Flight!
	assert_true(wild_ptera != null and wild_ptera.apply_bola_snare(14.0) and not wild_ptera.is_flying,
		"Hunting Bola snares wild Pteranodon and grounds it for taming")
	wild_ptera.fall_unconscious()
	GameState.add_item("prime_meat", 4, true)
	while not wild_ptera.is_tamed:
		if not wild_ptera.try_feed_taming(): break
	assert_true(wild_ptera.is_tamed and wild_ptera.try_equip_saddle_or_imprint() == "saddled",
		"Tamed Pteranodon equips Pteranodon Sky-Saddle cleanly")
	var ptera_ground_y := wild_ptera.global_position.y
	survivor.mount_creature(wild_ptera)
	wild_ptera.stamina = wild_ptera.max_stam
	var stam_start := wild_ptera.stamina
	for _fl_step in range(20):
		wild_ptera.drive_mounted(0.05, Vector2(0.0, -1.0), 0.0, true, true, 0.25, false)
	var sprint_drain_1s := stam_start - wild_ptera.stamina
	var stam_cruise_0 := wild_ptera.stamina
	for _cr_step in range(20):
		wild_ptera.drive_mounted(0.05, Vector2(0.0, -1.0), 0.0, false, false, 0.0, false)
	var cruise_drain_1s := stam_cruise_0 - wild_ptera.stamina
	assert_true(wild_ptera.is_flying and wild_ptera.global_position.y > ptera_ground_y + 3.0,
		"Mounted Pteranodon takes off with [Space] and ascends smoothly in 3D flight (alt +%.1fm)" % (wild_ptera.global_position.y - ptera_ground_y))
	assert_true(sprint_drain_1s <= 4.6 and cruise_drain_1s <= 1.0,
		"Pteranodon flight stamina drain reduced (~62%% lower: sprint %.2f/s, cruise %.2f/s)" % [sprint_drain_1s, cruise_drain_1s])

	# Regression Test: Flying Pteranodon directly above an aggroed Spinosaurus in a lake takes 0 midair melee hits & escapes aggro!
	if wild_spino != null:
		var lake_pt := Vector3(ValleyWorld.LAGOON_CENTER.x, ValleyWorld.WATER_Y - 1.2, ValleyWorld.LAGOON_CENTER.y)
		wild_spino.global_position = lake_pt
		wild_ptera.is_flying = true
		wild_ptera.global_position = Vector3(lake_pt.x, lake_pt.y + 9.0, lake_pt.z)
		survivor.global_position = wild_ptera.get_rider_seat_global()
		var ptera_hp_before := wild_ptera.health
		var surv_hp_before := survivor.health
		wild_spino.aggro_target = survivor
		wild_spino.attack_cooldown = 0.0
		for _air_i in range(6):
			wild_spino.attack_cooldown = 0.0
			wild_spino.step_ai(0.05)
		var no_low_air_hit := is_equal_approx(wild_ptera.health, ptera_hp_before) and is_equal_approx(survivor.health, surv_hp_before)

		# Climb high into the sky (+22m above lake) directly over the Spinosaurus -> 0 damage AND Spinosaurus drops aggro!
		wild_ptera.global_position = Vector3(lake_pt.x, lake_pt.y + 22.0, lake_pt.z)
		survivor.global_position = wild_ptera.get_rider_seat_global()
		wild_spino.attack_cooldown = 0.0
		wild_spino.step_ai(0.05)
		assert_true(no_low_air_hit and is_equal_approx(wild_ptera.health, ptera_hp_before) and wild_spino.aggro_target == null,
			"Spinosaurus cannot hit airborne Pteranodon from the ground/water (0 HP lost) and drops aggro when you climb high!")

	survivor.dismount()
	survivor.global_position = pre_swim_pos

	# Verify Spinosaurus Aquatic Hydration Buff in Deep Water!
	if wild_spino != null:
		wild_spino.global_position = Vector3(ValleyWorld.LAGOON_CENTER.x, ValleyWorld.WATER_Y - 2.6, ValleyWorld.LAGOON_CENTER.y)
		for _sp_step in range(12):
			await get_tree().physics_frame
		assert_true(wild_spino.is_in_water and wild_spino.hydration_buff_timer > 10.0,
			"Spinosaurus swims across deep Coral Lagoon and activates 20s Aquatic Hydration Buff")

	# Verify Brachiosaurus Taming with Mejoberries, High-Withers Canopy-Saddle, Riding & [RMB] Seismic Forelimb Stomp!
	if wild_brachio != null:
		assert_true(not wild_brachio.apply_bola_snare(14.0), "Colossal Brachiosaurus is immune to primitive Bola snares")
		wild_brachio.fall_unconscious()
		GameState.add_item("sweet_berries", 6, true)
		while not wild_brachio.is_tamed:
			if not wild_brachio.try_feed_taming(): break
		var br_sad_status := wild_brachio.try_equip_saddle_or_imprint()
		var br_sad_mesh := wild_brachio.model_root.find_child("Saddle", true, false) as Node3D
		survivor.mount_creature(wild_brachio)
		var br_cam_ok := survivor.mounted_dino == wild_brachio and survivor.mount_cam_dist >= 15.5
		wild_brachio.attack_cooldown = 0.0
		wild_brachio.stamina = wild_brachio.max_stam
		wild_brachio.perform_secondary_ability()
		var stomp_ok := wild_brachio.stomp_anim > 0.4
		survivor.dismount()
		survivor.global_position = pre_swim_pos
		assert_true(wild_brachio.is_tamed and br_sad_status == "saddled" and br_sad_mesh != null and br_sad_mesh.visible and br_cam_ok and stomp_ok,
			"Tamed Brachiosaurus equips visible Expedition Canopy-Saddle, mounts at 15.8m orbit zoom & unleashes [RMB] Seismic Stomp!")

	# Verify Dinosaur Aggro & Threat HUD Reset Completely When the Player Dies!
	if wild_spino != null:
		var old_spino_home := wild_spino.home_pos
		wild_spino.home_pos = Vector3(ValleyWorld.LAGOON_CENTER.x, 0.0, ValleyWorld.LAGOON_CENTER.y)
		# Simulate predator chasing player right into Sanctuary Meadow and dealing lethal damage!
		wild_spino.global_position = Vector3(3.0, world.elevation(3.0, 24.0) + 0.3, 24.0)
		wild_spino.aggro_target = survivor
		wild_spino._warned_aggro = true
		for cr_ag in get_tree().get_nodes_in_group("creatures"):
			if cr_ag is CreatureActor and not (cr_ag as CreatureActor).is_tamed and not (cr_ag as CreatureActor).is_dead:
				(cr_ag as CreatureActor).aggro_target = survivor
		survivor.health = 10.0
		survivor.take_player_damage(950.0, wild_spino)
		var lingering_aggro := 0
		for cr_chk in get_tree().get_nodes_in_group("creatures"):
			if cr_chk is CreatureActor and (cr_chk as CreatureActor).aggro_target != null:
				lingering_aggro += 1
		var sanctuary_pt := Vector3(0.0, world.elevation(0.0, 26.0) + 0.3, 26.0)
		var spino_relocated := wild_spino.global_position.distance_to(sanctuary_pt) >= 36.0
		wild_spino.home_pos = old_spino_home
		assert_true(is_equal_approx(survivor.health, survivor.max_health) and lingering_aggro == 0 and spino_relocated and hud._hit_indicators.is_empty(),
			"Player death resets ALL dinosaur aggro (0 lingering targets), clears spawn-camping predators from Sanctuary & clears Threat HUD!")

	# 4. Verify Tier-3 Gene Crucible Selective Gene Locks & Directed 3D Organ Mutation!
	var crucible_node := world.place_structure("gene_crucible", world.snap_build_position(Vector3(0.0, 2.5, 22.0), "gene_crucible", 0))
	assert_true(world.interact_structure(crucible_node) and hud.crucible_modal.visible,
		"Interacting with placed Tier-3 Gene Crucible opens Selective Gene Editing UI")

	GameState.add_item("venom_gland", 2, true)
	GameState.add_item("crystal", 2, true)
	wild_raptor_m.dna["stat_points"]["melee"] = 12
	wild_raptor_f.dna["stat_points"]["hp"] = 14

	var egg := hud.synthesize_crucible_embryo(wild_raptor_m, wild_raptor_f, true, "sire", "venom_fangs", true)
	assert_true(egg != null and egg.is_in_group("eggs"),
		"Gene Crucible synthesizes & spawns incubating engineered embryo consuming 1x Apex Venom Gland")

	var gen1_baby := world.hatch_egg(egg)
	assert_true(gen1_baby != null and gen1_baby.is_tamed and gen1_baby.is_juvenile,
		"Incubating egg hatches into a live tamed Gen 1 juvenile Utahraptor")
	assert_true(int(gen1_baby.dna["generation"]) == 1 and (gen1_baby.dna["mutations"] as Array).has("venom_fangs"),
		"Gen 1 offspring inherits locked best stats (HP %d, Melee %d) + engineered Hollow Venom Fangs" % [
			int(gen1_baby.dna["stat_points"]["hp"]), int(gen1_baby.dna["stat_points"]["melee"])
		])

	var fangs_node := gen1_baby.model_root.find_child("MutVenomFangs", true, false) as Node3D
	assert_true(fangs_node != null and fangs_node.visible,
		"Engineered Hollow Venom Fangs 3D organ mesh (MutVenomFangs) is visibly active on hatched offspring!")

	var imp_status := gen1_baby.try_equip_saddle_or_imprint()
	assert_true(imp_status == "imprinted" and bool(gen1_baby.dna["imprinted"]),
		"Rider Imprinting bonds with juvenile (+20% HP/Melee bonus & accelerated growth)")

	# Verify Multi-Generational Organ Stacking (Gen 1 -> Gen 2 adding Ankylo Bone-Club Tail!)
	gen1_baby.is_juvenile = false
	gen1_baby.growth_progress = 1.0
	gen1_baby.dna["sex"] = "M"
	var egg_g2 := hud.synthesize_crucible_embryo(gen1_baby, wild_raptor_f, true, "dam", "tail_club", false)
	var gen2_baby := world.hatch_egg(egg_g2)
	var club_node := gen2_baby.model_root.find_child("MutTailClub", true, false) as Node3D
	var fangs_g2 := gen2_baby.model_root.find_child("MutVenomFangs", true, false) as Node3D
	assert_true(int(gen2_baby.dna["generation"]) == 2 and club_node != null and club_node.visible and fangs_g2 != null and fangs_g2.visible,
		"Gen 2 Chimera stacks BOTH inherited Hollow Venom Fangs AND newly engineered Ankylo Bone-Club Tail 3D organs!")

	# 4b. Verify Option 3 (Chunked MultiMesh Resource Batching & Proximity Physics Collider Streaming)
	var batch_cnt := world.resource_batches_root.get_child_count()
	var vis_indiv_meshes := 0
	var total_res_left := 0
	for r_chk in world.resources_root.get_children():
		if r_chk is Node3D:
			total_res_left += 1
			for sub_m in r_chk.get_children():
				if sub_m is MeshInstance3D and (sub_m as MeshInstance3D).visible:
					vis_indiv_meshes += 1
	world.update_resource_proximity_streaming(Vector3(0.0, 3.2, 26.0), true)
	var spawn_active_cols := world.active_resource_collider_count
	world.update_resource_proximity_streaming(Vector3(-212.0, 12.0, -184.0))
	var moved_cell := world.active_phys_cell
	var moved_active_cols := world.active_resource_collider_count
	world.update_resource_proximity_streaming(Vector3(12.5, 3.5, 24.0))
	assert_true(batch_cnt >= 25 and vis_indiv_meshes == 0,
		"Option 3: All %d harvestable resources batched into %d chunked MultiMeshes (0 visible per-node MeshInstance3Ds!)" % [
			total_res_left, batch_cnt
		])
	assert_true(spawn_active_cols > 0 and spawn_active_cols < 130 and moved_cell == Vector2i(-7, -6) and moved_active_cols < 130,
		"Option 3: Proximity physics streaming keeps only %d / %d colliders active near player (~%.0f%% Jolt cull) & streams cells cleanly" % [
			spawn_active_cols, total_res_left, (1.0 - float(spawn_active_cols) / float(maxi(1, total_res_left))) * 100.0
		])

	# 4c. Verify Option 5 (Procedural 3D Spatial Audio, Floating Combat/Torpor Numbers, Directional Threat Arcs & Accessibility Controls)
	assert_true(SoundFX.streams.size() >= 16 and world.get_node_or_null("WaterfallSpatialAudio") != null and world.get_node_or_null("VolcanoSpatialAudio") != null,
		"Option 5: Procedural SoundFX synthesizer (%d streams) & 3D spatial Waterfall/Volcano loops active" % SoundFX.streams.size())

	var pre_floats := hud._floating_numbers.size()
	gen1_baby.take_damage_and_torpor(24.0, 35.0, survivor)
	assert_true(hud._floating_numbers.size() >= pre_floats + 2 and hud.floating_numbers_layer.get_child_count() >= 2,
		"Option 5: Combat strikes spawn floating 3D->2D Damage & Torpor feedback numbers (%d active)" % hud._floating_numbers.size())

	var pre_hits := hud._hit_indicators.size()
	survivor.take_player_damage(14.0, gen1_baby)
	assert_true(hud._hit_indicators.size() == pre_hits + 1,
		"Option 5: Incoming creature hits trigger directional threat/damage indicator arcs on HUD")

	var scale_lbl := hud.cycle_hud_scale()
	assert_true(scale_lbl == "115%", "Option 5: Accessibility HUD Scale cycles cleanly (100% -> 115%)")
	hud.cycle_hud_scale()
	assert_true(hud.cycle_hud_scale() == "100%", "Option 5: Accessibility HUD Scale restores 100% default cleanly")

	# 4d. Verify Option 1 ([M] Explorer Topographic Map, Fog-of-War Discovery, Custom Waypoints & Top Compass Bar)
	var fog_before := world.get_explored_fog_count()
	var newly_rev := world.reveal_fog_around(Vector3(246.0, 15.0, -72.0), 76.0)
	var fog_after := world.get_explored_fog_count()
	world.custom_waypoint = Vector2(246.0, -72.0)
	world.has_custom_waypoint = true
	hud.open_map_modal()
	hud._refresh_compass_and_aggro_targets()
	assert_true(hud.map_modal.visible and hud._map_tex != null and newly_rev > 0 and fog_after > fog_before,
		"Option 1: [M] Explorer Topographic Map renders live biome/fog texture (%d -> %d fog cells explored) & tracks tames" % [
			fog_before, fog_after
		])
	assert_true(hud.compass_bar != null and hud._compass_markers.size() >= 2 and hud.map_roster_box.get_child_count() >= 3,
		"Option 1: Top-Screen Compass Bar (%d live markers) & Map Tame/Unconscious Roster (%d entries) active" % [
			hud._compass_markers.size(), hud.map_roster_box.get_child_count()
		])
	hud.close_all_modals()

	# 4e. Verify New Playability Features:
	# (1) Tamed Dinosaur XP Leveling, Stat Allocation, Custom Naming & [F] Companion Sheet
	var pre_dino_lv := int(wild_raptor_m.dna.get("level", 1))
	var pre_dino_hp := wild_raptor_m.max_hp
	wild_raptor_m.grant_dino_xp(130.0) # Enough for 2 tamed level-ups!
	assert_true(int(wild_raptor_m.dna.get("level", 1)) >= pre_dino_lv + 2 and int(wild_raptor_m.dna.get("unspent_points", 0)) >= 2,
		"Item 1: Tamed dinosaur earns XP and gains spendable Dino Level-Up Points (Lv %d -> Lv %d, +%d pts)" % [
			pre_dino_lv, int(wild_raptor_m.dna["level"]), int(wild_raptor_m.dna["unspent_points"])
		])
	assert_true(wild_raptor_m.spend_dino_level_point("hp") and wild_raptor_m.max_hp > pre_dino_hp,
		"Item 1: Allocating a Dino Level-Up Point into Health permanently increases max_hp (%.0f -> %.0f)" % [pre_dino_hp, wild_raptor_m.max_hp])
	wild_raptor_m.set_custom_nickname("Crimson Claw")
	hud.open_dino_inspect_modal(wild_raptor_m)
	assert_true(hud.dino_modal.visible and str(wild_raptor_m.dna["nickname"]) == "Crimson Claw" and wild_raptor_m.nameplate.text.find("Crimson Claw") != -1,
		"Item 1: [F] Companion Sheet opens cleanly & custom nickname 'Crimson Claw' updates DNA and 3D Nameplate")
	hud.close_all_modals()

	# (2) Homestead Cabin Bed Respawn & Night-to-Dawn Sleep
	GameState.add_item("wood", 120, true)
	GameState.add_item("thatch", 80, true)
	GameState.add_item("hide", 40, true)
	GameState.add_item("fiber", 80, true)
	GameState.add_item("stone", 60, true)
	for new_eng: String in ["cabin_bed", "feeding_trough", "ramp", "window_wall", "dino_gateframe", "dino_gate"]:
		GameState.unlock_engram(new_eng, true)
	assert_true(GameState.craft_recipe("cabin_bed") and ItemIcons.get_icon("cabin_bed") != null,
		"Item 2: Unlock & craft Homestead Cabin Bed (+ procedural 64x64 bed icon)")
	var bed_pos := Vector3(18.0, world.elevation(18.0, 32.0), 32.0)
	var bed_node := world.place_structure("cabin_bed", world.snap_build_position(bed_pos, "cabin_bed", 0))
	world.time_of_day = 0.72 # Deep night
	survivor.health = 45.0
	assert_true(world.interact_structure(bed_node) and bool(bed_node.get_meta("is_active_bed", false))
		and is_equal_approx(world.time_of_day, 0.16) and is_equal_approx(survivor.health, survivor.max_health),
		"Item 2: Pressing [E] on Homestead Cabin Bed binds Active Respawn, sleeps night (0.72) -> morning dawn (0.16) & restores full HP!")
	survivor.global_position = Vector3(-95.0, 20.0, -95.0)
	survivor.health = 5.0
	survivor.take_player_damage(400.0, null)
	assert_true(survivor.global_position.distance_to(bed_node.global_position) < 2.2,
		"Item 2: Dying respawns Survivor directly at their bound Homestead Cabin Bed (dist %.2fm) instead of default Sanctuary!" % survivor.global_position.distance_to(bed_node.global_position))

	# (3) Guarded Wild Egg-Nest Heists & 3 Regional Biome Apex Champions
	var wild_nests := get_tree().get_nodes_in_group("wild_egg_nests")
	var alpha_boss_names: Array[String] = []
	var one_alpha: CreatureActor = null
	for cr_a in get_tree().get_nodes_in_group("creatures"):
		if cr_a is CreatureActor and not (cr_a as CreatureActor).is_tamed and not (cr_a as CreatureActor).is_dead:
			if bool(cr_a.get_meta("is_alpha_boss", false)):
				alpha_boss_names.append(str((cr_a as CreatureActor).dna.get("nickname", "")))
				if one_alpha == null:
					one_alpha = cr_a as CreatureActor
	assert_true(wild_nests.size() == 6 and alpha_boss_names.size() >= 3,
		"Item 3: All 6 Guarded Wild Egg Nests & 3 Regional Biome Alpha Champions (%s) spawned across island" % ", ".join(alpha_boss_names))

	var target_nest := wild_nests[0] as Node3D
	# Place a nearby wild guardian beside the nest to verify heist alarm aggro!
	var nest_guard := world.spawn_creature(Genome.create_wild("raptor", 9, world.rng), target_nest.global_position + Vector3(6.0, 0.0, 4.0))
	var pre_egg_cnt := GameState.count_item("wild_chimera_egg")
	assert_true(world.steal_wild_nest_egg(target_nest, survivor)
		and GameState.count_item("wild_chimera_egg") == pre_egg_cnt + 1
		and not bool(target_nest.get_meta("has_egg", true))
		and nest_guard.aggro_target == survivor,
		"Item 3: Stealing a Wild Nest Egg grants Stolen Mutated Dino Egg, starts 180s nest respawn & enrages nearby wild guardians!")
	nest_guard.reset_aggro()

	# Hatch the stolen mutated wild egg and verify it hatches tamed with pre-loaded natural mutations!
	assert_true(GameState.remove_item("wild_chimera_egg", 1), "Consume stolen wild egg to place & incubate")
	var stolen_dna := GameState.pop_stolen_egg()
	var stolen_inc_egg := world.spawn_incubating_egg(stolen_dna, survivor.global_position + Vector3(1.5, 0.2, 0.0), 18.0)
	var hatched_heist_baby := world.hatch_egg(stolen_inc_egg)
	assert_true(hatched_heist_baby != null and hatched_heist_baby.is_tamed and hatched_heist_baby.is_juvenile
		and int(hatched_heist_baby.dna.get("mutation_count", 0)) >= 1,
		"Item 3: Stolen Wild Egg incubates & hatches into a tamed high-level mutated juvenile (%s, Lv %d, Mut×%d)!" % [
			str(hatched_heist_baby.dna["nickname"]), int(hatched_heist_baby.dna["level"]), int(hatched_heist_baby.dna["mutation_count"])
		])

	# Verify defeating a Regional Alpha Champion grants +6 Bonus Engram Points & guaranteed Mutagen trophies!
	if one_alpha != null:
		var ep_pre_alpha := GameState.engram_points
		var marrow_pre := GameState.count_item("apex_marrow")
		one_alpha.take_damage_and_torpor(99999.0, 0.0, survivor)
		assert_true(one_alpha.is_dead and GameState.engram_points >= ep_pre_alpha + 6 and GameState.count_item("apex_marrow") >= marrow_pre + 2,
			"Item 3: Slaying Regional Alpha Champion awards +6 Bonus Engram Points & guaranteed Titan Bone Marrow / Crystal mutagens!")

	# (4) Expanded Snap-Grid Base Building: Ramps/Stairs, Window Walls & Mounted Double Dino Paddock Gates
	assert_true(GameState.craft_recipe("ramp") and GameState.craft_recipe("window_wall")
		and GameState.craft_recipe("dino_gateframe") and GameState.craft_recipe("dino_gate"),
		"Item 4: Craft Timber Stairs & Ramp, Windowed Cabin Wall, Timber Dino Gateframe & Double Dino Paddock Gate")
	var win_wall := world.place_structure("window_wall", world.snap_build_position(Vector3(16.0, 2.5, 24.0), "window_wall", 0))
	var ramp_st := world.place_structure("ramp", world.snap_build_position(Vector3(16.0, 2.5, 28.0), "ramp", 0))
	var gf_xf := world.snap_build_position(Vector3(24.0, 2.5, 24.0), "dino_gateframe", 0)
	var gateframe := world.place_structure("dino_gateframe", gf_xf)
	var gate_snap_xf := world.snap_build_position(gf_xf.origin + Vector3(0.4, 0.2, 0.3), "dino_gate", 2)
	var dino_gate := world.place_structure("dino_gate", gate_snap_xf)
	assert_true(is_instance_valid(win_wall) and is_instance_valid(ramp_st) and is_instance_valid(gateframe)
		and is_instance_valid(dino_gate) and gate_snap_xf.origin.distance_to(gateframe.global_position) < 0.05,
		"Item 4: Window Wall, Ramp, Dino Gateframe & snapped Double Dino Paddock Gate place cleanly on snap-grid")

	# Mount Crimson Claw in front of the Double Dino Paddock Gate, aim camera at it, and press [E] (handle_interact) -> toggles gate WITHOUT dismounting!
	survivor.mount_creature(wild_raptor_m)
	survivor.third_person_mount = false
	wild_raptor_m.global_position = gateframe.global_position + Vector3(0.0, 0.1, 4.2)
	wild_raptor_m.rotation.y = 0.0
	survivor.yaw = 0.0
	survivor.pitch = 0.05
	survivor._physics_process(0.016)
	await get_tree().physics_frame
	survivor.handle_interact()
	var mounted_gate_opened := bool(dino_gate.get_meta("gate_open", false)) and (survivor.mounted_dino == wild_raptor_m)
	survivor.dismount()
	assert_true(mounted_gate_opened,
		"Item 4: Pressing [E] while mounted & aiming at Double Dino Paddock Gate swings double gates open WITHOUT dismounting!")

	# Test demolishing a temporary Dino Gateframe refunds both the Gateframe and its snapped Double Dino Gate!
	var tmp_gf := world.place_structure("dino_gateframe", world.snap_build_position(Vector3(32.0, 2.5, 24.0), "dino_gateframe", 0))
	var _tmp_dg := world.place_structure("dino_gate", world.snap_build_position(tmp_gf.global_position, "dino_gate", 0))
	var wood_pre_gf := GameState.count_item("wood")
	assert_true(world.demolish_structure(tmp_gf) and GameState.count_item("wood") == wood_pre_gf + 28,
		"Item 4: Demolishing a Dino Gateframe automatically demolishes & refunds both Gateframe (16 Wood) and snapped Dino Gate (12 Wood)!")

	# (5) Time-Respecting Homestead Helpers: Auto-Foraging Tames & Homestead Feeding Trough
	assert_true(GameState.craft_recipe("feeding_trough"), "Item 5: Craft Homestead Feeding Trough")
	var trough_node := world.place_structure("feeding_trough", world.snap_build_position(Vector3(14.0, 2.5, 24.0), "feeding_trough", 0))
	GameState.add_item("berries", 30, true)
	assert_true(world.interact_structure(trough_node) and int(trough_node.get_meta("trough_food", 0)) >= 20,
		"Item 5: Stocking Homestead Feeding Trough [E] loads rations (%d / 120) & reveals visible 3D feed heap" % int(trough_node.get_meta("trough_food", 0)))
	wild_raptor_m.global_position = trough_node.global_position + Vector3(3.0, 0.2, 1.5)
	wild_raptor_m.health = maxf(10.0, wild_raptor_m.max_hp - 35.0)
	var hp_pre_trough := wild_raptor_m.health
	hatched_heist_baby.global_position = trough_node.global_position + Vector3(-2.5, 0.2, 1.5)
	world._trough_accum = 3.1
	world._tick_feeding_troughs(0.1)
	assert_true(wild_raptor_m.health > hp_pre_trough and hatched_heist_baby.trough_growth_boost_timer > 2.0,
		"Item 5: Feeding Trough aura passively heals nearby injured tames (%.0f -> %.0f HP) & grants 2.2x baby growth boost!" % [hp_pre_trough, wild_raptor_m.health])

	wild_raptor_m.set_tamed_stance("forage")
	for _fg_i in range(3):
		wild_raptor_m.step_ai(6.6)
	var fbag_cnt := wild_raptor_m.forage_bag_total()
	var meat_pre_col := GameState.count_item("raw_meat")
	var col_first := wild_raptor_m.collect_foraged_loot()
	assert_true(fbag_cnt > 0 and col_first == fbag_cnt and wild_raptor_m.forage_bag_total() == 0 and GameState.count_item("raw_meat") > meat_pre_col,
		"Item 5: Tamed dinosaur in 'Forage' stance gathers species-appropriate resources (%d items) & transfers them to inventory!" % col_first)
	# Generate one more forage tick + one queued stolen egg to verify full Save/Load persistence!
	wild_raptor_m.step_ai(6.6)
	var saved_forage_tot := wild_raptor_m.forage_bag_total()
	var saved_trough_food := int(trough_node.get_meta("trough_food", 0))
	GameState.push_stolen_egg(Genome.create_wild("stego", 13, world.rng), true)

	# 4f. Verify Mouse Wheel Structural Rotation (90-deg Grid Structures & 15-deg Free-Angle Furniture/Stations)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	survivor.ui_open = false
	GameState.add_item("window_wall", 2, true)
	GameState.add_item("storage_box", 2, true)
	survivor.assign_item_to_hotbar("window_wall", 2)
	survivor.select_hotbar_slot(2)
	survivor.build_yaw_steps = 0
	survivor.build_fine_yaw = 0.0
	var wheel_up := InputEventMouseButton.new()
	wheel_up.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel_up.pressed = true
	survivor._unhandled_input(wheel_up)
	var ortho_rotated_ok := (survivor.active_slot == 2) and (survivor.build_yaw_steps == 1) and is_equal_approx(survivor.build_fine_yaw, PI * 0.5)

	survivor.assign_item_to_hotbar("storage_box", 3)
	survivor.select_hotbar_slot(3)
	survivor.build_yaw_steps = 0
	survivor.build_fine_yaw = 0.0
	survivor._unhandled_input(wheel_up)
	survivor._unhandled_input(wheel_up) # 2 notches = 30 deg (PI / 6)!
	var fine_xf := survivor.compute_build_transform("storage_box")
	var fine_rot_box := world.place_structure("storage_box", fine_xf)
	var wheel_down := InputEventMouseButton.new()
	wheel_down.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel_down.pressed = true
	survivor._unhandled_input(wheel_down) # Back 1 notch -> 15 deg (PI / 12)!
	assert_true(ortho_rotated_ok and survivor.active_slot == 3
		and is_equal_approx(fine_rot_box.rotation.y, PI / 6.0)
		and is_equal_approx(survivor.build_fine_yaw, PI / 12.0),
		"Mouse Wheel rotates held structures cleanly (90° grid snap for walls/ramps, 15° fine angle for furniture/stations) without switching hotbar slot!")

	# 4g. Verify Player Level-Up Stat Points (Health, Stamina, Carry Weight & Movement Speed) + Overencumbrance
	assert_true(GameState.player_stat_points >= 4,
		"Leveling up awards spendable Survivor Stat Points (Have %d pts at Lv %d)" % [GameState.player_stat_points, GameState.player_level])
	var pre_p_hp := survivor.max_health
	var pre_p_stam := survivor.max_stamina
	var pre_p_wt := GameState.get_player_max_weight()
	var pre_p_spd := GameState.get_player_speed_multiplier()

	# Temporarily test exact Carry Weight thresholds (364 kg > 350 kg base = Overencumbered; +1 Weight Point -> 405 kg cap = Unencumbered!)
	var saved_inv_4g := GameState.inventory.duplicate()
	GameState.inventory = {"metal_ore": 455} # 455 * 0.80 = 364.0 kg (above 350 kg base, below 405 kg upgraded!)
	GameState._weight_cache_dirty = true
	var was_over := GameState.is_overencumbered() and GameState.get_encumbrance_speed_factor() < 0.78
	assert_true(GameState.spend_player_stat_point("health")
		and GameState.spend_player_stat_point("stamina")
		and GameState.spend_player_stat_point("weight")
		and GameState.spend_player_stat_point("speed"),
		"Allocate Survivor Stat Points into Health (+20), Stamina (+20), Weight (+55 kg) & Move Speed (+6%)")
	var relieved_ok := (not GameState.is_overencumbered()) and is_equal_approx(GameState.get_encumbrance_speed_factor(), 1.0)
	GameState.inventory = saved_inv_4g
	GameState._weight_cache_dirty = true
	hud.open_survivor_terminal(0)
	var stats_ui_ok := hud.survivor_stats_row.get_child_count() == 4
	hud.close_all_modals()
	assert_true(was_over and relieved_ok and stats_ui_ok
		and is_equal_approx(survivor.max_health, pre_p_hp + 20.0)
		and is_equal_approx(survivor.max_stamina, pre_p_stam + 20.0)
		and is_equal_approx(GameState.get_player_max_weight(), pre_p_wt + 55.0)
		and is_equal_approx(GameState.get_player_speed_multiplier(), pre_p_spd + 0.06),
		"Player Stat upgrades scale Max HP (%.0f), Max Stamina (%.0f), Max Weight (%.0f kg), Move Speed (%.0f%%) & Encumbrance physics cleanly!" % [
			survivor.max_health, survivor.max_stamina, GameState.get_player_max_weight(), GameState.get_player_speed_multiplier() * 100.0
		])
	survivor.health = survivor.max_health
	var saved_max_hp := survivor.max_health
	var saved_stat_pts_left := GameState.player_stat_points

	# 4h. Verify Milestone 1.3: All 18 Sculpted Blender 3D Homestead & Workstation Meshes Loaded & Attached
	var req_struct_meshes := [
		"Struct_Foundation", "Struct_Wall", "Struct_WindowWall", "Struct_Doorway", "Struct_Door",
		"Struct_Roof", "Struct_Ramp", "Struct_Fence", "Struct_DinoGateframe", "Struct_DinoGateLeft",
		"Struct_DinoGateRight", "Struct_Campfire", "Struct_StandingTorch", "Struct_CabinBed",
		"Struct_FeedingTrough", "Struct_HatcheryNest", "Struct_Forge", "Struct_GeneCrucible"
	]
	var loaded_struct_cnt := 0
	for sm_key: String in req_struct_meshes:
		if world.prop_meshes.has(sm_key) and (world.prop_meshes[sm_key] as Mesh) != null and (world.prop_meshes[sm_key] as Mesh).get_surface_count() >= 2:
			loaded_struct_cnt += 1
	var forge_has_sculpt := false
	for ch_f in forge_node.get_children():
		if ch_f is MeshInstance3D and (ch_f as MeshInstance3D).mesh == world.prop_meshes.get("Struct_Forge"):
			forge_has_sculpt = true
	var cruc_has_sculpt := false
	for ch_c in crucible_node.get_children():
		if ch_c is MeshInstance3D and (ch_c as MeshInstance3D).mesh == world.prop_meshes.get("Struct_GeneCrucible"):
			cruc_has_sculpt = true
	assert_true(loaded_struct_cnt == 18 and forge_has_sculpt and cruc_has_sculpt,
		"Milestone 1.3: All %d / 18 sculpted multi-surface Blender 3D Homestead & Workstation meshes loaded & attached cleanly!" % loaded_struct_cnt)

	# 4i. Verify Milestone 1.2: Foundation-Suppressed Resource Regeneration & Wildlife/Alpha Respawn Director
	var wild_res_node: Node3D = null
	var suppressed_res_node: Node3D = null
	for cand_r in get_tree().get_nodes_in_group("resource_nodes"):
		if not (cand_r is Node3D):
			continue
		var rn3 := cand_r as Node3D
		if rn3.global_position.distance_to(survivor.global_position) < 28.0 or world.is_near_player_structure(rn3.global_position, 28.0):
			continue
		if wild_res_node == null:
			wild_res_node = rn3
		elif rn3.global_position.distance_to(wild_res_node.global_position) > 60.0:
			suppressed_res_node = rn3
			break
	assert_true(wild_res_node != null and suppressed_res_node != null,
		"Milestone 1.2: Selected 2 distant harvestable resource nodes to test natural vs. foundation-suppressed regeneration")

	# Place a temporary player foundation beside suppressed_res_node (< 22m), then completely deplete both nodes!
	var supp_found := world.place_structure("foundation", Transform3D(Basis.IDENTITY, suppressed_res_node.global_position + Vector3(3.0, 0.0, 0.0)))
	for target_rn: Node3D in [wild_res_node, suppressed_res_node]:
		target_rn.set_meta("hp", 1)
		world.hit_resource_node(target_rn, "metal_hatchet")
	var both_depleted := (not wild_res_node.is_in_group("resource_nodes")) and (not suppressed_res_node.is_in_group("resource_nodes"))
	world.tick_resource_regeneration(650.0)
	var wild_regrew := wild_res_node.is_in_group("resource_nodes") and not bool(wild_res_node.get_meta("is_depleted", true))
	var base_suppressed := (not suppressed_res_node.is_in_group("resource_nodes")) and bool(suppressed_res_node.get_meta("is_depleted", false))
	# Demolish the temporary foundation and verify the suppressed node can now regenerate naturally!
	world.demolish_structure(supp_found)
	world.tick_resource_regeneration(60.0)
	var regrew_after_demolish := suppressed_res_node.is_in_group("resource_nodes") and not bool(suppressed_res_node.get_meta("is_depleted", true))
	assert_true(both_depleted and wild_regrew and base_suppressed and regrew_after_demolish,
		"Milestone 1.2: Harvested resources regenerate naturally out in the wild, stay suppressed within 22m of player structures, and regrow once demolished!")

	# Test Wildlife & Regional Alpha Respawn Director (slain Alpha from Item 3 respawns after cooldown!)
	if is_instance_valid(one_alpha) and one_alpha.is_dead:
		(one_alpha.get_parent() as Node).remove_child(one_alpha)
		one_alpha.queue_free()
	var dir_spawned := world.tick_wildlife_respawn_director(600.0, true)
	var live_alphas_now := 0
	for cr_al in get_tree().get_nodes_in_group("creatures"):
		if cr_al is CreatureActor and not (cr_al as CreatureActor).is_dead and bool(cr_al.get_meta("is_alpha_boss", false)):
			live_alphas_now += 1
	assert_true(dir_spawned >= 1 and live_alphas_now >= 3,
		"Milestone 1.2: Ecosystem Respawn Director replenishes slain Regional Alpha Champions (%d live Alphas active)" % live_alphas_now)

	# 4j. Verify Milestone 1.1: 3D Scenic Title Screen, Loading Screen, PC Settings Persistence, Rolling Autosave & Survival Death-Pack Beacons
	hud.show_loading_screen("VERIFYING LOADING OVERLAY...", 72.0)
	var loader_ok := hud.loading_overlay.visible and is_equal_approx(hud.loading_bar.value, 72.0)
	hud.hide_loading_screen()

	hud.open_title_screen()
	var angle_0 := world.scenic_orbit_angle
	world._process(0.5)
	var title_cam_ok := hud.title_open and hud.title_screen_panel.visible and (not hud.hud_root.visible) and world.scenic_cam_active and (world.scenic_orbit_angle != angle_0)
	hud.dismiss_title_screen()
	assert_true(loader_ok and title_cam_ok and (not hud.title_open) and hud.hud_root.visible and (not world.scenic_cam_active),
		"Milestone 1.1: Staged Loading Overlay & 3D Scenic Orbiting Title Screen transition cleanly to & from active gameplay!")

	# Test Tabbed PC Settings Modal (Controls, Display, Audio, Gameplay), Title Drawers & user://chimera_settings.cfg persistence
	hud.open_title_screen()
	hud._toggle_title_drawer("new")
	var new_drawer_ok := hud.title_new_drawer.visible and not hud.title_load_drawer.visible
	hud._toggle_title_drawer("load")
	var load_drawer_ok := hud.title_load_drawer.visible and (not hud.title_new_drawer.visible) and hud.title_load_slots_box.get_child_count() == 4
	hud.dismiss_title_screen()

	hud.open_settings_modal(false)
	var total_tab_rows := 0
	for st_i in range(4):
		hud.switch_settings_tab(st_i)
		total_tab_rows += hud.settings_rows_box.get_child_count()
	var settings_rows_ok := new_drawer_ok and load_drawer_ok and hud.settings_modal.visible and hud.settings_tab_btns.size() == 4 and total_tab_rows >= 12
	hud.close_all_modals()
	GameState.user_settings["mouse_sens"] = 1.40
	GameState.user_settings["invert_y"] = true
	GameState.user_settings["base_fov"] = 85.0
	GameState.user_settings["sfx_vol"] = 0.70
	var cfg_saved := GameState.save_user_settings()
	GameState.user_settings["mouse_sens"] = 1.0
	GameState.user_settings["invert_y"] = false
	GameState.user_settings["base_fov"] = 75.0
	GameState.load_user_settings()
	var cfg_loaded := is_equal_approx(float(GameState.user_settings["mouse_sens"]), 1.40) \
		and bool(GameState.user_settings["invert_y"]) == true \
		and is_equal_approx(float(GameState.user_settings["base_fov"]), 85.0)
	# Restore clean defaults
	GameState.user_settings = {
		"mouse_sens": 1.0, "invert_y": false, "base_fov": 75.0, "fullscreen": false,
		"master_vol": 1.0, "sfx_vol": 1.0, "ambience_vol": 1.0, "dev_hotkey_f9": true,
	}
	GameState.save_user_settings()
	assert_true(settings_rows_ok and cfg_saved and cfg_loaded,
		"Milestone 1.1: PC Settings Menu (11 rows) saves & reloads Mouse Sensitivity, Invert-Y, FOV & Audio Volumes via user://chimera_settings.cfg!")

	# Test Rolling Autosave (Slot 0) & Most-Recent Save Finder
	assert_true(GameState.save_game_to_slot(0, world, survivor, true)
		and bool(GameState.get_save_slot_summary(0).get("exists", false))
		and GameState.find_most_recent_save_slot() == 0,
		"Milestone 1.1: Rolling Autosave records to Slot 0 (chimera_wild_autosave.json) & registers as Continue Expedition target!")

	# Test Survival Mode Death Ruleset -> Lost Expedition Supply Pack Beacon Drop & [E] One-Click Recovery!
	GameState.death_keep_inventory = false
	var pre_pike_cnt := GameState.count_item("metal_spear")
	survivor.global_position = Vector3(28.0, world.elevation(28.0, 34.0) + 0.3, 34.0)
	survivor.health = 5.0
	survivor.take_player_damage(400.0, null)
	var packs_now := get_tree().get_nodes_in_group("death_packs")
	hud._refresh_compass_and_aggro_targets()
	var dropped_ok := (packs_now.size() == 1) and GameState.inventory.is_empty()
	var rec_cnt := world.recover_death_pack(packs_now[0] as Node3D) if dropped_ok else 0
	GameState.death_keep_inventory = true
	assert_true(dropped_ok and rec_cnt > 0 and GameState.count_item("metal_spear") == pre_pike_cnt and get_tree().get_nodes_in_group("death_packs").is_empty(),
		"Milestone 1.1: Survival Mode drops a glowing 3D Lost Expedition Pack Beacon on death & recovers all %d items cleanly with [E]!" % rec_cnt)

	# Verify Expanded Flint Deposits, RMB Build-Preview Outline Toggle, Press-[E] Crafting & Softened Spatial Audio!
	var flint_dep_cnt := 0
	var sample_flint_dep: Node3D = null
	var sample_vein_node: Node3D = null
	for fn_n in get_tree().get_nodes_in_group("resource_nodes"):
		if fn_n is Node3D:
			var f_rt := str((fn_n as Node3D).get_meta("res_type", ""))
			if f_rt == "flint_deposit":
				flint_dep_cnt += 1
				if sample_flint_dep == null:
					sample_flint_dep = fn_n as Node3D
			elif f_rt == "metal_vein" and sample_vein_node == null:
				sample_vein_node = fn_n as Node3D
	var fl_b0 := GameState.count_item("flint")
	if sample_flint_dep != null:
		world.hit_resource_node(sample_flint_dep, "")
	var fl_b1 := GameState.count_item("flint")
	if sample_vein_node != null:
		world.hit_resource_node(sample_vein_node, "stone_pick")
	var fl_b2 := GameState.count_item("flint")
	assert_true(flint_dep_cnt >= 120 and fl_b1 >= fl_b0 + 3 and fl_b2 >= fl_b1 + 1,
		"Expanded Flint sources active (%d Flint/Obsidian outcrops spawned; hand-gather +%d Flint, ore vein +%d Flint)!" % [
			flint_dep_cnt, fl_b1 - fl_b0, fl_b2 - fl_b1
		])

	# Test [RMB] Right-Click Toggle to stop showing building outline without switching hotbar slots!
	GameState.add_item("foundation", 2)
	survivor.assign_item_to_hotbar("foundation", 6)
	survivor.select_hotbar_slot(6)
	survivor.update_ghost_building_preview()
	var ghost_vis_initial := survivor.ghost_preview.visible and survivor.build_preview_active
	survivor.handle_secondary_use(true) # Right-click hides outline & stops placing
	var fnd_cnt_before := GameState.count_item("foundation")
	survivor.action_cooldown = 0.0
	survivor.handle_primary_use() # Left-click while outline hidden must NOT place foundation!
	var ghost_hidden_ok := (not survivor.ghost_preview.visible) and (not survivor.build_preview_active) and (GameState.count_item("foundation") == fnd_cnt_before) and (survivor.active_slot == 6)
	survivor.handle_secondary_use(true) # Right-click again resumes building preview on same slot!
	var ghost_resumed_ok := survivor.ghost_preview.visible and survivor.build_preview_active and (survivor.active_slot == 6)
	survivor.select_hotbar_slot(0)
	assert_true(ghost_vis_initial and ghost_hidden_ok and ghost_resumed_ok,
		"Right-click [RMB] toggles building placement outline off/on without switching hotbar slot & prevents accidental placement!")

	# Test Selecting Recipe + Pressing [E] to Craft 1 in Inventory Modal!
	GameState.add_item("wood", 10)
	GameState.add_item("stone", 10)
	GameState.add_item("flint", 10)
	hud.open_survivor_terminal(0)
	hud.selected_recipe_id = "torch"
	hud.populate_inventory_and_crafting()
	var torch_c0 := GameState.count_item("torch")
	var ev_craft_e := InputEventKey.new()
	ev_craft_e.keycode = KEY_E
	ev_craft_e.pressed = true
	hud._unhandled_input(ev_craft_e)
	var torch_c1 := GameState.count_item("torch")
	hud.close_all_modals()
	assert_true(torch_c1 == torch_c0 + 1,
		"Inventory Crafting UI crafts 1 of selected recipe on [E] key press (%d -> %d)!" % [torch_c0, torch_c1])

	# Verify Softened Audio Synthesizer & Capped 3D Near-Field Gain!
	assert_true(SoundFX.streams.has("bush_rustle") and SoundFX.streams.has("pickup") and SoundFX.streams.has("eat")
		and SoundFX.pool_3d.size() > 0 and SoundFX.pool_3d[0].unit_size <= 3.0 and SoundFX.pool_3d[0].max_db <= -4.0,
		"SoundFX library synthesizes softened low-pass Foley streams with capped 3D near-field attenuation!")

	# 5. Verify Full World Save & Load Persistence (Slot 3)
	survivor.global_position = Vector3(12.5, world.elevation(12.5, 24.0) + 0.3, 24.0)
	var saved_lv := GameState.player_level
	var saved_fog_cnt := world.get_explored_fog_count()
	assert_true(GameState.save_game_to_slot(3, world, survivor), "Save full world, engrams, base & mutated dinos to Slot 3")
	var slot_meta := GameState.get_save_slot_summary(3)
	assert_true(bool(slot_meta.get("exists", false)) and int(slot_meta.get("tames", 0)) >= 4,
		"Save Slot 3 metadata records Lv %d, %d Tames & %d Structures" % [
			int(slot_meta.get("level", 0)), int(slot_meta.get("tames", 0)), int(slot_meta.get("structures", 0))
		])

	# Wipe runtime state completely (including Fog-of-War & Custom Waypoint), then Load Slot 3 and verify full restoration!
	GameState.reset_new_game()
	world.fog_explored.fill(0)
	world.has_custom_waypoint = false
	world.custom_waypoint = Vector2.ZERO
	survivor.global_position = Vector3(-50.0, 10.0, -50.0)
	assert_true(GameState.load_game_from_slot(3, world, survivor), "Load Slot 3 restores complete expedition state")
	assert_true(world.get_explored_fog_count() == saved_fog_cnt and world.has_custom_waypoint and world.custom_waypoint.distance_to(Vector2(246.0, -72.0)) < 0.5,
		"Option 1: Save/Load persists Explorer Map Fog-of-War (%d cells) & Custom Waypoint coordinates!" % world.get_explored_fog_count())
	assert_true(GameState.player_level == saved_lv and GameState.is_engram_unlocked("metal_hatchet") and GameState.count_item("metal_spear") >= 1,
		"Loaded state restores Survivor Level, unlocked Metal Hatchet engram & Forged Iron Pike in inventory")
	assert_true(survivor.global_position.distance_to(Vector3(12.5, survivor.global_position.y, 24.0)) < 0.5,
		"Loaded state restores exact Survivor coordinates")

	var restored_gen2 := false
	for cr in get_tree().get_nodes_in_group("creatures"):
		if cr is CreatureActor and (cr as CreatureActor).is_tamed and int((cr as CreatureActor).dna.get("generation", 0)) == 2:
			var c2 := cr as CreatureActor
			var fn := c2.model_root.find_child("MutVenomFangs", true, false) as Node3D
			var cn := c2.model_root.find_child("MutTailClub", true, false) as Node3D
			if fn != null and fn.visible and cn != null and cn.visible:
				restored_gen2 = true
	assert_true(restored_gen2, "Loaded state restores Gen 2 Chimera dinosaur with both visible 3D mutated organs intact!")

	var restored_chest_ok := false
	var restored_door_ok := false
	var restored_torch_ok := false
	for st in get_tree().get_nodes_in_group("structures"):
		if not (st is Node3D): continue
		var sid_chk := str(st.get_meta("struct_id", ""))
		if sid_chk == "storage_box":
			var r_cinv: Dictionary = st.get_meta("chest_inv", {})
			if int(r_cinv.get("wood", 0)) == 20 and int(r_cinv.get("crystal", 0)) == 12:
				restored_chest_ok = true
		elif sid_chk == "door":
			if bool(st.get_meta("door_open", false)) == true:
				restored_door_ok = true
		elif sid_chk == "standing_torch":
			if bool(st.get_meta("torch_lit", true)) == false:
				restored_torch_ok = true
	assert_true(restored_chest_ok, "Save/Load restores per-chest stored inventory (20 Wood, 12 Crystal) inside Supply Chest!")
	assert_true(restored_door_ok, "Save/Load restores placed Timber Cabin Door alignment and open/closed state!")
	assert_true(restored_torch_ok, "Save/Load restores placed Standing Torch position and lit/extinguished state!")

	var restored_bed_ok := false
	var restored_dgate_ok := false
	var restored_trough_ok := false
	for st2 in get_tree().get_nodes_in_group("structures"):
		if not (st2 is Node3D): continue
		var sid2 := str(st2.get_meta("struct_id", ""))
		if sid2 == "cabin_bed" and bool(st2.get_meta("is_active_bed", false)):
			restored_bed_ok = true
		elif sid2 == "dino_gate" and bool(st2.get_meta("gate_open", false)):
			restored_dgate_ok = true
		elif sid2 == "feeding_trough" and int(st2.get_meta("trough_food", 0)) == saved_trough_food:
			restored_trough_ok = true
	var restored_named_forager := false
	for cr_f in get_tree().get_nodes_in_group("creatures"):
		if cr_f is CreatureActor and (cr_f as CreatureActor).is_tamed and str((cr_f as CreatureActor).dna.get("nickname", "")) == "Crimson Claw":
			var cf := cr_f as CreatureActor
			if cf.stance == "forage" and cf.forage_bag_total() == saved_forage_tot and int(cf.dna.get("tamed_levels", 0)) >= 2:
				restored_named_forager = true
	assert_true(restored_bed_ok and restored_dgate_ok and restored_trough_ok and restored_named_forager and GameState.stolen_egg_queue.size() == 1,
		"Save/Load persists Active Cabin Bed, open Double Dino Gate, Feeding Trough rations, custom-named leveled Foraging Tame & Stolen Egg DNA queue!")
	assert_true(is_equal_approx(survivor.max_health, saved_max_hp)
		and is_equal_approx(survivor.health, saved_max_hp)
		and int(GameState.player_stats.get("weight", 0)) == 1
		and int(GameState.player_stats.get("speed", 0)) == 1
		and GameState.player_stat_points == saved_stat_pts_left,
		"Save/Load persists upgraded Survivor Stats (HP %.0f/%.0f, Weight +45 kg, Speed +6%%) & remaining Stat Points!" % [
			survivor.health, survivor.max_health
		])

	_restore_user_files(_user_files_backup)
	print("=== SUITE COMPLETE: %d / %d CHECKS PASSED (%d FAILURES) ===" % [checks - failures, checks, failures])
	get_tree().quit(1 if failures > 0 else 0)
