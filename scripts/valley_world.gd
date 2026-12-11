extends Node3D
class_name ValleyWorld

signal gene_crucible_requested(crucible_node: Node3D)
signal storage_box_opened(chest_node: Node3D)
signal explorer_note_discovered(title: String, lore: String, found_count: int, total_count: int)

const HALF_SIZE := 448.0
const GRID_STEP := 3.2
const TERRAIN_CHUNKS := 10
const FOLIAGE_CHUNKS := 10
const WATER_Y := 0.25

const PROPS_SCENE := preload("res://art/primeval_props.glb")
const STRUCTURES_SCENE := preload("res://art/homestead_structures.glb")
const TERRAIN_SHADER := preload("res://shaders/primeval_terrain.gdshader")
const WATER_SHADER := preload("res://shaders/primeval_water.gdshader")
const FOLIAGE_SHADER := preload("res://shaders/primeval_foliage.gdshader")
const ROCK_SHADER := preload("res://shaders/primeval_rock.gdshader")
const BARK_SHADER := preload("res://shaders/primeval_bark.gdshader")
const LAVA_SHADER := preload("res://shaders/primeval_lava.gdshader")

const TEX_GRASS_ALB := preload("res://art/textures/ground_grass_albedo.png")
const TEX_GRASS_NRM := preload("res://art/textures/ground_grass_normal.png")
const TEX_DUFF_ALB  := preload("res://art/textures/ground_duff_albedo.png")
const TEX_DUFF_NRM  := preload("res://art/textures/ground_duff_normal.png")
const TEX_SAND_ALB  := preload("res://art/textures/ground_sand_albedo.png")
const TEX_SAND_NRM  := preload("res://art/textures/ground_sand_normal.png")
const TEX_ROCK_ALB  := preload("res://art/textures/rock_cliff_albedo.png")
const TEX_ROCK_NRM  := preload("res://art/textures/rock_cliff_normal.png")
const TEX_BARK_ALB  := preload("res://art/textures/bark_redwood_albedo.png")
const TEX_BARK_NRM  := preload("res://art/textures/bark_redwood_normal.png")

const TEX_CONIFER_BOUGH := preload("res://art/textures/foliage_conifer_bough.png")
const TEX_PINNATE_FROND := preload("res://art/textures/foliage_pinnate_frond.png")
const TEX_BROADLEAF     := preload("res://art/textures/foliage_broadleaf.png")
const TEX_GRASS_TUFT    := preload("res://art/textures/foliage_grass_tuft.png")
const TEX_CATTAIL_REEDS := preload("res://art/textures/foliage_cattail_reeds.png")
const TEX_ACACIA_CANOPY := preload("res://art/textures/foliage_acacia_canopy.png")
const TEX_GINKGO_GOLDEN := preload("res://art/textures/foliage_ginkgo_golden.png")

const VOLCANO_CENTER := Vector2(0.0, -216.0)
const FROSTPEAK_CENTER := Vector2(-96.0, 214.0)
const WEST_FROSTHORN_CENTER := Vector2(-248.0, 306.0)
const ICE_ARCH_CENTER := Vector2(-204.0, 252.0)
const FROZEN_TARN_CENTER := Vector2(-68.0, 174.0)
const FROZEN_TARN_Y := 18.25
const LAGOON_CENTER := Vector2(46.0, 166.0)
const ATOLL_WEST_CENTER := Vector2(56.0, 246.0)
const ATOLL_EAST_CENTER := Vector2(138.0, 272.0)
const CENOTE_CENTER := Vector2(254.0, 196.0)
const GEOTHERMAL_CENTER := Vector2(246.0, -72.0)
const BONEYARD_CENTER := Vector2(-212.0, -184.0)
const AMBER_RING_CENTER := Vector2(-276.0, 36.0)

# Geologically ordered Magma Pools: Summit Caldera Lake (22.8m) feeds West (10.6m) & East (10.8m) Catch-Pools!
const LAVA_POOLS := [
	{"name": "SummitMagmaLake", "center": Vector2(0.0, -216.0), "radius": 17.6, "lava_y": 22.80, "rim_bonus": 8.5},
	{"name": "WestLavaCatchPool", "center": Vector2(-58.0, -142.0), "radius": 13.5, "lava_y": 10.60, "rim_bonus": 1.35},
	{"name": "EastLavaCatchPool", "center": Vector2(56.0, -146.0), "radius": 12.2, "lava_y": 10.80, "rim_bonus": 1.35},
]

# Dedicated Downhill Lava Stream Channels (Vector3(x, lava_surface_y, z)) carved directly into Mount Ignis!
const LAVA_STREAMS := [
	[
		Vector3(-15.0, 22.76, -209.5), Vector3(-23.5, 21.30, -202.0), Vector3(-32.5, 19.20, -192.0),
		Vector3(-41.0, 16.90, -180.0), Vector3(-48.0, 14.50, -168.0), Vector3(-53.5, 12.30, -157.0),
		Vector3(-56.8, 10.85, -148.5), Vector3(-58.0, 10.58, -142.0),
	],
	[
		Vector3(15.0, 22.76, -209.5), Vector3(24.0, 21.20, -201.5), Vector3(33.5, 19.00, -191.0),
		Vector3(41.5, 16.70, -179.5), Vector3(48.0, 14.40, -168.0), Vector3(52.5, 12.35, -158.0),
		Vector3(55.0, 11.00, -151.0), Vector3(56.0, 10.78, -146.0),
	],
]

# Worn Explorer Footpath Polylines connecting Sanctuary Overlook across the expanded 896x896m island!
const TRAIL_PATHS := [
	# Trail 1: Sanctuary Overlook -> River Stepping-Stone Ford -> Northern Fossil Pass -> Mount Ignis Caldera Rim
	[Vector2(0.0, 24.0), Vector2(-3.0, 9.0), Vector2(-4.0, -7.0), Vector2(-8.0, -52.0), Vector2(-6.0, -96.0), Vector2(-4.0, -130.0), Vector2(-2.0, -162.0), Vector2(0.0, -186.0)],
	# Trail 2: River Crossing -> Fallen Redwood Log Bridge (-30) -> Redwood Cathedral Shrine -> Deep Amber Megalith Circle
	[Vector2(-3.0, 9.0), Vector2(-29.0, 4.0), Vector2(-30.0, -18.0), Vector2(-68.0, -4.0), Vector2(-112.0, 10.0), Vector2(-150.0, 18.0), Vector2(-212.0, 28.0), Vector2(-272.0, 36.0)],
	# Trail 3: Sanctuary Overlook -> Great Stone Arch -> Eastern Waterfall Plunge & Secret Cavern Ledge
	[Vector2(4.0, 22.0), Vector2(24.0, 15.0), Vector2(48.0, 10.0), Vector2(74.0, -1.5), Vector2(85.5, -2.5), Vector2(95.5, -8.5)],
	# Trail 4: Great Stone Arch -> Misty Fern Ravine -> Upper Spore Grotto -> Deep Abyssal Mycelium Cenote
	[Vector2(48.0, 10.0), Vector2(72.0, 40.0), Vector2(102.0, 74.0), Vector2(130.0, 101.0), Vector2(188.0, 148.0), Vector2(246.0, 190.0)],
	# Trail 5: Sanctuary Overlook -> Southeastern Lushlands -> Tropical Coral Bay & Atoll Overlook
	[Vector2(2.0, 30.0), Vector2(12.0, 68.0), Vector2(24.0, 104.0), Vector2(32.0, 128.0)],
	# Trail 6: Waterfall North Bank -> Basalt Highland Ramp -> Sky-Watch Ruin -> Steaming Geothermal Hot-Spring Terraces
	[Vector2(74.0, -15.0), Vector2(84.0, -28.0), Vector2(96.0, -36.0), Vector2(106.0, -31.0), Vector2(110.0, -26.0), Vector2(174.0, -48.0), Vector2(236.0, -68.0)],
	# Trail 7: Sanctuary Overlook -> Subalpine Snowbound Taiga -> Frozen Tarn -> Glacial Blue-Ice Archway Pass
	[Vector2(-4.0, 30.0), Vector2(-24.0, 68.0), Vector2(-44.0, 108.0), Vector2(-58.0, 142.0), Vector2(-66.0, 158.0), Vector2(-132.0, 206.0), Vector2(-204.0, 252.0)],
	# Trail 8: Northern Fossil Pass -> Western Ash Badlands -> Colossal Titan Ribcage Boneyard
	[Vector2(-6.0, -96.0), Vector2(-74.0, -128.0), Vector2(-146.0, -158.0), Vector2(-212.0, -184.0)],
]

var rng := RandomNumberGenerator.new()
var noise_macro := FastNoiseLite.new()
var noise_detail := FastNoiseLite.new()
var noise_ridge := FastNoiseLite.new()
var noise_ready := false

var prop_meshes: Dictionary = {}
var discovered_relics: Dictionary = {}
const TOTAL_RELIC_SITES := 8

var sun_light: DirectionalLight3D
var world_env: WorldEnvironment
var sky_mat: ProceduralSkyMaterial
var time_of_day := 0.28
var current_fog_tint := Color("#8db5bf")
var sky_tick_accum := 0.0
var cached_player: Node3D = null

# Graphics Quality Presets: 0 = Laptop Max FPS, 1 = Laptop Balanced (Default), 2 = Desktop Ultra (Home PC)
const GRAPHICS_PRESET_NAMES := ["Laptop Max FPS", "Laptop Balanced", "Desktop Ultra (Home PC)"]
const GRAPHICS_CFG_PATH := "user://chimera_graphics.cfg"
var graphics_preset := 1
var ground_clutter_mats: Array[ShaderMaterial] = []
var ground_clutter_chunks: Array[MultiMeshInstance3D] = []
var tree_mesh_instances: Array[GeometryInstance3D] = []
var small_prop_instances: Array[GeometryInstance3D] = []

var landmarks_root := Node3D.new()
var resources_root := Node3D.new()
var resource_batches_root := Node3D.new()
var structures_root := Node3D.new()
var wild_nests_root := Node3D.new()
var death_packs_root := Node3D.new()
var creatures_root := Node3D.new()
var eggs_root := Node3D.new()
var active_bed_node: Node3D = null
var _trough_accum := 0.0

# Scenic 3D Title Screen Orbit Camera
var scenic_camera := Camera3D.new()
var scenic_cam_active := false
var scenic_orbit_angle := 2.48

# Foundation-Suppressed Resource Regeneration & Regional Wildlife Respawn Director
const STRUCTURE_RESOURCE_SUPPRESS_RADIUS := 22.0
const RESPAWN_FLORA_SEC := 300.0
const RESPAWN_TIMBER_STONE_SEC := 480.0
const RESPAWN_MINERAL_SEC := 600.0
const ALPHA_RESPAWN_SEC := 540.0
var depleted_resources: Array[Dictionary] = []
var _regen_accum := 0.0
var _wildlife_dir_accum := 0.0
var alpha_respawn_timers: Dictionary = {}

# Explorer World Map Fog-of-War & Custom Waypoint State (Persisted across Save/Load!)
const FOG_GRID_RES := 56
var fog_explored := PackedByteArray()
var map_fog_dirty := true
var has_custom_waypoint := false
var custom_waypoint := Vector2.ZERO

# Chunked MultiMesh Resource Batching & Proximity Physics Collider Streaming (Laptop Optimization)
const RES_BATCH_CHUNKS := 10
const PHYS_STREAM_CELL := 32.0
var resource_phys_grid: Dictionary = {}
var active_phys_cell := Vector2i(9999, 9999)
var active_resource_collider_count := 0
var _stream_accum := 0.0

func _init() -> void:
	ensure_noise_initialized()

func ensure_noise_initialized() -> void:
	if noise_ready:
		return
	noise_ready = true

	noise_macro.seed = 4072026
	noise_macro.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_macro.frequency = 0.0085
	noise_macro.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise_macro.fractal_octaves = 4

	noise_detail.seed = 8192026
	noise_detail.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise_detail.frequency = 0.032
	noise_detail.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise_detail.fractal_octaves = 3

	noise_ridge.seed = 5512026
	noise_ridge.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise_ridge.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	noise_ridge.frequency = 0.014

func _ready() -> void:
	ensure_noise_initialized()
	rng.seed = 4072026
	extract_and_upgrade_prop_library()

	landmarks_root.name = "Landmarks"
	resources_root.name = "Resources"
	resource_batches_root.name = "ResourceMultiMeshBatches"
	structures_root.name = "Structures"
	wild_nests_root.name = "WildEggNests"
	death_packs_root.name = "DeathPacks"
	creatures_root.name = "Creatures"
	eggs_root.name = "IncubatingEggs"
	add_child(landmarks_root)
	add_child(resources_root)
	add_child(resource_batches_root)
	add_child(structures_root)
	add_child(wild_nests_root)
	add_child(death_packs_root)
	add_child(creatures_root)
	add_child(eggs_root)

	scenic_camera.name = "ScenicTitleCamera"
	scenic_camera.fov = 66.0
	scenic_camera.near = 0.1
	scenic_camera.far = 680.0
	add_child(scenic_camera)
	_update_scenic_camera_pose(0.0)

	fog_explored.resize(FOG_GRID_RES * FOG_GRID_RES)
	fog_explored.fill(0)

	setup_environment()
	build_terrain_and_waters()
	build_iconic_landmarks()
	build_explorer_ruin_sites()
	build_ground_foliage_multimesh()
	populate_resources()
	finalize_resource_multimesh_and_physics_streaming()
	update_resource_proximity_streaming(Vector3(0.0, 3.2, 26.0), true)
	reveal_fog_around(Vector3(0.0, 3.2, 26.0), 72.0)
	SoundFX.attach_world_ambience(self)
	spawn_initial_wildlife()
	build_wild_egg_nests()
	load_saved_graphics_preset()
	apply_graphics_preset(graphics_preset, true)

func extract_and_upgrade_prop_library() -> void:
	prop_meshes.clear()

	# Build shared GPU PBR & Botanical Cutout ShaderMaterials
	var mat_bark_rw := make_bark_mat(Color(1.05, 0.90, 0.85), Vector2(2.4, 3.8))
	var mat_bark_pn := make_bark_mat(Color(0.84, 0.82, 0.78), Vector2(2.0, 3.2))
	var mat_bark_pm := make_bark_mat(Color(1.12, 1.04, 0.88), Vector2(1.8, 4.5))
	var mat_bark_ch := make_bark_mat(Color(0.24, 0.21, 0.20), Vector2(2.2, 3.6))

	var mat_leaf_con := make_foliage_mat(TEX_CONIFER_BOUGH, Color(0.95, 1.02, 0.92), 0.14)
	var mat_leaf_evg := make_foliage_mat(TEX_CONIFER_BOUGH, Color(0.72, 0.98, 0.84), 0.09)
	var mat_leaf_frd := make_foliage_mat(TEX_PINNATE_FROND, Color(1.02, 1.06, 0.94), 0.22)
	var mat_leaf_brd := make_foliage_mat(TEX_BROADLEAF, Color(1.00, 1.05, 0.90), 0.18)
	var mat_leaf_ara := make_foliage_mat(TEX_CONIFER_BOUGH, Color(0.82, 1.08, 0.86), 0.12)
	var mat_leaf_aca := make_foliage_mat(TEX_ACACIA_CANOPY, Color(1.06, 1.10, 0.88), 0.20)
	var mat_leaf_gnk := make_foliage_mat(TEX_GINKGO_GOLDEN, Color(1.18, 1.08, 0.72), 0.19)

	var mat_rock_crag := make_rock_mat(Color(0.96, 0.94, 0.90), 0.72, 0.34)
	var mat_rock_bas  := make_rock_mat(Color(0.46, 0.48, 0.52), 0.34, 0.42)
	var mat_ruin_st   := make_rock_mat(Color(1.08, 1.03, 0.92), 0.82, 0.46)

	var mat_iron_fg := StandardMaterial3D.new()
	mat_iron_fg.albedo_color = Color("#2e353b"); mat_iron_fg.metallic = 0.80; mat_iron_fg.roughness = 0.34
	var mat_brass_tr := StandardMaterial3D.new()
	mat_brass_tr.albedo_color = Color("#d9a94c"); mat_brass_tr.metallic = 0.86; mat_brass_tr.roughness = 0.26
	var mat_thatch_rf := StandardMaterial3D.new()
	mat_thatch_rf.albedo_color = Color("#bfa056"); mat_thatch_rf.roughness = 0.92
	var mat_hide_pt := StandardMaterial3D.new()
	mat_hide_pt.albedo_color = Color("#704e36"); mat_hide_pt.roughness = 0.88
	var mat_cloth_cr := StandardMaterial3D.new()
	mat_cloth_cr.albedo_color = Color("#963b30"); mat_cloth_cr.roughness = 0.84
	var mat_cloth_ln := StandardMaterial3D.new()
	mat_cloth_ln.albedo_color = Color("#ece2cf"); mat_cloth_ln.roughness = 0.78
	var mat_ember_gl := StandardMaterial3D.new()
	mat_ember_gl.albedo_color = Color("#f04d14")
	mat_ember_gl.emission_enabled = true; mat_ember_gl.emission = Color("#ff5912"); mat_ember_gl.emission_energy_multiplier = 2.8
	var mat_bio_coil := StandardMaterial3D.new()
	mat_bio_coil.albedo_color = Color("#4effd2")
	mat_bio_coil.emission_enabled = true; mat_bio_coil.emission = Color("#2effcc"); mat_bio_coil.emission_energy_multiplier = 2.6
	var mat_bio_glass := StandardMaterial3D.new()
	mat_bio_glass.albedo_color = Color(0.16, 0.88, 0.96, 0.50)
	mat_bio_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_bio_glass.roughness = 0.14
	mat_bio_glass.emission_enabled = true; mat_bio_glass.emission = Color("#24e4f5"); mat_bio_glass.emission_energy_multiplier = 1.6

	var mat_remap := {
		"BarkRedwood": mat_bark_rw,
		"BarkPine": mat_bark_pn,
		"BarkPalm": mat_bark_pm,
		"BarkCharred": mat_bark_ch,
		"WoodCharred": mat_bark_ch,
		"LeafConifer": mat_leaf_con,
		"LeafEvergreen": mat_leaf_evg,
		"LeafFrond": mat_leaf_frd,
		"LeafBroad": mat_leaf_brd,
		"LeafAraucaria": mat_leaf_ara,
		"LeafAcacia": mat_leaf_aca,
		"LeafGinkgo": mat_leaf_gnk,
		"RockSurface": mat_rock_crag,
		"RockBasalt": mat_rock_bas,
		"RuinStone": mat_ruin_st,
		"IronForged": mat_iron_fg,
		"BrassTrim": mat_brass_tr,
		"ThatchRoof": mat_thatch_rf,
		"HidePelt": mat_hide_pt,
		"ClothCrimson": mat_cloth_cr,
		"ClothLinen": mat_cloth_ln,
		"EmberGlow": mat_ember_gl,
		"BioCoil": mat_bio_coil,
		"BioGlass": mat_bio_glass,
	}

	var inst := PROPS_SCENE.instantiate()
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		if not mi.mesh: continue
		var dup_mesh := mi.mesh.duplicate() as Mesh
		for s_i in range(dup_mesh.get_surface_count()):
			var orig_m := dup_mesh.surface_get_material(s_i)
			var m_name := orig_m.resource_name if orig_m else ""
			if mat_remap.has(m_name):
				dup_mesh.surface_set_material(s_i, mat_remap[m_name])
		prop_meshes[mi.name] = dup_mesh
	inst.free()

	var struct_inst := STRUCTURES_SCENE.instantiate()
	for smi: MeshInstance3D in struct_inst.find_children("*", "MeshInstance3D", true, false):
		if not smi.mesh: continue
		var s_dup := smi.mesh.duplicate() as Mesh
		for s_j in range(s_dup.get_surface_count()):
			var s_orig := s_dup.surface_get_material(s_j)
			var sm_name := s_orig.resource_name if s_orig else ""
			if mat_remap.has(sm_name):
				s_dup.surface_set_material(s_j, mat_remap[sm_name])
		prop_meshes[smi.name] = s_dup
	struct_inst.free()

	# Build a dedicated Snow-Laden Alpine Conifer variant for Subalpine Taiga & Frostpeak slopes!
	if prop_meshes.has("Prop_ConiferTree"):
		var snow_bark := make_bark_mat(Color(0.95, 1.00, 1.08), Vector2(2.0, 3.2))
		var snow_leaf := make_foliage_mat(TEX_CONIFER_BOUGH, Color(1.62, 1.75, 1.90), 0.10)
		var orig_con := prop_meshes["Prop_ConiferTree"] as Mesh
		var snow_con := orig_con.duplicate() as Mesh
		for s_i in range(snow_con.get_surface_count()):
			var sm := snow_con.surface_get_material(s_i) as ShaderMaterial
			if sm and sm.shader == FOLIAGE_SHADER:
				snow_con.surface_set_material(s_i, snow_leaf)
			elif sm and sm.shader == BARK_SHADER:
				snow_con.surface_set_material(s_i, snow_bark)
		prop_meshes["Prop_SnowConiferTree"] = snow_con

	# Build rich Botanical Foliage Hue & Texture Variants across all tree species (each MultiMesh-batched!):
	_register_tree_foliage_variant("Prop_GoldenGinkgoTree", "Prop_GoldenGinkgoAmber",
		make_foliage_mat(TEX_GINKGO_GOLDEN, Color(1.38, 0.86, 0.44), 0.19))
	_register_tree_foliage_variant("Prop_BroadleafTree", "Prop_BroadleafSpring",
		make_foliage_mat(TEX_BROADLEAF, Color(1.18, 1.24, 0.76), 0.18))
	_register_tree_foliage_variant("Prop_BroadleafTree", "Prop_BroadleafAcacia",
		make_foliage_mat(TEX_ACACIA_CANOPY, Color(0.92, 1.14, 0.90), 0.20))
	_register_tree_foliage_variant("Prop_CanopyBanyanTree", "Prop_CanopyBanyanDeep",
		make_foliage_mat(TEX_BROADLEAF, Color(0.84, 1.08, 0.84), 0.17))
	_register_tree_foliage_variant("Prop_AraucariaTree", "Prop_AraucariaSage",
		make_foliage_mat(TEX_CONIFER_BOUGH, Color(0.74, 1.04, 1.02), 0.12))
	_register_tree_foliage_variant("Prop_ConiferTree", "Prop_ConiferBlue",
		make_foliage_mat(TEX_CONIFER_BOUGH, Color(0.76, 0.98, 1.00), 0.13))
	_register_tree_foliage_variant("Prop_PalmTree", "Prop_PalmLush",
		make_foliage_mat(TEX_PINNATE_FROND, Color(1.18, 1.14, 0.78), 0.24))

	# Build distinct compound 3D meshes for Harvestable Shoreline Cattail Reed Clumps, Giant Fibrous Bracken Ferns & Flint Outcrops!
	prop_meshes["Prop_HarvestReedClump"] = build_compound_reed_clump_mesh()
	prop_meshes["Prop_GiantFiberFern"] = build_giant_fiber_fern_mesh(Color(0.96, 1.12, 0.84), 0.22)
	prop_meshes["Prop_SporeFiberFern"] = build_giant_fiber_fern_mesh(Color(0.58, 1.32, 1.36), 0.24)
	prop_meshes["Prop_FlintCobbleBed"] = build_flint_outcrop_mesh(false)
	prop_meshes["Prop_ObsidianFlintNode"] = build_flint_outcrop_mesh(true)

func build_compound_reed_clump_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sub_tufts := [
		{"off": Vector3(0.0, 0.0, 0.0), "w": 1.32, "h": 2.35, "yaw": 0.0},
		{"off": Vector3(0.38, 0.0, 0.26), "w": 1.08, "h": 1.96, "yaw": 0.65},
		{"off": Vector3(-0.36, 0.0, 0.22), "w": 1.12, "h": 2.08, "yaw": 1.35},
		{"off": Vector3(0.05, 0.0, -0.38), "w": 1.05, "h": 1.88, "yaw": 2.10},
	]
	for tf: Dictionary in sub_tufts:
		var off: Vector3 = tf["off"]
		var w := float(tf["w"])
		var h := float(tf["h"])
		var yaw0 := float(tf["yaw"])
		for p_i in range(3):
			var ang := yaw0 + float(p_i) * (PI / 3.0)
			var dx := cos(ang) * (w * 0.5)
			var dz := sin(ang) * (w * 0.5)
			var ox := -sin(ang) * 0.14
			var oz := cos(ang) * 0.14
			var p0 := off + Vector3(-dx, -0.08, -dz)
			var p1 := off + Vector3(dx, -0.08, dz)
			var p2 := off + Vector3(dx + ox, h, dz + oz)
			var p3 := off + Vector3(-dx + ox, h, -dz + oz)
			var n := Vector3.UP
			st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
			st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p1)
			st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)
			st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
			st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)
			st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p3)
	var mesh := st.commit()
	var reed_mat := make_foliage_mat(TEX_CATTAIL_REEDS, Color(1.08, 1.10, 0.90), 0.24, false)
	mesh.surface_set_material(0, reed_mat)
	return mesh

func build_giant_fiber_fern_mesh(tint: Color, wind: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := [
		{"cnt": 7, "rad": 1.48, "h": 1.05, "yaw": 0.0, "base_y": -0.06},
		{"cnt": 5, "rad": 0.96, "h": 1.38, "yaw": 0.45, "base_y": -0.04},
	]
	for rg: Dictionary in rings:
		var cnt := int(rg["cnt"])
		var rad := float(rg["rad"])
		var h := float(rg["h"])
		var yaw0 := float(rg["yaw"])
		var by := float(rg["base_y"])
		for f_i in range(cnt):
			var ang := yaw0 + float(f_i) * (TAU / float(cnt))
			var fwd := Vector3(cos(ang), 0.0, sin(ang))
			var side := Vector3(-sin(ang), 0.0, cos(ang)) * (rad * 0.46)
			var p0 := -side * 0.32 + Vector3(0.0, by, 0.0)
			var p1 := side * 0.32 + Vector3(0.0, by, 0.0)
			var p2 := fwd * rad + side + Vector3(0.0, h, 0.0)
			var p3 := fwd * rad - side + Vector3(0.0, h, 0.0)
			var n := Vector3.UP
			st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
			st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p1)
			st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)
			st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
			st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)
			st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p3)
	var mesh := st.commit()
	var fern_mat := make_foliage_mat(TEX_PINNATE_FROND, tint, wind, false)
	mesh.surface_set_material(0, fern_mat)
	return mesh

func _append_faceted_nodule(st: SurfaceTool, center: Vector3, radii: Vector3, yaw: float, tilt: float, sharp_top: bool) -> void:
	var segs := 7
	var b_rot := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt)
	var bot := center + b_rot * Vector3(0.0, -radii.y * 0.75, 0.0)
	var top := center + b_rot * Vector3(0.0, radii.y * (1.28 if sharp_top else 0.92), 0.0)
	var ring_lo: Array[Vector3] = []
	var ring_hi: Array[Vector3] = []
	for i in range(segs):
		var a := float(i) * (TAU / float(segs))
		var asym := 0.86 + 0.24 * sin(float(i) * 2.3 + yaw)
		var c := cos(a) * asym
		var s := sin(a) * asym
		ring_lo.append(center + b_rot * Vector3(c * radii.x, -radii.y * 0.18, s * radii.z))
		var hi_taper := 0.42 if sharp_top else 0.66
		ring_hi.append(center + b_rot * Vector3(c * radii.x * hi_taper, radii.y * 0.48, s * radii.z * hi_taper))
	for i in range(segs):
		var ni := (i + 1) % segs
		var a0 := ring_lo[i]
		var a1 := ring_lo[ni]
		var b0 := ring_hi[i]
		var b1 := ring_hi[ni]
		var n_side := (a1 - a0).cross(b0 - a0).normalized()
		if n_side.length_squared() < 0.01:
			n_side = Vector3.UP
		st.set_normal(n_side); st.set_uv(Vector2(0, 1)); st.add_vertex(a0)
		st.set_normal(n_side); st.set_uv(Vector2(1, 1)); st.add_vertex(a1)
		st.set_normal(n_side); st.set_uv(Vector2(1, 0)); st.add_vertex(b1)
		st.set_normal(n_side); st.set_uv(Vector2(0, 1)); st.add_vertex(a0)
		st.set_normal(n_side); st.set_uv(Vector2(1, 0)); st.add_vertex(b1)
		st.set_normal(n_side); st.set_uv(Vector2(0, 0)); st.add_vertex(b0)
		var n_top := (b1 - top).cross(b0 - top).normalized()
		if n_top.length_squared() < 0.01:
			n_top = Vector3.UP
		st.set_normal(n_top); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(top)
		st.set_normal(n_top); st.set_uv(Vector2(0, 0)); st.add_vertex(b0)
		st.set_normal(n_top); st.set_uv(Vector2(1, 0)); st.add_vertex(b1)
		var n_bot := (a0 - bot).cross(a1 - bot).normalized()
		if n_bot.length_squared() < 0.01:
			n_bot = Vector3.DOWN
		st.set_normal(n_bot); st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(bot)
		st.set_normal(n_bot); st.set_uv(Vector2(1, 1)); st.add_vertex(a1)
		st.set_normal(n_bot); st.set_uv(Vector2(0, 1)); st.add_vertex(a0)

func build_flint_outcrop_mesh(is_obsidian: bool) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	# Surface 0: Weathered chalk-limestone gravel bed / volcanic basalt cradle
	var st_bed := SurfaceTool.new()
	st_bed.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bed_cobbles := [
		{"c": Vector3(0.0, -0.06, 0.0), "r": Vector3(0.76, 0.34, 0.68), "y": 0.2, "t": 0.06},
		{"c": Vector3(0.46, -0.08, 0.28), "r": Vector3(0.42, 0.26, 0.36), "y": 1.1, "t": -0.10},
		{"c": Vector3(-0.44, -0.07, 0.22), "r": Vector3(0.40, 0.25, 0.38), "y": 2.3, "t": 0.12},
		{"c": Vector3(0.10, -0.08, -0.46), "r": Vector3(0.44, 0.24, 0.35), "y": 3.7, "t": -0.08},
	]
	for cb: Dictionary in bed_cobbles:
		_append_faceted_nodule(st_bed, cb["c"], cb["r"], float(cb["y"]), float(cb["t"]), false)
	st_bed.commit(mesh)
	var bed_mat := make_rock_mat(Color(0.38, 0.39, 0.44) if is_obsidian else Color(1.06, 1.00, 0.88), 0.06 if is_obsidian else 0.18, 0.56)
	mesh.surface_set_material(0, bed_mat)

	# Surface 1: Glossy conchoidal fractured dark flint & chert / obsidian blades jutting upward
	var st_flint := SurfaceTool.new()
	st_flint.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shards := [
		{"c": Vector3(-0.04, 0.18, 0.02), "r": Vector3(0.34, 0.44, 0.26), "y": 0.4, "t": 0.18},
		{"c": Vector3(0.30, 0.12, -0.12), "r": Vector3(0.26, 0.36, 0.22), "y": 1.9, "t": -0.24},
		{"c": Vector3(-0.28, 0.11, -0.18), "r": Vector3(0.25, 0.33, 0.21), "y": 3.4, "t": 0.22},
		{"c": Vector3(0.14, 0.09, 0.30), "r": Vector3(0.24, 0.29, 0.20), "y": 4.8, "t": -0.16},
		{"c": Vector3(-0.34, 0.08, 0.26), "r": Vector3(0.20, 0.25, 0.18), "y": 5.5, "t": 0.15},
	]
	for sh: Dictionary in shards:
		_append_faceted_nodule(st_flint, sh["c"], sh["r"], float(sh["y"]), float(sh["t"]), true)
	st_flint.commit(mesh)
	var flint_mat := StandardMaterial3D.new()
	flint_mat.albedo_color = Color("#181d26") if is_obsidian else Color("#2d3642")
	flint_mat.roughness = 0.18 if is_obsidian else 0.28
	flint_mat.metallic = 0.28 if is_obsidian else 0.18
	mesh.surface_set_material(1, flint_mat)
	return mesh

func _register_tree_foliage_variant(src_key: String, dst_key: String, new_leaf_mat: ShaderMaterial) -> void:
	if not prop_meshes.has(src_key):
		return
	var base_m := prop_meshes[src_key] as Mesh
	var dup_m := base_m.duplicate() as Mesh
	for s_i in range(dup_m.get_surface_count()):
		var sm := dup_m.surface_get_material(s_i) as ShaderMaterial
		if sm and sm.shader == FOLIAGE_SHADER:
			dup_m.surface_set_material(s_i, new_leaf_mat)
	prop_meshes[dst_key] = dup_m

func make_bark_mat(tint: Color, uv_sc: Vector2) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = BARK_SHADER
	sm.set_shader_parameter("tex_bark_alb", TEX_BARK_ALB)
	sm.set_shader_parameter("tex_bark_nrm", TEX_BARK_NRM)
	sm.set_shader_parameter("bark_tint", tint)
	sm.set_shader_parameter("uv_scale", uv_sc)
	return sm

func make_foliage_mat(tex: Texture2D, tint: Color, wind: float, inst_custom := false) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = FOLIAGE_SHADER
	sm.set_shader_parameter("foliage_tex", tex)
	sm.set_shader_parameter("base_tint", tint)
	sm.set_shader_parameter("wind_strength", wind)
	sm.set_shader_parameter("use_instance_custom", inst_custom)
	return sm

func make_rock_mat(tint: Color, moss: float, sc: float) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = ROCK_SHADER
	sm.set_shader_parameter("tex_rock_alb", TEX_ROCK_ALB)
	sm.set_shader_parameter("tex_rock_nrm", TEX_ROCK_NRM)
	sm.set_shader_parameter("tex_moss_alb", TEX_GRASS_ALB)
	sm.set_shader_parameter("rock_tint", tint)
	sm.set_shader_parameter("moss_amount", moss)
	sm.set_shader_parameter("tex_scale", sc)
	sm.set_shader_parameter("water_level", WATER_Y)
	return sm

func setup_environment() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#215185")
	sky_mat.sky_horizon_color = Color("#94c5d2")
	sky_mat.ground_horizon_color = Color("#6a7d68")
	sky_mat.ground_bottom_color = Color("#232e22")
	sky_mat.sun_angle_max = 26.0
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.76
	env.ambient_light_energy = 0.90
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.70
	env.glow_bloom = 0.13
	env.fog_enabled = true
	env.fog_light_color = current_fog_tint
	env.fog_density = 0.0020
	env.fog_aerial_perspective = 0.48
	env.fog_sky_affect = 0.22
	world_env.environment = env
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.light_color = Color("#fff1d0")
	sun_light.light_energy = 1.46
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun_light.directional_shadow_max_distance = 92.0
	sun_light.rotation_degrees = Vector3(-46.0, -38.0, 0.0)
	add_child(sun_light)

func load_saved_graphics_preset() -> void:
	if FileAccess.file_exists(GRAPHICS_CFG_PATH):
		var f := FileAccess.open(GRAPHICS_CFG_PATH, FileAccess.READ)
		if f:
			graphics_preset = clampi(int(f.get_as_text().strip_edges()), 0, 2)
			f.close()

func cycle_graphics_preset() -> String:
	apply_graphics_preset((graphics_preset + 1) % 3, false)
	return GRAPHICS_PRESET_NAMES[graphics_preset]

func apply_graphics_preset(preset_idx: int, silent := false) -> void:
	graphics_preset = clampi(preset_idx, 0, 2)
	var f := FileAccess.open(GRAPHICS_CFG_PATH, FileAccess.WRITE)
	if f:
		f.store_string(str(graphics_preset))
		f.close()

	var vp := get_viewport()
	var env := world_env.environment if is_instance_valid(world_env) else null
	var foliage_dist := 70.0
	var small_prop_dist := 115.0
	var tree_dist := 215.0

	if graphics_preset == 0:
		# Laptop Max FPS: 0.82x 3D render scale (sharp native UI!), 1-split 54m shadows, Glow OFF, 44m grass
		if vp:
			vp.scaling_3d_scale = 0.82
			vp.msaa_3d = Viewport.MSAA_DISABLED
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		if is_instance_valid(sun_light):
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			sun_light.directional_shadow_max_distance = 54.0
		if env:
			env.glow_enabled = false
		foliage_dist = 44.0
		small_prop_dist = 108.0
		tree_dist = 215.0
	elif graphics_preset == 1:
		# Laptop Balanced (Default): 1.0x crisp resolution, FXAA, 2-split 92m shadows, Glow ON, 70m grass
		if vp:
			vp.scaling_3d_scale = 1.0
			vp.msaa_3d = Viewport.MSAA_DISABLED
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		if is_instance_valid(sun_light):
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun_light.directional_shadow_max_distance = 92.0
		if env:
			env.glow_enabled = true
			env.glow_intensity = 0.65
		foliage_dist = 70.0
		small_prop_dist = 148.0
		tree_dist = 275.0
	else:
		# Desktop Ultra (Home PC): 1.0x native + 2x MSAA + FXAA, 4-split 180m shadows, 130m grass
		if vp:
			vp.scaling_3d_scale = 1.0
			vp.msaa_3d = Viewport.MSAA_2X
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		if is_instance_valid(sun_light):
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			sun_light.directional_shadow_max_distance = 180.0
		if env:
			env.glow_enabled = true
			env.glow_intensity = 0.72
		foliage_dist = 130.0
		small_prop_dist = 210.0
		tree_dist = 355.0

	for sm: ShaderMaterial in ground_clutter_mats:
		if is_instance_valid(sm):
			sm.set_shader_parameter("fade_dist", foliage_dist)
	for mmi: MultiMeshInstance3D in ground_clutter_chunks:
		if is_instance_valid(mmi):
			mmi.visibility_range_end = foliage_dist + 3.0
	for sp: GeometryInstance3D in small_prop_instances:
		if is_instance_valid(sp):
			sp.visibility_range_end = small_prop_dist
	for tm: GeometryInstance3D in tree_mesh_instances:
		if is_instance_valid(tm):
			tm.visibility_range_end = tree_dist

	if not silent:
		GameState.toast_requested.emit("Graphics Quality [F10]: %s" % GRAPHICS_PRESET_NAMES[graphics_preset])

func _process(delta: float) -> void:
	time_of_day = fmod(time_of_day + delta * 0.0020, 1.0)
	sky_tick_accum += delta
	if sky_tick_accum >= 0.08:
		var step_dt := sky_tick_accum
		sky_tick_accum = 0.0
		var sun_arc := sin(time_of_day * TAU)
		var daylight := clampf(sun_arc * 0.5 + 0.56, 0.22, 1.0)
		if is_instance_valid(sun_light):
			var pitch := lerpf(-18.0, -60.0, daylight)
			sun_light.rotation_degrees = Vector3(pitch, -38.0 + time_of_day * 72.0, 0.0)
			sun_light.light_energy = lerpf(0.35, 1.48, daylight)
			sun_light.light_color = Color("#6c88c9").lerp(Color("#fff1d0"), daylight)
		if is_instance_valid(sky_mat):
			sky_mat.sky_top_color = Color("#0e1a30").lerp(Color("#215185"), daylight)
			sky_mat.sky_horizon_color = Color("#343e59").lerp(current_fog_tint.lightened(0.18), daylight)

		if not is_instance_valid(cached_player):
			cached_player = get_tree().get_first_node_in_group("player") as Node3D
		if is_instance_valid(cached_player):
			var p_pos := cached_player.global_position
			var flicker_t := Time.get_ticks_msec() * 0.015
			var idx_t := 0
			for st_t in get_tree().get_nodes_in_group("standing_torches"):
				idx_t += 1
				if st_t is Node3D and bool(st_t.get_meta("torch_lit", true)):
					var tn := st_t as Node3D
					if tn.global_position.distance_squared_to(p_pos) < 2500.0:
						var tl := tn.get_node_or_null("TorchLight") as OmniLight3D
						if tl:
							tl.light_energy = 1.80 + sin(flicker_t + float(idx_t) * 1.9) * 0.18
		if is_instance_valid(cached_player) and is_instance_valid(world_env) and world_env.environment:
			var sub_uw := bool(cached_player.get("is_underwater")) if "is_underwater" in cached_player else false
			if sub_uw:
				current_fog_tint = current_fog_tint.lerp(Color("#126b82"), 1.0 - exp(-step_dt * 8.0))
				world_env.environment.fog_light_color = current_fog_tint
				world_env.environment.fog_density = lerpf(world_env.environment.fog_density, 0.034, 1.0 - exp(-step_dt * 8.0))
			else:
				var atmo := sample_atmosphere_at(cached_player.global_position)
				var target_fog: Color = atmo["fog"]
				current_fog_tint = current_fog_tint.lerp(target_fog, 1.0 - exp(-step_dt * 1.8))
				world_env.environment.fog_light_color = current_fog_tint.darkened((1.0 - daylight) * 0.48)
				world_env.environment.fog_density = lerpf(world_env.environment.fog_density, float(atmo["fog_density"]), 1.0 - exp(-step_dt * 1.8))

	_stream_accum += delta
	if _stream_accum >= 0.22:
		_stream_accum = 0.0
		if not is_instance_valid(cached_player):
			cached_player = get_tree().get_first_node_in_group("player") as Node3D
		if is_instance_valid(cached_player):
			var fp_pos := cached_player.global_position
			update_resource_proximity_streaming(fp_pos)
			var ground_below := terrain_mesh_height_at(fp_pos.x, fp_pos.z)
			var fog_r := 96.0 if fp_pos.y > ground_below + 7.5 else 68.0
			reveal_fog_around(fp_pos, fog_r)

	update_incubating_eggs(delta)
	update_wild_egg_nests(delta)
	_tick_feeding_troughs(delta)

	if scenic_cam_active:
		_update_scenic_camera_pose(delta)

	_regen_accum += delta
	if _regen_accum >= 1.0:
		var r_dt := _regen_accum
		_regen_accum = 0.0
		tick_resource_regeneration(r_dt)

	_wildlife_dir_accum += delta
	if _wildlife_dir_accum >= 15.0:
		var w_dt := _wildlife_dir_accum
		_wildlife_dir_accum = 0.0
		tick_wildlife_respawn_director(w_dt, false)

func set_scenic_camera_active(enabled: bool) -> void:
	scenic_cam_active = enabled
	if enabled and is_instance_valid(scenic_camera):
		_update_scenic_camera_pose(0.0)
		scenic_camera.make_current()
	else:
		var pl := get_tree().get_first_node_in_group("player") as Node3D
		if is_instance_valid(pl) and "camera" in pl and is_instance_valid(pl.get("camera")):
			(pl.get("camera") as Camera3D).make_current()

func _update_scenic_camera_pose(delta: float) -> void:
	if not is_instance_valid(scenic_camera):
		return
	scenic_orbit_angle = fposmod(scenic_orbit_angle + delta * 0.045, TAU)
	var vista_landmark := Vector3(54.0, 9.8, -4.0) # Crystal Falls, Great Stone Archway & Sanctuary River Gorge
	var orbit_r := 56.0
	var cx := vista_landmark.x + cos(scenic_orbit_angle) * orbit_r
	var cz := vista_landmark.z + sin(scenic_orbit_angle) * (orbit_r * 0.78)
	var cy := maxf(elevation(cx, cz) + 12.0, 21.5 + sin(scenic_orbit_angle * 2.0) * 3.0)
	var cam_pos := Vector3(cx, cy, cz)
	var to_vista := (vista_landmark - cam_pos).normalized()
	var cam_right := to_vista.cross(Vector3.UP).normalized()
	# Aim slightly left of the landmark so Crystal Falls & the Stone Arch frame cleanly in the open right 62% vista!
	scenic_camera.global_position = cam_pos
	scenic_camera.look_at(vista_landmark - cam_right * 12.5, Vector3.UP)

func reveal_fog_around(pos: Vector3, radius := 68.0) -> int:
	if fog_explored.size() != FOG_GRID_RES * FOG_GRID_RES:
		return 0
	var cell_span := (HALF_SIZE * 2.0) / float(FOG_GRID_RES)
	var min_gx := clampi(int(floor((pos.x - radius + HALF_SIZE) / cell_span)), 0, FOG_GRID_RES - 1)
	var max_gx := clampi(int(floor((pos.x + radius + HALF_SIZE) / cell_span)), 0, FOG_GRID_RES - 1)
	var min_gz := clampi(int(floor((pos.z - radius + HALF_SIZE) / cell_span)), 0, FOG_GRID_RES - 1)
	var max_gz := clampi(int(floor((pos.z + radius + HALF_SIZE) / cell_span)), 0, FOG_GRID_RES - 1)
	var r_sq := radius * radius
	var newly_revealed := 0
	for gz in range(min_gz, max_gz + 1):
		var cz := -HALF_SIZE + (float(gz) + 0.5) * cell_span
		var dz := cz - pos.z
		for gx in range(min_gx, max_gx + 1):
			var idx := gz * FOG_GRID_RES + gx
			if fog_explored[idx] != 0:
				continue
			var cx := -HALF_SIZE + (float(gx) + 0.5) * cell_span
			var dx := cx - pos.x
			if dx * dx + dz * dz <= r_sq:
				fog_explored[idx] = 1
				newly_revealed += 1
	if newly_revealed > 0:
		map_fog_dirty = true
	return newly_revealed

func get_explored_fog_count() -> int:
	var total := 0
	for b in fog_explored:
		if b != 0:
			total += 1
	return total

func is_fog_cell_explored(gx: int, gz: int) -> bool:
	if gx < 0 or gx >= FOG_GRID_RES or gz < 0 or gz >= FOG_GRID_RES:
		return false
	var idx := gz * FOG_GRID_RES + gx
	return idx < fog_explored.size() and fog_explored[idx] != 0

# ==============================================================================
# MULTI-BIOME TOPOGRAPHY, WATERFALL ALCOVE & EXPLORER TRAILS
# ==============================================================================
func river_center_z(x: float) -> float:
	return -8.0 + sin(x * 0.030) * 10.5 + cos(x * 0.015) * 3.5

func upper_river_center_z(x: float) -> float:
	var dx := maxf(0.0, x - 105.0)
	return -9.8 + sin(dx * 0.045) * 4.2 * smoothstep_val(0.0, 14.0, dx)

func water_surface_y_at(x: float, z: float, ref_y := 999.0) -> float:
	# Only return the 16.45m Upper Highland River surface when above the vaulted cavern roof (ref_y >= 11.8m),
	# so walking or swimming under/behind the waterfalls at y ~ 0.25m never floats you up the waterfall!
	if ref_y >= 11.8 and x >= 92.4 and x <= 344.5 and absf(z - upper_river_center_z(x)) < 6.2:
		return 16.45
	return WATER_Y

func is_in_upper_river_or_spillway(x: float, z: float, margin := 0.8) -> bool:
	if x < 90.0 or x > 347.5:
		return false
	var uz := upper_river_center_z(x)
	var dz := absf(z - uz)
	if dz < 6.6 + margin:
		return true
	if dz < 10.5 and terrain_mesh_height_at(x, z) < 16.45 + margin * 0.6:
		return true
	return false

func is_in_any_water_channel(x: float, z: float, margin := 0.45) -> bool:
	if terrain_mesh_height_at(x, z) < WATER_Y + margin:
		return true
	return is_in_upper_river_or_spillway(x, z, margin + 0.35)

func terrain_mesh_height_at(x: float, z: float) -> float:
	var steps := int((HALF_SIZE * 2.0) / GRID_STEP)
	var gx_f := clampf((x + HALF_SIZE) / GRID_STEP, 0.0, float(steps))
	var gz_f := clampf((z + HALF_SIZE) / GRID_STEP, 0.0, float(steps))
	var gx := mini(int(floor(gx_f)), steps - 1)
	var gz := mini(int(floor(gz_f)), steps - 1)
	var fx := gx_f - float(gx)
	var fz := gz_f - float(gz)
	var x0 := -HALF_SIZE + float(gx) * GRID_STEP
	var z0 := -HALF_SIZE + float(gz) * GRID_STEP
	var y00 := elevation(x0, z0)
	var y10 := elevation(x0 + GRID_STEP, z0)
	var y01 := elevation(x0, z0 + GRID_STEP)
	if fx + fz <= 1.0:
		return y00 + fx * (y10 - y00) + fz * (y01 - y00)
	var y11 := elevation(x0 + GRID_STEP, z0 + GRID_STEP)
	return y11 + (1.0 - fx) * (y01 - y11) + (1.0 - fz) * (y10 - y11)

func terrain_mesh_normal_at(x: float, z: float, eps := 1.05) -> Vector3:
	var hx0 := terrain_mesh_height_at(x - eps, z)
	var hx1 := terrain_mesh_height_at(x + eps, z)
	var hz0 := terrain_mesh_height_at(x, z - eps)
	var hz1 := terrain_mesh_height_at(x, z + eps)
	return Vector3(hx0 - hx1, 2.0 * eps, hz0 - hz1).normalized()

func terrain_footprint_stats(x: float, z: float, radius := 1.35) -> Dictionary:
	var yc := terrain_mesh_height_at(x, z)
	var min_y := yc
	var max_y := yc
	var diag := radius * 0.7071
	for off: Vector2 in [
		Vector2(radius, 0.0), Vector2(-radius, 0.0), Vector2(0.0, radius), Vector2(0.0, -radius),
		Vector2(diag, diag), Vector2(-diag, diag), Vector2(diag, -diag), Vector2(-diag, -diag)
	]:
		var hy := terrain_mesh_height_at(x + off.x, z + off.y)
		min_y = minf(min_y, hy)
		max_y = maxf(max_y, hy)
	return {"center": yc, "min": min_y, "max": max_y, "drop": yc - min_y, "span": max_y - min_y}

func smoothstep_val(edge0: float, edge1: float, val: float) -> float:
	var t := clampf((val - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func trail_weight_at(x: float, z: float) -> float:
	ensure_noise_initialized()
	# Slight organic wobble so dirt footpaths look naturally trodden, never ruler-straight!
	var p := Vector2(x + noise_detail.get_noise_2d(x * 1.8, z * 1.8) * 1.4,
	                 z + noise_detail.get_noise_2d(x * 1.8 + 31.0, z * 1.8 - 17.0) * 1.4)
	var min_d := 999.0
	for poly: Array in TRAIL_PATHS:
		for i in range(poly.size() - 1):
			var a: Vector2 = poly[i]
			var b: Vector2 = poly[i + 1]
			var ab := b - a
			var t := clampf((p - a).dot(ab) / maxf(0.001, ab.length_squared()), 0.0, 1.0)
			var d := p.distance_to(a + ab * t)
			if d < min_d:
				min_d = d
	return smoothstep_val(2.35, 0.75, min_d)

func sample_lava_stream_at(x: float, z: float) -> Dictionary:
	var p := Vector2(x, z)
	var best_d := 999.0
	var best_y := 10.6
	for stream: Array in LAVA_STREAMS:
		for i in range(stream.size() - 1):
			var a3: Vector3 = stream[i]
			var b3: Vector3 = stream[i + 1]
			var a := Vector2(a3.x, a3.z)
			var b := Vector2(b3.x, b3.z)
			var ab := b - a
			var t := clampf((p - a).dot(ab) / maxf(0.001, ab.length_squared()), 0.0, 1.0)
			var d := p.distance_to(a + ab * t)
			if d < best_d:
				best_d = d
				best_y = lerpf(a3.y, b3.y, t)
	return {"dist": best_d, "lava_y": best_y}

func lava_bank_heat_at(x: float, z: float) -> float:
	if z > -118.0:
		return 0.0
	var heat := 0.0
	for pool: Dictionary in LAVA_POOLS:
		var pc: Vector2 = pool["center"]
		var pr := float(pool["radius"])
		var pd := Vector2(x - pc.x, z - pc.y).length()
		# Heat glow strictly on the rocky rim & submerged basin walls of actual magma pools
		if pd < pr + 4.8:
			heat = maxf(heat, smoothstep_val(pr + 4.8, pr - 0.5, pd))
	var st_info := sample_lava_stream_at(x, z)
	var sd := float(st_info["dist"])
	if sd < 6.4:
		heat = maxf(heat, smoothstep_val(6.4, 2.5, sd))
	return clampf(heat, 0.0, 1.0)

func is_in_lava_hazard(x: float, z: float, margin := 2.4) -> bool:
	if z > -120.0:
		return false
	for pool: Dictionary in LAVA_POOLS:
		var pc: Vector2 = pool["center"]
		if Vector2(x - pc.x, z - pc.y).length() < float(pool["radius"]) + margin:
			return true
	var sd := float(sample_lava_stream_at(x, z)["dist"])
	return sd < 3.4 + margin

func snow_weight_at(x: float, z: float, y: float) -> float:
	if z < 34.0 or x > 56.0:
		return 0.0
	ensure_noise_initialized()
	var warp_x := x + noise_macro.get_noise_2d(x * 0.65 + 19.0, z * 0.65 - 23.0) * 32.0 + noise_detail.get_noise_2d(x * 0.8, z * 0.8) * 9.0
	var warp_z := z + noise_macro.get_noise_2d(x * 0.65 - 51.0, z * 0.65 + 41.0) * 32.0 + noise_detail.get_noise_2d(x * 0.8 + 30.0, z * 0.8) * 9.0
	var snow_d := Vector2((warp_x - (-94.0)) * 0.76, warp_z - 208.0).length()
	var snow_d_west := Vector2((warp_x - (-242.0)) * 0.58, (warp_z - 288.0) * 0.68).length()
	var base_snow := maxf(smoothstep_val(154.0, 58.0, snow_d), smoothstep_val(178.0, 68.0, snow_d_west))
	var elev_snow := smoothstep_val(10.5, 22.5, y) * smoothstep_val(64.0, 126.0, warp_z) * smoothstep_val(38.0, -24.0, warp_x)
	var beach_suppress := smoothstep_val(38.0, 142.0, warp_z) * smoothstep_val(-14.0, 38.0, warp_x)
	return clampf(maxf(base_snow, elev_snow * 0.88) * (1.0 - beach_suppress * 0.94), 0.0, 1.0)

func elevation(x: float, z: float) -> float:
	ensure_noise_initialized()
	var wx := x + noise_macro.get_noise_2d(x * 0.55, z * 0.55) * 28.0 + noise_detail.get_noise_2d(x * 0.6, z * 0.6) * 11.0
	var wz := z + noise_macro.get_noise_2d(x * 0.55 + 77.0, z * 0.55 - 39.0) * 28.0 + noise_detail.get_noise_2d(x * 0.6 + 90.0, z * 0.6 - 45.0) * 11.0
	var base_n := noise_macro.get_noise_2d(wx, wz)
	var det_n := noise_detail.get_noise_2d(x, z)
	var ridge_n := clampf(noise_ridge.get_noise_2d(wx, wz) + 0.35, 0.0, 1.2)

	var h := 3.6 + base_n * 6.4 + det_n * 1.40 + ridge_n * 2.8

	# Western Foothills -> Expanded Titan Redwood Uplands & Deep Amber Megalith Clearing (-28 out to -400!)
	if wx < -28.0:
		var rw_t := smoothstep_val(-28.0, -175.0, wx)
		h += rw_t * (7.2 + base_n * 4.6)
	var rw_ruin_d := Vector2(x - (-152.0), z - 18.0).length()
	if rw_ruin_d < 15.0:
		h = lerpf(h, 10.4, smoothstep_val(15.0, 5.8, rw_ruin_d))
	var amber_ring_d := Vector2(x - AMBER_RING_CENTER.x, z - AMBER_RING_CENTER.y).length()
	if amber_ring_d < 22.0:
		h = lerpf(h, 12.4, smoothstep_val(22.0, 9.5, amber_ring_d))

	# Eastern Rolling Foothills -> Enlarged Basalt Highlands, Twin Waterfalls, Extended Upper River & Geothermal Springs!
	if x > 42.0 and z < 72.0 and z > -145.0:
		var foothill_e := smoothstep_val(42.0, 82.0, wx) * smoothstep_val(70.0, 20.0, z) * smoothstep_val(-142.0, -64.0, z)
		h += foothill_e * 2.4

		if x > 68.0 and z < 52.0 and z > -128.0:
			var adz_wf := absf(z - (-9.8))
			var in_alcove_z := smoothstep_val(7.6, 5.2, adz_wf)
			var cliff_start := lerpf(83.5, 99.8, in_alcove_z)
			var cliff_end   := lerpf(92.4, 106.8, in_alcove_z)
			var cliff_t := smoothstep_val(cliff_start, cliff_end, x)
			var ramp_mask := smoothstep_val(-23.0, -43.0, z)
			var north_taper := smoothstep_val(-128.0, -82.0, z)
			var south_taper := smoothstep_val(52.0, 16.0, z)
			var eff_cliff := lerpf(cliff_t, smoothstep_val(72.0, 106.0, x), ramp_mask) * north_taper * south_taper
			var highland_h := 17.6 + base_n * 2.2 + det_n * 0.75
			var brink_seal := smoothstep_val(89.5, 93.0, x) * smoothstep_val(114.0, 105.0, x) * smoothstep_val(-26.5, -20.5, z) * smoothstep_val(6.5, -0.5, z) * (1.0 - in_alcove_z)
			highland_h = maxf(highland_h, lerpf(highland_h, 17.76 + det_n * 0.20, brink_seal))
			h = lerpf(h, highland_h, eff_cliff)

			var hw_ruin_d := Vector2(x - 110.0, z - (-26.0)).length()
			if hw_ruin_d < 13.0:
				h = lerpf(h, 17.6, smoothstep_val(13.0, 5.5, hw_ruin_d))

			var geo_d := Vector2(x - GEOTHERMAL_CENTER.x, z - GEOTHERMAL_CENTER.y).length()
			if geo_d < 36.0:
				h = lerpf(h, 18.4, smoothstep_val(36.0, 16.0, geo_d))

			if x > 101.0 and x < 358.0:
				var up_riv := absf(z - upper_river_center_z(x))
				if up_riv < 14.5:
					var bank_seal := smoothstep_val(14.5, 6.4, up_riv) * smoothstep_val(101.0, 105.8, x) * smoothstep_val(356.0, 346.0, x)
					h = maxf(h, lerpf(h, 17.78 + det_n * 0.25, bank_seal))
					var along_bed := smoothstep_val(102.0, 106.5, x) * smoothstep_val(347.0, 339.0, x)
					if up_riv < 6.8 and along_bed > 0.0:
						h = lerpf(h, 13.55, smoothstep_val(6.8, 3.2, up_riv) * along_bed)

	# Enlarged Southeastern Bioluminescent Spore Grotto (134, 104) -> Winding Spore Canyon -> Vast Abyssal Mycelium Cenote (254, 196)!
	var grotto_c := Vector2(134.0, 104.0)
	var g_dist := Vector2(x, z).distance_to(grotto_c)
	if g_dist < 64.0:
		var ang_to_ent := absf(Vector2(x - grotto_c.x, z - grotto_c.y).normalized().dot(Vector2(-0.74, -0.67)))
		var is_entrance := smoothstep_val(0.74, 0.95, ang_to_ent) if (x < grotto_c.x + 2.0 and z < grotto_c.y + 4.0) else 0.0
		var se_canyon_exit := smoothstep_val(0.78, 0.96, Vector2(x - grotto_c.x, z - grotto_c.y).normalized().dot(Vector2(0.79, 0.61)))
		var rim := smoothstep_val(62.0, 44.0, g_dist) * smoothstep_val(26.0, 38.0, g_dist) * (1.0 - maxf(is_entrance, se_canyon_exit) * 0.90)
		h += rim * 10.8
		var sink := smoothstep_val(38.0, 19.0, g_dist)
		h = lerpf(h, 1.08 + det_n * 0.30, sink)
		var ab_ruin_d := Vector2(x - 138.0, z - 106.5).length()
		if ab_ruin_d < 9.5:
			h = lerpf(h, 1.08, smoothstep_val(9.5, 4.2, ab_ruin_d))

	# Connecting Sunken Bioluminescent Canyon & Expanded 92m-Radius Abyssal Mycelium Cenote!
	if x > 118.0 and z > 88.0:
		var can_a := Vector2(142.0, 110.0)
		var can_b := CENOTE_CENTER
		var can_ab := can_b - can_a
		var can_t := clampf((Vector2(x, z) - can_a).dot(can_ab) / can_ab.length_squared(), 0.0, 1.0)
		var can_d := Vector2(x, z).distance_to(can_a + can_ab * can_t)
		if can_d < 28.0:
			h = lerpf(h, 1.15 + det_n * 0.25, smoothstep_val(28.0, 11.0, can_d))
		var cen_d := Vector2(x, z).distance_to(CENOTE_CENTER)
		if cen_d < 98.0:
			var nw_mouth := smoothstep_val(0.76, 0.95, Vector2(x - CENOTE_CENTER.x, z - CENOTE_CENTER.y).normalized().dot(Vector2(-0.79, -0.61)))
			var cen_rim := smoothstep_val(96.0, 70.0, cen_d) * smoothstep_val(48.0, 64.0, cen_d) * (1.0 - nw_mouth * 0.90)
			h += cen_rim * 12.6
			h = lerpf(h, 1.18 + det_n * 0.34, smoothstep_val(62.0, 34.0, cen_d))

	# Northern Savanna Foothills -> Mount Ignis Volcano, Lava Channels & Expanded NW Titan Ribcage Boneyard!
	if wz < -48.0:
		var north_t := smoothstep_val(-48.0, -185.0, wz)
		h += north_t * (6.8 + ridge_n * 4.0)
	var volc_d := Vector2(x - VOLCANO_CENTER.x, z - VOLCANO_CENTER.y).length()
	if volc_d < 108.0:
		var cone_t := smoothstep_val(108.0, 24.5, volc_d)
		var radial_rib := sin(atan2(z - VOLCANO_CENTER.y, x - VOLCANO_CENTER.x) * 7.0 + det_n * 2.1) * 1.15 * cone_t
		h += pow(cone_t, 1.35) * 20.8 + radial_rib
	var bone_d := Vector2(x - BONEYARD_CENTER.x, z - BONEYARD_CENTER.y).length()
	if bone_d < 40.0:
		h = lerpf(h, 11.2 + det_n * 0.22, smoothstep_val(40.0, 18.0, bone_d))

	if z < -118.0:
		var in_any_pool := 0.0
		for pool: Dictionary in LAVA_POOLS:
			var pc: Vector2 = pool["center"]
			var pr := float(pool["radius"])
			var py := float(pool["lava_y"])
			var pd := Vector2(x - pc.x, z - pc.y).length()
			if pd < pr + 11.5:
				if pr > 16.0:
					# Deep summit volcano crater plunging below the 33m caldera rim
					var sink_c := smoothstep_val(pr + 7.2, pr - 2.4, pd)
					h = lerpf(h, py - 1.55 + det_n * 0.24, sink_c)
				else:
					# Foothill magma catch-pool: natural basalt levee rim + sunken basin holding gathered lava
					var rim_t := smoothstep_val(pr + 11.0, pr + 2.4, pd)
					var rim_h := maxf(h, py + float(pool["rim_bonus"]) + det_n * 0.30)
					h = lerpf(h, rim_h, rim_t * 0.85)
					var bed_t := smoothstep_val(pr + 2.2, pr - 2.4, pd)
					h = lerpf(h, py - 1.45 + det_n * 0.20, bed_t)
				in_any_pool = maxf(in_any_pool, smoothstep_val(pr + 0.5, pr - 2.0, pd))

		# Carve dedicated downhill U-shaped basalt trenches from the summit breaches into the catch-pools!
		var st_info := sample_lava_stream_at(x, z)
		var sd := float(st_info["dist"])
		if sd < 9.5:
			var sy := float(st_info["lava_y"])
			var bank_t := smoothstep_val(9.5, 4.3, sd) * (1.0 - in_any_pool)
			var target_bank := clampf(h, sy + 1.18, sy + 3.25)
			h = lerpf(h, target_bank, bank_t)
			var trench_t := smoothstep_val(4.3, 2.0, sd)
			h = lerpf(h, sy - 1.38, trench_t)

	# Enlarged Southeastern Tropical Coral Lagoon & Twin Walkable Palm Sandbar Atoll Islands!
	if z > 66.0 and x > -28.0 and x < 238.0:
		var lagoon_d := Vector2((x - LAGOON_CENTER.x) * 0.72, z - LAGOON_CENTER.y).length()
		var atoll_bay_d := Vector2((x - 96.0) / 126.0, (z - 256.0) / 96.0).length()
		var bay_carve := maxf(smoothstep_val(66.0, 18.0, lagoon_d), smoothstep_val(1.06, 0.42, atoll_bay_d))
		if bay_carve > 0.0:
			h = lerpf(h, -7.10, bay_carve)
		# Rise up two sun-drenched white-sand Atoll Islands inside the expanded Coral Bay!
		var aw_d := Vector2(x - ATOLL_WEST_CENTER.x, z - ATOLL_WEST_CENTER.y).length()
		if aw_d < 34.0:
			h = lerpf(h, 2.75 + det_n * 0.25, smoothstep_val(34.0, 14.0, aw_d))
		var ae_d := Vector2(x - ATOLL_EAST_CENTER.x, z - ATOLL_EAST_CENTER.y).length()
		if ae_d < 38.0:
			h = lerpf(h, 3.25 + det_n * 0.22, smoothstep_val(38.0, 16.0, ae_d))

	# Enlarged Far-Side Snowy Massif: Frostpeak, Western Frosthorn Peak (-248, 306), Glacial Ice-Arch Pass & Frozen Tarn!
	if z > 58.0 and x < 34.0:
		var sub_t := smoothstep_val(62.0, 165.0, wz) * smoothstep_val(24.0, -48.0, wx)
		h += sub_t * (6.8 + ridge_n * 3.4)

		var fp_d := Vector2((x - FROSTPEAK_CENTER.x) * 0.88, z - FROSTPEAK_CENTER.y).length()
		if fp_d < 118.0:
			var peak_t := smoothstep_val(118.0, 12.0, fp_d)
			var arete := absf(sin(atan2(z - FROSTPEAK_CENTER.y, x - FROSTPEAK_CENTER.x) * 4.0 + base_n * 1.8)) * 3.8 * peak_t
			h += pow(peak_t, 1.45) * 26.5 + arete

		var wfp_d := Vector2((x - WEST_FROSTHORN_CENTER.x) * 0.82, z - WEST_FROSTHORN_CENTER.y).length()
		if wfp_d < 134.0:
			var wp_t := smoothstep_val(134.0, 14.0, wfp_d)
			var w_arete := absf(cos(atan2(z - WEST_FROSTHORN_CENTER.y, x - WEST_FROSTHORN_CENTER.x) * 5.0 + det_n * 1.5)) * 3.4 * wp_t
			h += pow(wp_t, 1.42) * 27.5 + w_arete

		var spur_d := Vector2(x - (-38.0), z - 216.0).length()
		if spur_d < 68.0:
			var sp_t := smoothstep_val(68.0, 10.0, spur_d)
			h += pow(sp_t, 1.4) * 16.5

		var tarn_d := Vector2(x - FROZEN_TARN_CENTER.x, z - FROZEN_TARN_CENTER.y).length()
		if tarn_d < 30.0:
			var cirque_shelf := smoothstep_val(30.0, 18.5, tarn_d)
			h = lerpf(h, FROZEN_TARN_Y + 0.35 + det_n * 0.25, cirque_shelf)
			var ice_basin := smoothstep_val(17.2, 11.0, tarn_d)
			h = lerpf(h, FROZEN_TARN_Y - 0.55, ice_basin)

		var ice_arch_d := Vector2(x - ICE_ARCH_CENTER.x, z - ICE_ARCH_CENTER.y).length()
		if ice_arch_d < 26.0:
			h = lerpf(h, 16.4 + det_n * 0.20, smoothstep_val(26.0, 11.0, ice_arch_d))

	# Flat Scenic Sanctuary Homestead Terrace around (0, 26)
	var plat_dist := Vector2(x, z - 26.0).length()
	if plat_dist < 28.0:
		h = lerpf(h, 3.15, smoothstep_val(28.0, 13.0, plat_dist) * 0.92)

	# Extended Deep Swimmable Winding Crystal River, Smooth Waterfall Plunge Pool & Behind-Waterfall Cavern Floor (zero cliff discontinuities!)
	if x < 104.5:
		var rz := river_center_z(x)
		var r_dist := absf(z - rz)
		if r_dist < 15.2 and x < 85.0:
			var bridge_narrows := smoothstep_val(8.8, 2.2, absf(x - (-30.0)))
			var eff_width := lerpf(15.2, 8.8, bridge_narrows)
			if r_dist < eff_width:
				var carve := smoothstep_val(eff_width, 3.0, r_dist) * smoothstep_val(85.0, 74.0, x)
				var ford := smoothstep_val(9.5, 2.2, absf(x - (-4.0)))
				h = lerpf(h, lerpf(-3.95, -0.75, ford), carve)

		# Asymmetric plunge basin constrained strictly in front of the North/South cliffs while deep beneath both cascades!
		var adz_pl := absf(z - (-9.8))
		var east_rx := lerpf(12.6, 7.0, smoothstep_val(6.4, 9.0, adz_pl))
		var dx_pl := (x - 82.4) / (east_rx if x > 82.4 else 18.8)
		var dz_pl := (z - (-9.8)) / 12.2
		var plunge_norm := Vector2(dx_pl, dz_pl).length()
		if plunge_norm < 1.08:
			h = lerpf(h, -6.40, smoothstep_val(1.08, 0.44, plunge_norm))

		# Dry walkable cavern floor inside the recessed behind-the-waterfall alcove (x >= 92.2, safely behind the x=87.8 cascades!)
		var alcove_norm := Vector2((x - 97.4) / 5.2, (z - (-9.8)) / 6.0).length()
		if alcove_norm < 1.06:
			h = lerpf(h, WATER_Y + 0.42, smoothstep_val(1.06, 0.52, alcove_norm))
		var step_seg_a := Vector2(92.4, -4.2)
		var step_seg_b := Vector2(96.0, -7.2)
		var step_ab := step_seg_b - step_seg_a
		var step_t := clampf((Vector2(x, z) - step_seg_a).dot(step_ab) / step_ab.length_squared(), 0.0, 1.0)
		var step_d := Vector2(x, z).distance_to(step_seg_a + step_ab * step_t)
		if step_d < 2.2:
			h = lerpf(h, lerpf(WATER_Y + 0.16, WATER_Y + 0.40, step_t), smoothstep_val(2.2, 0.9, step_d))

	# Natural Outer Mountain Rim Cliffs far out at 392m..448m
	var edge := maxf(absf(x), absf(z))
	if edge > 392.0:
		h += pow((edge - 392.0) / 10.5, 1.65) * 5.2
	return h

func biome_weights_at(x: float, z: float, y: float) -> Color:
	ensure_noise_initialized()
	# Multi-octave domain warp so biome borders meander organically along ridges & valleys with 90m-140m ecotones!
	var warp_x := x + noise_macro.get_noise_2d(x * 0.65 + 19.0, z * 0.65 - 23.0) * 34.0 + noise_detail.get_noise_2d(x * 0.8, z * 0.8) * 10.0
	var warp_z := z + noise_macro.get_noise_2d(x * 0.65 - 51.0, z * 0.65 + 41.0) * 34.0 + noise_detail.get_noise_2d(x * 0.8 + 30.0, z * 0.8) * 10.0

	var w_redwood := smoothstep_val(-28.0, -142.0, warp_x) * smoothstep_val(-180.0, -78.0, warp_z) * smoothstep_val(172.0, 68.0, warp_z)
	var w_volcano := smoothstep_val(-46.0, -172.0, warp_z)
	var g_warp_d  := Vector2(warp_x - 134.0, warp_z - 104.0).length()
	var c_warp_d  := Vector2(warp_x - CENOTE_CENTER.x, warp_z - CENOTE_CENTER.y).length()
	var w_grotto  := maxf(smoothstep_val(106.0, 24.0, g_warp_d), smoothstep_val(146.0, 42.0, c_warp_d))
	var w_beach   := smoothstep_val(42.0, 142.0, warp_z) * smoothstep_val(-16.0, 34.0, warp_x) * smoothstep_val(235.0, 152.0, warp_x) * (1.0 - w_grotto * 0.88)
	if y < WATER_Y + 0.65:
		w_beach = maxf(w_beach, 0.42 * (1.0 - w_volcano))
	return Color(w_redwood, w_volcano, w_grotto, w_beach)

func sample_atmosphere_at(pos: Vector3) -> Dictionary:
	var x := pos.x
	var z := pos.z
	if Vector2(x - 97.2, z - (-9.8)).length() < 8.8 and pos.y < 9.0:
		return {"fog": Color("#6cc8d6"), "fog_density": 0.0034}
	var bw := biome_weights_at(x, z, pos.y)
	var w_snow := snow_weight_at(x, z, pos.y)
	var w_highland := smoothstep_val(48.0, 125.0, x) * smoothstep_val(45.0, -10.0, z)
	var fog_col := Color("#8db8c2")
	var fog_den := 0.00145
	fog_col = fog_col.lerp(Color("#759c7e"), bw.r)
	fog_den = lerpf(fog_den, 0.0021, bw.r)
	fog_col = fog_col.lerp(Color("#94ccd4"), bw.a)
	fog_den = lerpf(fog_den, 0.00135, bw.a)
	fog_col = fog_col.lerp(Color("#88b8c7"), w_highland)
	fog_den = lerpf(fog_den, 0.00155, w_highland)
	fog_col = fog_col.lerp(Color("#7d5c50"), bw.g)
	fog_den = lerpf(fog_den, 0.0027, bw.g)
	fog_col = fog_col.lerp(Color("#3896a8"), bw.b)
	fog_den = lerpf(fog_den, 0.0036, bw.b)
	fog_col = fog_col.lerp(Color("#c4dce8"), w_snow)
	fog_den = lerpf(fog_den, 0.0024, w_snow)
	return {"fog": fog_col, "fog_density": fog_den}

func get_biome_at(pos: Vector3) -> Dictionary:
	var x := pos.x
	var z := pos.z
	if Vector2(x - 97.2, z - (-9.8)).length() < 8.8 and pos.y < 9.0:
		return {
			"name": "Cascade Veil Grotto (Hidden)",
			"sub": "Secret Cavern Behind Crystal Falls",
			"fog": Color("#6cc8d6"),
			"fog_density": 0.0034,
		}
	var bw := biome_weights_at(x, z, pos.y)
	var w_snow := snow_weight_at(x, z, pos.y)
	if Vector2(x - 134.0, z - 104.0).length() < 46.0 or Vector2(x - CENOTE_CENTER.x, z - CENOTE_CENTER.y).length() < 78.0 or bw.b > 0.52:
		return {
			"name": "Bioluminescent Spore Grotto & Cenote",
			"sub": "Abyssal Mycelium Canyon, Giant Mushroom Canopies & Cavespores",
			"fog": Color("#3896a8"),
			"fog_density": 0.0036,
		}
	if Vector2(x - GEOTHERMAL_CENTER.x, z - GEOTHERMAL_CENTER.y).length() < 44.0:
		return {
			"name": "Geothermal Travertine Terraces",
			"sub": "Steaming Mineral Hot-Springs, Sulfur Pools & Basalt Mesa",
			"fog": Color("#8fc9c4"),
			"fog_density": 0.0020,
		}
	if w_snow > 0.55:
		return {
			"name": "Frostpeak Glacial Massif",
			"sub": "Snow-Capped Alpine Peaks, Frozen Cirque Tarn & Ice Crystal Crags",
			"fog": Color("#c4dce8"),
			"fog_density": 0.0025,
		}
	if w_snow > 0.18:
		return {
			"name": "Subalpine Snowbound Taiga",
			"sub": "Frosted Fir Woods & Tundra Ecotone Climbing to Frostpeak",
			"fog": Color("#a9c9d8"),
			"fog_density": 0.0019,
		}
	if bw.g > 0.55:
		return {
			"name": "Mount Ignis Volcano & Lava Channels",
			"sub": "Smoking Magma Caldera, Flowing Lava Streams & Alpha Tyrannus",
			"fog": Color("#7d5c50"),
			"fog_density": 0.0028,
		}
	if bw.g > 0.20:
		return {
			"name": "Sun-Baked Foothills & Ash Scrub",
			"sub": "Dry Golden Steppe Transitioning to Northern Badlands",
			"fog": Color("#8b7c6e"),
			"fog_density": 0.0020,
		}
	if x > 62.0 and z < 36.0:
		return {
			"name": "Crystal Falls & Basalt Highlands",
			"sub": "Great Stone Archway, Twin Waterfalls & Iron-Sulfur Cliffs",
			"fog": Color("#88b8c7"),
			"fog_density": 0.0016,
		}
	if bw.r > 0.50:
		return {
			"name": "Titan Redwood & Amber Canopy",
			"sub": "Cathedral Redwoods, Tree-Fern Groves & Ancient Ruin",
			"fog": Color("#759c7e"),
			"fog_density": 0.0022,
		}
	if bw.r > 0.16:
		return {
			"name": "Western Redwood Foothill Woods",
			"sub": "Mixed Oak, Fir & Young Redwood Woodland Ecotone",
			"fog": Color("#80ab8e"),
			"fog_density": 0.0018,
		}
	if bw.a > 0.42 or (z > 84.0 and x > -12.0):
		return {
			"name": "Sanctuary Coral Lagoon",
			"sub": "Tropical Palm Cove, Sea-Arch & Grazing Herds",
			"fog": Color("#94ccd4"),
			"fog_density": 0.0014,
		}
	return {
		"name": "Sanctuary Overlook & River Valley",
		"sub": "Homestead Terrace, Explorer Trails & River Stepping-Stones",
		"fog": Color("#8db8c2"),
		"fog_density": 0.0015,
	}

# ==============================================================================
# PBR NORMAL-MAPPED TERRAIN MESH & WATER BODIES
# ==============================================================================
func build_terrain_and_waters() -> void:
	var tmat := ShaderMaterial.new()
	tmat.shader = TERRAIN_SHADER
	tmat.set_shader_parameter("tex_grass_alb", TEX_GRASS_ALB)
	tmat.set_shader_parameter("tex_grass_nrm", TEX_GRASS_NRM)
	tmat.set_shader_parameter("tex_duff_alb", TEX_DUFF_ALB)
	tmat.set_shader_parameter("tex_duff_nrm", TEX_DUFF_NRM)
	tmat.set_shader_parameter("tex_sand_alb", TEX_SAND_ALB)
	tmat.set_shader_parameter("tex_sand_nrm", TEX_SAND_NRM)
	tmat.set_shader_parameter("tex_rock_alb", TEX_ROCK_ALB)
	tmat.set_shader_parameter("tex_rock_nrm", TEX_ROCK_NRM)
	tmat.set_shader_parameter("water_level", WATER_Y)

	var terrain_body := StaticBody3D.new()
	terrain_body.name = "PrimevalTerrain"
	terrain_body.collision_layer = 1
	terrain_body.collision_mask = 0

	# Precompute grid heights, colors & trail UVs once so shared chunk borders have 0 seams!
	var steps := int((HALF_SIZE * 2.0) / GRID_STEP)
	var row_len := steps + 1
	var heights := PackedFloat32Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	heights.resize(row_len * row_len)
	colors.resize(row_len * row_len)
	uvs.resize(row_len * row_len)

	for gz in range(row_len):
		var z := -HALF_SIZE + float(gz) * GRID_STEP
		for gx in range(row_len):
			var x := -HALF_SIZE + float(gx) * GRID_STEP
			var idx := gz * row_len + gx
			var y := elevation(x, z)
			heights[idx] = y
			colors[idx] = biome_weights_at(x, z, y)
			var snow_w := snow_weight_at(x, z, y)
			var lava_h := lava_bank_heat_at(x, z)
			var packed_uv_y := snow_w if snow_w >= lava_h else -lava_h
			uvs[idx] = Vector2(trail_weight_at(x, z), packed_uv_y)

	# Build 6x6 Frustum-Culled Terrain Visual Chunks + Fast Unified Jolt Physics Faces
	var phys_faces := PackedVector3Array()
	phys_faces.resize(steps * steps * 6)
	var pf_i := 0
	var cells_per_chunk := steps / TERRAIN_CHUNKS

	for cz in range(TERRAIN_CHUNKS):
		var gz_start := cz * cells_per_chunk
		var gz_end := steps if cz == TERRAIN_CHUNKS - 1 else (cz + 1) * cells_per_chunk
		for cx in range(TERRAIN_CHUNKS):
			var gx_start := cx * cells_per_chunk
			var gx_end := steps if cx == TERRAIN_CHUNKS - 1 else (cx + 1) * cells_per_chunk

			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for gz in range(gz_start, gz_end):
				var z0 := -HALF_SIZE + float(gz) * GRID_STEP
				var z1 := z0 + GRID_STEP
				for gx in range(gx_start, gx_end):
					var x0 := -HALF_SIZE + float(gx) * GRID_STEP
					var x1 := x0 + GRID_STEP

					var i00 := gz * row_len + gx
					var i10 := i00 + 1
					var i01 := (gz + 1) * row_len + gx
					var i11 := i01 + 1

					var p00 := Vector3(x0, heights[i00], z0)
					var p10 := Vector3(x1, heights[i10], z0)
					var p01 := Vector3(x0, heights[i01], z1)
					var p11 := Vector3(x1, heights[i11], z1)

					st.set_color(colors[i00]); st.set_uv(uvs[i00]); st.add_vertex(p00)
					st.set_color(colors[i10]); st.set_uv(uvs[i10]); st.add_vertex(p10)
					st.set_color(colors[i01]); st.set_uv(uvs[i01]); st.add_vertex(p01)

					st.set_color(colors[i10]); st.set_uv(uvs[i10]); st.add_vertex(p10)
					st.set_color(colors[i11]); st.set_uv(uvs[i11]); st.add_vertex(p11)
					st.set_color(colors[i01]); st.set_uv(uvs[i01]); st.add_vertex(p01)

					phys_faces[pf_i] = p00; phys_faces[pf_i + 1] = p10; phys_faces[pf_i + 2] = p01
					phys_faces[pf_i + 3] = p10; phys_faces[pf_i + 4] = p11; phys_faces[pf_i + 5] = p01
					pf_i += 6

			st.generate_normals()
			var chunk_mi := MeshInstance3D.new()
			chunk_mi.mesh = st.commit()
			chunk_mi.material_override = tmat
			chunk_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			terrain_body.add_child(chunk_mi)

	var col := CollisionShape3D.new()
	var trimesh := ConcavePolygonShape3D.new()
	trimesh.set_faces(phys_faces)
	col.shape = trimesh
	terrain_body.add_child(col)
	add_child(terrain_body)

	var water_mat := ShaderMaterial.new()
	water_mat.shader = WATER_SHADER
	water_mat.set_shader_parameter("is_waterfall", false)

	var river_mi := MeshInstance3D.new()
	var r_plane := PlaneMesh.new()
	r_plane.size = Vector2(520.0, 44.0)
	r_plane.subdivide_width = 72
	r_plane.subdivide_depth = 10
	river_mi.mesh = r_plane
	river_mi.position = Vector3(-156.0, WATER_Y, -8.0)
	river_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	river_mi.material_override = water_mat
	add_child(river_mi)

	var lagoon_mi := MeshInstance3D.new()
	var l_plane := PlaneMesh.new()
	l_plane.size = Vector2(292.0, 286.0)
	l_plane.subdivide_width = 36
	l_plane.subdivide_depth = 32
	lagoon_mi.mesh = l_plane
	lagoon_mi.position = Vector3(96.0, WATER_Y, 224.0)
	lagoon_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lagoon_mi.material_override = water_mat
	add_child(lagoon_mi)

	# Contoured Upper Highland River Ribbon Mesh extended out to x=344.5m across the enlarged Eastern Basalt Mesa!
	var upper_water := MeshInstance3D.new()
	upper_water.name = "UpperHighlandRiver"
	var uw_st := SurfaceTool.new()
	uw_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var uw_steps_x := 68
	var uw_steps_z := 4
	var uw_x0 := 92.8
	var uw_x1 := 344.5
	for ix in range(uw_steps_x):
		var tx0 := float(ix) / float(uw_steps_x)
		var tx1 := float(ix + 1) / float(uw_steps_x)
		var wx0 := lerpf(uw_x0, uw_x1, tx0)
		var wx1 := lerpf(uw_x0, uw_x1, tx1)
		var zc0 := upper_river_center_z(wx0)
		var zc1 := upper_river_center_z(wx1)
		var hw0 := lerpf(5.35, 5.95, smoothstep_val(93.0, 105.5, wx0)) * lerpf(1.0, 0.55, smoothstep_val(336.0, 344.5, wx0))
		var hw1 := lerpf(5.35, 5.95, smoothstep_val(93.0, 105.5, wx1)) * lerpf(1.0, 0.55, smoothstep_val(336.0, 344.5, wx1))
		for iz in range(uw_steps_z):
			var fz0 := (float(iz) / float(uw_steps_z)) * 2.0 - 1.0
			var fz1 := (float(iz + 1) / float(uw_steps_z)) * 2.0 - 1.0
			var q00 := Vector3(wx0, 16.45, zc0 + fz0 * hw0)
			var q10 := Vector3(wx1, 16.45, zc1 + fz0 * hw1)
			var q01 := Vector3(wx0, 16.45, zc0 + fz1 * hw0)
			var q11 := Vector3(wx1, 16.45, zc1 + fz1 * hw1)
			var n_up := Vector3.UP
			uw_st.set_normal(n_up); uw_st.set_uv(Vector2(tx0, fz0 * 0.5 + 0.5)); uw_st.add_vertex(q00)
			uw_st.set_normal(n_up); uw_st.set_uv(Vector2(tx1, fz0 * 0.5 + 0.5)); uw_st.add_vertex(q10)
			uw_st.set_normal(n_up); uw_st.set_uv(Vector2(tx0, fz1 * 0.5 + 0.5)); uw_st.add_vertex(q01)

			uw_st.set_normal(n_up); uw_st.set_uv(Vector2(tx1, fz0 * 0.5 + 0.5)); uw_st.add_vertex(q10)
			uw_st.set_normal(n_up); uw_st.set_uv(Vector2(tx1, fz1 * 0.5 + 0.5)); uw_st.add_vertex(q11)
			uw_st.set_normal(n_up); uw_st.set_uv(Vector2(tx0, fz1 * 0.5 + 0.5)); uw_st.add_vertex(q01)
	upper_water.mesh = uw_st.commit()
	upper_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	upper_water.material_override = water_mat
	add_child(upper_water)

# ==============================================================================
# LANDMARKS, RIVER CROSSINGS, SECRET WATERFALL GROTTO & 5 ANCIENT RUINS
# ==============================================================================
func build_iconic_landmarks() -> void:
	build_twin_waterfalls_and_cavern()
	build_river_crossings_and_understory()
	build_natural_stone_arches()
	build_aberration_grotto_features()
	build_volcanic_caldera_features()
	build_snowy_mountain_features()
	build_expanded_biome_landmarks()

func spawn_static_prop(mesh_key: String, pos: Vector3, rot_deg: Vector3, scl: Vector3, add_col := true) -> Node3D:
	if not prop_meshes.has(mesh_key):
		return null
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees = rot_deg
	body.scale = scl
	body.collision_layer = 1 if add_col else 0
	body.collision_mask = 0
	var mi := MeshInstance3D.new()
	mi.mesh = prop_meshes[mesh_key]
	if mesh_key in ["Prop_TreeFern", "Prop_FlatRiverStone"]:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		small_prop_instances.append(mi)
	body.add_child(mi)
	if add_col:
		var col := CollisionShape3D.new()
		if mesh_key == "Prop_HollowLog":
			# Solid flat-topped timber footbridge BoxShape3D (excludes fern leaves & prevents ever falling inside!)
			var log_box := BoxShape3D.new()
			log_box.size = Vector3(10.5, 1.28, 1.44)
			col.shape = log_box
			col.position = Vector3(0.0, 0.64, 0.0)
		elif mesh_key in ["Prop_AncientRuinArch", "Prop_TitanFossil"]:
			col.shape = (prop_meshes[mesh_key] as Mesh).create_trimesh_shape()
		else:
			col.shape = (prop_meshes[mesh_key] as Mesh).create_convex_shape()
		body.add_child(col)
	landmarks_root.add_child(body)
	return body

func build_waterfall_spillway_bridge() -> StaticBody3D:
	# Sculpted watertight 3D Basalt Spillway Overhang & Vaulted Cavern Ceiling bridging x=91.7..109.2, z=-19.4..-0.2,
	# embedding its North, South & East flanks deep into the solid 17.7m cliff headlands so zero gaps exist anywhere!
	var nx := 18
	var nz := 26
	var x_min := 91.7
	var x_max := 109.2
	var z_min := -19.4
	var z_max := -0.2

	var top_grid: Array[Vector3] = []
	var bot_grid: Array[Vector3] = []
	var cols := nx + 1
	var rows := nz + 1
	top_grid.resize(rows * cols)
	bot_grid.resize(rows * cols)

	for iz in range(rows):
		var tz := float(iz) / float(nz)
		var z := lerpf(z_min, z_max, tz)
		var dz := z - (-9.8)
		var adz := absf(dz)
		for ix in range(cols):
			var tx := float(ix) / float(nx)
			var x := lerpf(x_min, x_max, tx)
			var n_val := noise_detail.get_noise_2d(x * 3.1, z * 3.1)

			# Top riverbed + north/south retaining ledges + central basalt divider splitting North (-13.0) & South (-6.6) chutes!
			var base_bed := lerpf(15.78, 13.25, smoothstep_val(93.4, 107.8, x))
			var outer_wall := smoothstep_val(4.95, 6.45, adz)
			var center_div := smoothstep_val(1.55, 0.42, adz) * smoothstep_val(100.5, 93.4, x)
			var y_top := base_bed + outer_wall * 2.15 + center_div * 1.95 + n_val * 0.12
			# Smoothly conform outer North/South/East rim margins directly into the rendered terrain triangles (zero step or gap!)
			var flank_blend := maxf(smoothstep_val(6.9, 9.1, adz), smoothstep_val(105.6, 108.8, x))
			if flank_blend > 0.0:
				var terr_y := terrain_mesh_height_at(x, z)
				y_top = lerpf(y_top, terr_y - 0.08, flank_blend)
			# Round off the very front lip (ix == 0) so water rolls smoothly over a curved stone brink
			if ix == 0 and adz < 6.8:
				var is_chute := (1.0 - outer_wall) * (1.0 - center_div)
				y_top -= lerpf(0.35, 0.55, is_chute)

			# Vaulted cavern ceiling underneath (y ~ 12.2..13.4m over Cascade Veil Grotto, rooted down to y=3.0m inside North/South/East cliffs!)
			var arch_z := clampf(1.0 - pow(adz / 6.8, 2.0), 0.0, 1.0)
			var cliff_root := maxf(smoothstep_val(100.8, 106.8, x), smoothstep_val(6.4, 8.2, adz))
			var front_lip := smoothstep_val(94.2, 91.7, x) * (1.0 - smoothstep_val(6.4, 8.0, adz))
			var vault_ceil := 11.4 + arch_z * 1.95 + n_val * 0.22
			var y_bot := lerpf(vault_ceil, 3.0, cliff_root)
			y_bot = lerpf(y_bot, y_top - 0.85, front_lip)
			if ix == 0 and adz < 6.8:
				y_bot = y_top - 0.42
			y_bot = minf(y_bot, y_top - 0.35)

			var idx := iz * cols + ix
			top_grid[idx] = Vector3(x, y_top, z)
			bot_grid[idx] = Vector3(x, y_bot, z)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var add_quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
		st.set_uv(Vector2(a.x * 0.2, a.z * 0.2)); st.add_vertex(a)
		st.set_uv(Vector2(b.x * 0.2, b.z * 0.2)); st.add_vertex(b)
		st.set_uv(Vector2(c.x * 0.2, c.z * 0.2)); st.add_vertex(c)
		st.set_uv(Vector2(b.x * 0.2, b.z * 0.2)); st.add_vertex(b)
		st.set_uv(Vector2(d.x * 0.2, d.z * 0.2)); st.add_vertex(d)
		st.set_uv(Vector2(c.x * 0.2, c.z * 0.2)); st.add_vertex(c)

	for iz in range(nz):
		for ix in range(nx):
			var i00 := iz * cols + ix
			var i10 := i00 + 1
			var i01 := (iz + 1) * cols + ix
			var i11 := i01 + 1
			# Top surface (+Y)
			add_quad.call(top_grid[i00], top_grid[i10], top_grid[i01], top_grid[i11])
			# Bottom cavern vault surface (-Y)
			add_quad.call(bot_grid[i01], bot_grid[i11], bot_grid[i00], bot_grid[i10])

	# Seal front brink (ix = 0), back wall (ix = nx), north flank (iz = 0) & south flank (iz = nz)
	for iz in range(nz):
		var f0 := iz * cols
		var f1 := (iz + 1) * cols
		add_quad.call(bot_grid[f0], top_grid[f0], bot_grid[f1], top_grid[f1])
		var b0 := iz * cols + nx
		var b1 := (iz + 1) * cols + nx
		add_quad.call(top_grid[b0], bot_grid[b0], top_grid[b1], bot_grid[b1])

	for ix in range(nx):
		var n0 := ix
		var n1 := ix + 1
		add_quad.call(top_grid[n0], bot_grid[n0], top_grid[n1], bot_grid[n1])
		var s0 := nz * cols + ix
		var s1 := s0 + 1
		add_quad.call(bot_grid[s0], top_grid[s0], bot_grid[s1], top_grid[s1])

	st.generate_normals()
	var bridge_mesh := st.commit()

	var body := StaticBody3D.new()
	body.name = "WaterfallSpillwayBridge"
	body.collision_layer = 1
	body.collision_mask = 0

	var mi := MeshInstance3D.new()
	mi.mesh = bridge_mesh
	mi.material_override = make_rock_mat(Color(0.54, 0.56, 0.58), 0.44, 0.36)
	body.add_child(mi)

	var col := CollisionShape3D.new()
	col.shape = bridge_mesh.create_trimesh_shape()
	body.add_child(col)
	landmarks_root.add_child(body)
	return body

func build_curved_waterfall_cascade(cascade_name: String, z_center: float, top_width: float, bottom_width: float, wf_mat: Material) -> MeshInstance3D:
	# Continuous 3D parabolic cascade: starts inside UpperHighlandRiver (x=94.2, y=16.46m), rolls over the x=91.7 basalt lip,
	# arcs cleanly through open air (x -> 87.7m, >10m clear of cavern wall), and plunges below WATER_Y (-0.35m) into 6.5m-deep water!
	var steps_v := 20
	var steps_u := 8
	var grid: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	var cols := steps_u + 1
	var rows := steps_v + 1
	grid.resize(rows * cols)
	uvs.resize(rows * cols)

	for iv in range(rows):
		var sv := float(iv) / float(steps_v)
		var cx := 0.0
		var cy := 0.0
		if sv <= 0.16:
			# Smooth horizontal approach & roll-over crest resting above the stone spillway chute
			var lt := sv / 0.16
			cx = lerpf(94.2, 91.15, lt)
			cy = 16.46 - pow(lt, 2.2) * 1.06
		else:
			# Ballistic free-fall trajectory into deep plunge pool
			var ft := (sv - 0.16) / 0.84
			cx = 91.15 - 2.95 * sin(ft * PI * 0.5) - 0.50 * ft
			cy = lerpf(15.40, WATER_Y - 0.60, ft * ft * 0.64 + ft * 0.36)

		var w_cur := lerpf(top_width, bottom_width, smoothstep_val(0.10, 1.0, sv))
		var camber := sin(clampf((sv - 0.10) / 0.90, 0.0, 1.0) * PI * 0.85) * 0.38
		for iu in range(cols):
			var su := float(iu) / float(steps_u)
			var lat := (su - 0.5) * w_cur
			var arch := sin(su * PI)
			var rib := sin(su * PI * 5.0) * 0.07 * smoothstep_val(0.12, 0.55, sv)
			var vx := cx - arch * camber - rib
			var vy := cy + arch * 0.04 * (1.0 - smoothstep_val(0.15, 0.40, sv))
			var vz := z_center + lat
			var idx := iv * cols + iu
			grid[idx] = Vector3(vx, vy, vz)
			uvs[idx] = Vector2(su, sv)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iv in range(steps_v):
		for iu in range(steps_u):
			var i00 := iv * cols + iu
			var i10 := i00 + 1
			var i01 := (iv + 1) * cols + iu
			var i11 := i01 + 1
			st.set_uv(uvs[i00]); st.add_vertex(grid[i00])
			st.set_uv(uvs[i10]); st.add_vertex(grid[i10])
			st.set_uv(uvs[i01]); st.add_vertex(grid[i01])

			st.set_uv(uvs[i10]); st.add_vertex(grid[i10])
			st.set_uv(uvs[i11]); st.add_vertex(grid[i11])
			st.set_uv(uvs[i01]); st.add_vertex(grid[i01])

	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = cascade_name
	mi.mesh = st.commit()
	mi.material_override = wf_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	landmarks_root.add_child(mi)
	return mi

func build_twin_waterfalls_and_cavern() -> void:
	var wf_mat := ShaderMaterial.new()
	wf_mat.shader = WATER_SHADER
	wf_mat.set_shader_parameter("is_waterfall", true)

	# 1. Solid 3D Basalt Spillway Overhang & Vaulted Cavern Ceiling connecting the upper river out to the waterfall brink!
	build_waterfall_spillway_bridge()

	# 2. Twin 3D curved parabolic waterfall cascades pouring from the twin spillway troughs into the deep plunge pool!
	build_curved_waterfall_cascade("WaterfallCascade_North", -13.0, 3.65, 4.25, wf_mat)
	build_curved_waterfall_cascade("WaterfallCascade_South", -6.6, 3.45, 3.95, wf_mat)

	for z_off: float in [-13.0, -6.6]:
		var foam_ring := MeshInstance3D.new()
		foam_ring.name = "WaterfallFoam_North" if z_off < -10.0 else "WaterfallFoam_South"
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.95
		cyl.bottom_radius = 2.55
		cyl.height = 0.16
		foam_ring.mesh = cyl
		foam_ring.position = Vector3(87.75, WATER_Y + 0.04, z_off)
		foam_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		foam_ring.material_override = wf_mat
		landmarks_root.add_child(foam_ring)

	# Stepping-stone path along the south plunge bank leading right behind the waterfalls!
	for st_p: Vector3 in [
		Vector3(85.5, WATER_Y + 0.08, -2.5),
		Vector3(89.0, WATER_Y + 0.14, -3.4),
		Vector3(92.5, WATER_Y + 0.22, -4.2),
		Vector3(95.2, WATER_Y + 0.30, -6.2),
	]:
		spawn_static_prop("Prop_FlatRiverStone", st_p, Vector3(0, rng.randf_range(0, 360), 0), Vector3(1.25, 1.1, 1.25))

	# Rising Waterfall Mist Spray at plunge impact zone
	var mist := GPUParticles3D.new()
	mist.amount = 42
	mist.lifetime = 2.8
	mist.position = Vector3(87.9, WATER_Y + 0.8, -9.8)
	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(2.0, 0.6, 5.4)
	pmat.direction = Vector3(-1.0, 0.85, 0.0)
	pmat.spread = 38.0
	pmat.initial_velocity_min = 1.6
	pmat.initial_velocity_max = 3.4
	pmat.gravity = Vector3(0.0, 0.45, 0.0)
	pmat.scale_min = 1.4
	pmat.scale_max = 2.8
	mist.process_material = pmat
	var sp_mesh := SphereMesh.new()
	sp_mesh.radius = 0.75; sp_mesh.height = 1.3
	var m_mat := StandardMaterial3D.new()
	m_mat.albedo_color = Color(0.88, 0.96, 1.0, 0.20)
	m_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sp_mesh.material = m_mat
	mist.draw_pass_1 = sp_mesh
	landmarks_root.add_child(mist)

	# Flanking Giant's Causeway Basalt Columns grounded directly into cliff flanks & shoreline bedrock
	for b_xz: Vector2 in [
		Vector2(92.0, -19.2), Vector2(92.2, 0.2),
		Vector2(87.5, -22.5), Vector2(88.0, 3.6), Vector2(78.5, -19.5)
	]:
		var by := maxf(WATER_Y - 0.45, terrain_mesh_height_at(b_xz.x, b_xz.y) - 0.55)
		spawn_static_prop("Prop_BasaltColumns", Vector3(b_xz.x, by, b_xz.y), Vector3(0, rng.randf_range(0, 360), 0), Vector3(2.1, 2.7, 2.1))

	# Stepped stone slabs up the northern Basalt Highland trail to the top-of-waterfall Sky-Watch Ruin!
	for ramp_xz: Vector2 in [
		Vector2(80.0, -23.0), Vector2(85.0, -28.5), Vector2(90.5, -32.5),
		Vector2(96.0, -35.5), Vector2(101.5, -33.5), Vector2(106.0, -29.5)
	]:
		var ry := terrain_mesh_height_at(ramp_xz.x, ramp_xz.y) - 0.08
		spawn_static_prop("Prop_FlatRiverStone", Vector3(ramp_xz.x, ry, ramp_xz.y),
			Vector3(0, rng.randf_range(0, 360), 0), Vector3(1.50, 1.25, 1.50))

func build_river_crossings_and_understory() -> void:
	# 1. Handcrafted River Stepping-Stone Ford directly north of Sanctuary Terrace (x ~ -4)!
	var ford_z := river_center_z(-4.0)
	for i in range(6):
		var sz := ford_z - 6.5 + float(i) * 2.6
		var sx := -4.0 + sin(float(i) * 1.4) * 0.9
		spawn_static_prop("Prop_FlatRiverStone", Vector3(sx, WATER_Y + 0.05, sz),
			Vector3(0, float(i) * 47.0, 0), Vector3(1.15, 1.0, 1.15))

	# 2. Solid, Walkable Fallen Mossy Redwood Log Footbridge spanning the Western River Narrows (-30)!
	var log_z := river_center_z(-30.0)
	var bridge_node := spawn_static_prop("Prop_HollowLog", Vector3(-30.0, WATER_Y - 0.08, log_z),
		Vector3(0.0, 90.0, 0.0), Vector3(1.75, 1.15, 1.55))
	if bridge_node:
		bridge_node.name = "RiverLogBridge"
	# Approach stepping slabs on both north & south riverbanks leading seamlessly onto the log bridge!
	for bank_z: float in [log_z + 8.6, log_z - 8.6]:
		var by := terrain_mesh_height_at(-30.0, bank_z) + 0.04
		spawn_static_prop("Prop_FlatRiverStone", Vector3(-30.0, by, bank_z),
			Vector3(0.0, 22.0, 0.0), Vector3(1.55, 1.25, 1.55))

	# 3. Fallen Mossy Redwood Trunks & Jurassic Tree-Fern Understory Groves across the expanded forest!
	for h_spot: Vector3 in [
		Vector3(-76.0, 0.0, 22.0), Vector3(-108.0, 0.0, -18.0), Vector3(-142.0, 0.0, 34.0),
		Vector3(-178.0, 0.0, -32.0), Vector3(-212.0, 0.0, 16.0), Vector3(-62.0, 0.0, 44.0),
		Vector3(82.0, 0.0, 48.0), Vector3(108.0, 0.0, 78.0)
	]:
		var h_fp := terrain_footprint_stats(h_spot.x, h_spot.z, 2.2)
		var hy := lerpf(float(h_fp["center"]), float(h_fp["min"]), 0.45) - 0.22
		spawn_static_prop("Prop_HollowLog", Vector3(h_spot.x, hy, h_spot.z),
			Vector3(rng.randf_range(-3, 3), rng.randf_range(0, 360), rng.randf_range(-4, 4)),
			Vector3.ONE * rng.randf_range(1.0, 1.42))

	# 135 Prehistoric Tree-Ferns blending gradually across humid Redwood floors, Waterfall Gorge, Cenote & Lagoon Jungle!
	for _i in range(135):
		var fx := rng.randf_range(-375.0, 325.0)
		var fz := rng.randf_range(-115.0, 345.0)
		if is_in_any_water_channel(fx, fz, 0.40): continue
		var fy := terrain_mesh_height_at(fx, fz)
		var bw := biome_weights_at(fx, fz, fy)
		var humid_prob := clampf(bw.r * 0.95 + bw.b * 0.95 + bw.a * 0.72, 0.0, 0.95)
		if Vector2(fx - 84.0, fz - (-10.0)).length() < 34.0:
			humid_prob = 0.88
		if rng.randf() > humid_prob: continue
		spawn_static_prop("Prop_TreeFern", Vector3(fx, fy - 0.12, fz),
			Vector3(0, rng.randf_range(0, 360), 0), Vector3.ONE * rng.randf_range(0.85, 1.45), false)

func build_expanded_biome_landmarks() -> void:
	# 1. Steaming Geothermal Travertine Hot-Spring Terraces (Expanded Eastern Basalt Highlands: 246, -72)
	var geo_root := Node3D.new()
	geo_root.name = "GeothermalTerracePools"
	landmarks_root.add_child(geo_root)

	var trav_mat := make_rock_mat(Color(1.16, 1.08, 0.90), 0.18, 0.42)
	var spring_water_mat := StandardMaterial3D.new()
	spring_water_mat.albedo_color = Color(0.14, 0.86, 0.78, 0.86)
	spring_water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spring_water_mat.roughness = 0.08
	spring_water_mat.emission_enabled = true
	spring_water_mat.emission = Color("#1dd4be")
	spring_water_mat.emission_energy_multiplier = 0.45

	var terraces := [
		{"off": Vector2(-8.5, -6.0), "rad": 9.2, "h": 1.65},
		{"off": Vector2(3.5, 1.5),   "rad": 11.4, "h": 1.15},
		{"off": Vector2(13.5, 9.5),  "rad": 8.4, "h": 0.68},
	]
	for t_def: Dictionary in terraces:
		var off: Vector2 = t_def["off"]
		var rad := float(t_def["rad"])
		var th := float(t_def["h"])
		var tx := GEOTHERMAL_CENTER.x + off.x
		var tz := GEOTHERMAL_CENTER.y + off.y
		var base_y := terrain_mesh_height_at(tx, tz)

		var basin := StaticBody3D.new()
		basin.position = Vector3(tx, base_y + th * 0.5 - 0.35, tz)
		basin.collision_layer = 1
		var b_mi := MeshInstance3D.new()
		var b_cyl := CylinderMesh.new()
		b_cyl.top_radius = rad
		b_cyl.bottom_radius = rad + 1.6
		b_cyl.height = th + 0.7
		b_cyl.radial_segments = 28
		b_mi.mesh = b_cyl
		b_mi.material_override = trav_mat
		basin.add_child(b_mi)

		var b_col := CollisionShape3D.new()
		var c_shp := CylinderShape3D.new()
		c_shp.radius = rad + 0.4
		c_shp.height = th + 0.7
		b_col.shape = c_shp
		basin.add_child(b_col)

		var pool_mi := MeshInstance3D.new()
		var p_cyl := CylinderMesh.new()
		p_cyl.top_radius = rad - 1.05
		p_cyl.bottom_radius = rad - 1.05
		p_cyl.height = 0.08
		p_cyl.radial_segments = 24
		pool_mi.mesh = p_cyl
		pool_mi.position = Vector3(0.0, (th + 0.7) * 0.5 + 0.03, 0.0)
		pool_mi.material_override = spring_water_mat
		pool_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		basin.add_child(pool_mi)
		geo_root.add_child(basin)

	var geo_steam := GPUParticles3D.new()
	geo_steam.amount = 36
	geo_steam.lifetime = 3.6
	geo_steam.position = Vector3(GEOTHERMAL_CENTER.x + 2.0, terrain_mesh_height_at(GEOTHERMAL_CENTER.x, GEOTHERMAL_CENTER.y) + 1.6, GEOTHERMAL_CENTER.y + 1.5)
	var gs_mat := ParticleProcessMaterial.new()
	gs_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	gs_mat.emission_box_extents = Vector3(14.0, 0.4, 11.0)
	gs_mat.direction = Vector3(0.15, 1.0, 0.05)
	gs_mat.spread = 24.0
	gs_mat.initial_velocity_min = 1.2
	gs_mat.initial_velocity_max = 2.6
	gs_mat.gravity = Vector3(0.1, 0.35, 0.0)
	gs_mat.scale_min = 1.8
	gs_mat.scale_max = 3.4
	geo_steam.process_material = gs_mat
	var gs_sp := SphereMesh.new(); gs_sp.radius = 0.85; gs_sp.height = 1.4
	var gs_m := StandardMaterial3D.new()
	gs_m.albedo_color = Color(0.86, 0.98, 0.96, 0.18)
	gs_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gs_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gs_sp.material = gs_m
	geo_steam.draw_pass_1 = gs_sp
	geo_root.add_child(geo_steam)

	for g_ang_i in range(6):
		var ga := float(g_ang_i) * (TAU / 6.0) + 0.3
		var gx_o := GEOTHERMAL_CENTER.x + cos(ga) * 24.5
		var gz_o := GEOTHERMAL_CENTER.y + sin(ga) * 22.5
		spawn_resource_node("metal_vein" if g_ang_i % 2 == 0 else "crystal_outcrop", gx_o, gz_o)

	# 2. Colossal Titan Ribcage Boneyard Tunnel (Expanded NW Volcanic Ash Badlands: -212, -184)
	var boneyard_root := Node3D.new()
	boneyard_root.name = "TitanRibcageBoneyard"
	landmarks_root.add_child(boneyard_root)
	for rib_i in range(5):
		var rt := float(rib_i) - 2.0
		var rx := BONEYARD_CENTER.x + rt * 7.4
		var rz := BONEYARD_CENTER.y + sin(rt * 0.65) * 4.2
		var ry := terrain_mesh_height_at(rx, rz) - 0.55
		var rib_sc := lerpf(2.35, 2.80, 1.0 - absf(rt) * 0.22)
		var rib_node := spawn_static_prop("Prop_TitanFossil", Vector3(rx, ry, rz),
			Vector3(rng.randf_range(-4, 4), 72.0 + rt * 9.5, rng.randf_range(-3, 3)),
			Vector3(rib_sc, rib_sc * 1.06, rib_sc))
		if rib_node and rib_i == 2:
			rib_node.name = "TitanBoneyardKeystoneRib"
	for b_flank: Vector2 in [Vector2(-232.0, -172.0), Vector2(-192.0, -198.0), Vector2(-226.0, -202.0), Vector2(-194.0, -168.0)]:
		var bfy := terrain_mesh_height_at(b_flank.x, b_flank.y) - 0.65
		spawn_static_prop("Prop_BasaltColumns", Vector3(b_flank.x, bfy, b_flank.y),
			Vector3(0, rng.randf_range(0, 360), 0), Vector3(2.2, 3.0, 2.2))

	# 3. Coral Atoll Sea-Arch Bridge & Twin Palm Sandbar Islands (Expanded Southern Coral Lagoon: 56,246 & 138,272)
	var sea_arch := build_stone_arch_assembly(Vector3(97.0, WATER_Y - 0.85, 259.0), 25.0, 13.5, -24.0)
	if sea_arch:
		sea_arch.name = "CoralAtollSeaArch"
	for stack_atoll: Vector3 in [
		Vector3(24.0, WATER_Y - 0.7, 268.0), Vector3(174.0, WATER_Y - 0.7, 246.0),
		Vector3(96.0, WATER_Y - 0.7, 312.0), Vector3(168.0, WATER_Y - 0.7, 308.0)
	]:
		spawn_static_prop("Prop_CragBoulder", stack_atoll, Vector3(10, rng.randf_range(0, 360), -6), Vector3(3.8, 7.8, 3.6))
	for isl_c: Vector2 in [ATOLL_WEST_CENTER, ATOLL_EAST_CENTER]:
		for p_i in range(7):
			var pa := float(p_i) * (TAU / 7.0) + 0.4
			var pr := rng.randf_range(6.5, 17.5)
			var px := isl_c.x + cos(pa) * pr
			var pz := isl_c.y + sin(pa) * pr
			if not is_near_explorer_ruin(px, pz, 8.5) and terrain_mesh_height_at(px, pz) > WATER_Y + 0.45:
				spawn_resource_node("tree", px, pz)

	# 4. Sunken Abyssal Mycelium Cenote (Expanded SE Bioluminescent Spore Biome: 254, 196)
	var cenote_root := Node3D.new()
	cenote_root.name = "AbyssalMyceliumCenote"
	landmarks_root.add_child(cenote_root)
	for c_rim_i in range(12):
		var ca := float(c_rim_i) * (TAU / 12.0)
		if cos(ca) < -0.45 and sin(ca) < -0.25:
			continue # Keep NW canyon approach unobstructed!
		var crx := CENOTE_CENTER.x + cos(ca) * 58.0
		var crz := CENOTE_CENTER.y + sin(ca) * 58.0
		var cry := terrain_mesh_height_at(crx, crz) + 1.8
		spawn_static_prop("Prop_CragBoulder", Vector3(crx, cry, crz),
			Vector3(16.0, rad_to_deg(-ca) + 90.0, 10.0), Vector3(5.8, 2.1, 5.0))
	for m_i in range(28):
		var m_rad := rng.randf_range(6.0, 52.0) if m_i < 20 else rng.randf_range(54.0, 92.0)
		var m_ang := rng.randf_range(0.0, TAU)
		var mx := CENOTE_CENTER.x + cos(m_ang) * m_rad
		var mz := CENOTE_CENTER.y + sin(m_ang) * m_rad
		var my := terrain_mesh_height_at(mx, mz) - 0.15
		var m_sc := rng.randf_range(2.4, 3.45) if m_i < 6 else (rng.randf_range(1.3, 2.35) if m_rad < 54.0 else rng.randf_range(0.75, 1.25))
		spawn_static_prop("Prop_BiolumeMushroom", Vector3(mx, my, mz),
			Vector3(0, rng.randf_range(0, 360), 0), Vector3.ONE * m_sc)
	for cl_i in range(5):
		var cla := float(cl_i) * (TAU / 5.0) + 0.2
		var c_lt := OmniLight3D.new()
		c_lt.light_color = Color("#1ff0e6") if cl_i % 2 == 0 else Color("#a64dff")
		c_lt.light_energy = 2.4
		c_lt.omni_range = 28.0
		c_lt.distance_fade_enabled = true
		c_lt.distance_fade_begin = 105.0
		c_lt.distance_fade_length = 28.0
		c_lt.position = Vector3(CENOTE_CENTER.x + cos(cla) * 22.0, terrain_mesh_height_at(CENOTE_CENTER.x, CENOTE_CENTER.y) + 4.2, CENOTE_CENTER.y + sin(cla) * 22.0)
		cenote_root.add_child(c_lt)

	# 5. Translucent Blue-Ice Glacier Archway (Expanded SW Frostpeak Glacial Pass: -204, 252)
	var ice_arch := Node3D.new()
	ice_arch.name = "GlacialIceArchway"
	ice_arch.position = Vector3(ICE_ARCH_CENTER.x, terrain_mesh_height_at(ICE_ARCH_CENTER.x, ICE_ARCH_CENTER.y) - 0.6, ICE_ARCH_CENTER.y)
	ice_arch.rotation_degrees.y = 36.0
	landmarks_root.add_child(ice_arch)

	var glacier_mat := StandardMaterial3D.new()
	glacier_mat.albedo_color = Color(0.66, 0.88, 0.99, 0.86)
	glacier_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glacier_mat.roughness = 0.12
	glacier_mat.metallic = 0.10
	glacier_mat.emission_enabled = true
	glacier_mat.emission = Color("#46b8e6")
	glacier_mat.emission_energy_multiplier = 0.30

	var ice_segs := 11
	var ice_span := 22.0
	var ice_h := 13.0
	for i_s in range(ice_segs):
		var it := float(i_s) / float(ice_segs - 1)
		var iang := it * PI
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		sb.position = Vector3(cos(iang) * (ice_span * 0.5), sin(iang) * ice_h, 0.0)
		sb.rotation.z = iang - PI * 0.5
		var imi := MeshInstance3D.new()
		var ibm := BoxMesh.new()
		var ithick := lerpf(3.4, 2.1, sin(iang))
		ibm.size = Vector3(3.8, ithick, 4.4)
		imi.mesh = ibm
		imi.material_override = glacier_mat
		sb.add_child(imi)
		var icol := CollisionShape3D.new()
		var ibx := BoxShape3D.new()
		ibx.size = ibm.size
		icol.shape = ibx
		sb.add_child(icol)
		ice_arch.add_child(sb)

	# 6. Prehistoric Amber Megalith Standing-Stone Circle (Expanded Deep Western Titan Redwoods: -276, 36)
	var mega_root := Node3D.new()
	mega_root.name = "AmberMegalithCircle"
	landmarks_root.add_child(mega_root)
	for st_i in range(8):
		var sa := float(st_i) * (TAU / 8.0) + 0.2
		var sx := AMBER_RING_CENTER.x + cos(sa) * 11.5
		var sz := AMBER_RING_CENTER.y + sin(sa) * 11.5
		var sy := terrain_mesh_height_at(sx, sz) - 0.65
		var pillar := spawn_static_prop("Prop_BasaltColumns", Vector3(sx, sy, sz),
			Vector3(rng.randf_range(-4, 4), rad_to_deg(-sa), 0), Vector3(1.85, 3.15, 1.85))
		if pillar and st_i == 0:
			pillar.name = "AmberMegalithKeystone"
	spawn_resource_node("crystal_outcrop", AMBER_RING_CENTER.x, AMBER_RING_CENTER.y)

func build_explorer_ruin_sites() -> void:
	# 5 Handcrafted Ancient Ruin & Explorer Relic Chest Sites across the expanded 640x640m island!
	var sites := [
		{
			"id": "waterfall_veil",
			"title": "Field Note I — The Cascade Veil Sanctum",
			"pos": Vector3(97.6, WATER_Y + 0.42, -9.8),
			"yaw": -90.0,
			"with_arch": false,
			"loot": {"spyglass": 1, "crystal": 4, "biolume_spore": 2},
			"lore": "\"Behind the twin torrents we found dry carved basalt and crystal lenses left by earlier surveyors. Wild beasts carry dormant chimeric sequences in their marrow...\""
		},
		{
			"id": "redwood_cathedral",
			"title": "Field Note II — Cathedral of Amber Giants",
			"pos": Vector3(-152.0, terrain_mesh_height_at(-152.0, 18.0), 18.0),
			"yaw": 65.0,
			"with_arch": true,
			"loot": {"amber_resin": 3, "tranq_arrow": 8, "bola": 3},
			"lore": "\"The fossilized sap bleeding from these towering redwoods preserves ancient thermal & alpha-crest sequences. Utahraptors prowl the fern hollows in coordinated pairs.\""
		},
		{
			"id": "highland_overlook",
			"title": "Field Note III — Basalt Sky-Watch Ruin",
			"pos": Vector3(110.0, terrain_mesh_height_at(110.0, -26.0), -26.0),
			"yaw": 45.0,
			"with_arch": true,
			"loot": {"metal_ingot": 6, "sulfur": 3, "crystal": 3},
			"lore": "\"From the upper waterfall brink the entire primeval basin unfolds—from the steaming northern caldera to the misty redwood canopy. Volcanic sulfur hardens dermal osteoderms.\""
		},
		{
			"id": "aberration_altar",
			"title": "Field Note IV — Sunken Mycelium Altar",
			"pos": Vector3(138.0, terrain_mesh_height_at(138.0, 106.5), 106.5),
			"yaw": -42.0,
			"with_arch": true,
			"loot": {"biolume_spore": 4, "crystal": 5, "narcotic": 4},
			"lore": "\"Perpetual twilight beneath the basalt shelf has birthed towering luminescent fungi. Splicing their spores awakens nocturnal dermal filigree and corrosive bio-glands.\""
		},
		{
			"id": "leviathan_camp",
			"title": "Field Note V — Threshold of the Alpha Caldera",
			"pos": Vector3(-4.0, terrain_mesh_height_at(-4.0, -132.0), -132.0),
			"yaw": 12.0,
			"with_arch": false,
			"loot": {"apex_marrow": 3, "venom_gland": 3, "prime_meat": 4},
			"lore": "\"Even the leviathan whose ribs arch overhead fell to whatever rules the northern crater. Bring an imprinted, multi-mutated pack before challenging the Alpha Tyrannus.\""
		},
		{
			"id": "geothermal_sanctuary",
			"title": "Field Note VI — The Travertine Vapor Pools",
			"pos": Vector3(GEOTHERMAL_CENTER.x - 16.5, terrain_mesh_height_at(GEOTHERMAL_CENTER.x - 16.5, GEOTHERMAL_CENTER.y + 8.0), GEOTHERMAL_CENTER.y + 8.0),
			"yaw": -55.0,
			"with_arch": true,
			"loot": {"sulfur": 5, "metal_ingot": 6, "tranq_dart": 4},
			"lore": "\"Mineral-rich geothermal vents bubble across the eastern basalt mesa, precipitating pure sulfur and crystal salts along stepped travertine basins.\""
		},
		{
			"id": "coral_atoll_shrine",
			"title": "Field Note VII — Shrine of the Turquoise Atoll",
			"pos": Vector3(ATOLL_EAST_CENTER.x, terrain_mesh_height_at(ATOLL_EAST_CENTER.x, ATOLL_EAST_CENTER.y), ATOLL_EAST_CENTER.y),
			"yaw": -125.0,
			"with_arch": true,
			"loot": {"crystal": 6, "amber_resin": 3, "prime_meat": 4},
			"lore": "\"Beyond the coral sea-arch lie sunlit sandbars patrolled by sail-backed Spinosaurus. Their amphibious metabolism thrives in the deep turquoise channels.\""
		},
		{
			"id": "glacial_ice_sanctum",
			"title": "Field Note VIII — Under the Frosthorn Glacier Arch",
			"pos": Vector3(ICE_ARCH_CENTER.x + 6.5, terrain_mesh_height_at(ICE_ARCH_CENTER.x + 6.5, ICE_ARCH_CENTER.y - 7.5), ICE_ARCH_CENTER.y - 7.5),
			"yaw": 36.0,
			"with_arch": false,
			"loot": {"biolume_spore": 4, "apex_marrow": 2, "tranq_dart": 5},
			"lore": "\"Wind-carved blue ice bridges the pass between Frostpeak and the western horn. Woolly Rhinos graze the subzero drifts, impervious to the blizzard.\""
		},
	]

	for s: Dictionary in sites:
		var pos: Vector3 = s["pos"]
		var yaw_d := float(s["yaw"])
		if bool(s["with_arch"]):
			spawn_static_prop("Prop_AncientRuinArch", pos, Vector3(0.0, yaw_d, 0.0), Vector3.ONE * 1.12)

		var chest_offset := Vector3(0.0, 0.68 if bool(s["with_arch"]) else 0.0, 0.15).rotated(Vector3.UP, deg_to_rad(yaw_d))
		var chest := StaticBody3D.new()
		chest.position = pos + chest_offset
		chest.rotation_degrees.y = yaw_d
		chest.collision_layer = 3
		chest.collision_mask = 0
		chest.add_to_group("structures")
		chest.add_to_group("explorer_caches")
		chest.set_meta("struct_id", "explorer_chest")
		chest.set_meta("relic_id", str(s["id"]))
		chest.set_meta("relic_title", str(s["title"]))
		chest.set_meta("relic_lore", str(s["lore"]))
		chest.set_meta("relic_loot", s["loot"])
		chest.set_meta("opened", false)
		chest.set_meta("label", "Ancient Explorer Relic Coffer [Press E to Recover Field Note & Relics!]")

		var c_mi := MeshInstance3D.new()
		c_mi.mesh = prop_meshes.get("Prop_ExplorerChest")
		chest.add_child(c_mi)

		var col := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(1.25, 0.90, 0.85)
		col.shape = bx
		col.position = Vector3(0, 0.45, 0)
		chest.add_child(col)

		var glow := OmniLight3D.new()
		glow.light_color = Color("#ffba42")
		glow.light_energy = 1.65
		glow.omni_range = 9.5
		glow.distance_fade_enabled = true
		glow.distance_fade_begin = 38.0
		glow.distance_fade_length = 12.0
		glow.position = Vector3(0, 1.15, 0)
		chest.add_child(glow)

		add_station_sign(chest, "📜 Ancient Explorer Relic\n[E] Inspect & Claim", Vector3(0, 1.45, 0), Color("#ffe38f"))
		structures_root.add_child(chest)

func build_natural_stone_arches() -> void:
	build_stone_arch_assembly(Vector3(48.0, elevation(48.0, 10.0) - 0.5, 10.0), 19.0, 12.0, 22.0)
	build_stone_arch_assembly(Vector3(28.0, WATER_Y - 0.8, 134.0), 18.0, 11.0, -18.0)
	for stack_p: Vector3 in [Vector3(76.0, WATER_Y - 0.6, 154.0), Vector3(12.0, WATER_Y - 0.5, 164.0), Vector3(52.0, WATER_Y - 0.6, 190.0)]:
		spawn_static_prop("Prop_CragBoulder", stack_p, Vector3(12, 40, -8), Vector3(3.6, 7.2, 3.4))

func build_stone_arch_assembly(center: Vector3, span: float, arch_height: float, yaw_deg: float) -> Node3D:
	var arch_root := Node3D.new()
	arch_root.position = center
	arch_root.rotation_degrees.y = yaw_deg
	landmarks_root.add_child(arch_root)

	var seg_count := 9
	for i in range(seg_count):
		var t := float(i) / float(seg_count - 1)
		var ang := t * PI
		var lx := cos(ang) * (span * 0.5)
		var ly := sin(ang) * arch_height
		var seg_body := StaticBody3D.new()
		seg_body.collision_layer = 1
		seg_body.position = Vector3(lx, ly, 0.0)
		seg_body.rotation.z = ang - PI * 0.5
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get("Prop_CragBoulder")
		var thickness := lerpf(2.8, 1.85, sin(ang))
		mi.scale = Vector3(2.4, thickness, 2.6)
		seg_body.add_child(mi)
		if prop_meshes.has("Prop_CragBoulder"):
			var col := CollisionShape3D.new()
			var bx := BoxShape3D.new()
			bx.size = Vector3(4.2, 2.4 * thickness, 4.4)
			col.shape = bx
			seg_body.add_child(col)
		arch_root.add_child(seg_body)
	return arch_root

func build_aberration_grotto_features() -> void:
	var g_center := Vector2(134.0, 104.0)
	for i in range(10):
		var ang := float(i) * (TAU / 10.0)
		if cos(ang) < -0.45 and sin(ang) < 0.0:
			continue
		var rx := g_center.x + cos(ang) * 32.0
		var rz := g_center.y + sin(ang) * 32.0
		var ry := elevation(rx, rz) + 2.2
		spawn_static_prop("Prop_CragBoulder", Vector3(rx, ry, rz),
			Vector3(18.0, rad_to_deg(-ang) + 90.0, 12.0), Vector3(5.2, 1.9, 4.6))

	# Giant bioluminescent mushrooms inside the grotto + smaller pioneer mushrooms creeping out into the twilight fern ecotone!
	for i in range(24):
		var rad := rng.randf_range(5.5, 34.0) if i < 16 else rng.randf_range(35.0, 72.0)
		var ang := rng.randf_range(0.0, TAU)
		var mx := g_center.x + cos(ang) * rad
		var mz := g_center.y + sin(ang) * rad
		if Vector2(mx - 138.0, mz - 106.5).length() < 5.5: continue
		var my := elevation(mx, mz) - 0.1
		var sc := rng.randf_range(1.25, 2.55) if rad < 35.0 else rng.randf_range(0.65, 1.20)
		spawn_static_prop("Prop_BiolumeMushroom", Vector3(mx, my, mz),
			Vector3(0, rng.randf_range(0, 360), 0), Vector3.ONE * sc)

	for l_i in range(4):
		var ang := float(l_i) * (TAU / 4.0) + 0.4
		var gl := OmniLight3D.new()
		gl.light_color = Color("#24e8f5") if l_i % 2 == 0 else Color("#9d3dff")
		gl.light_energy = 2.2
		gl.omni_range = 24.0
		gl.distance_fade_enabled = true
		gl.distance_fade_begin = 95.0
		gl.distance_fade_length = 25.0
		gl.position = Vector3(g_center.x + cos(ang) * 13.0, elevation(g_center.x, g_center.y) + 3.4, g_center.y + sin(ang) * 13.0)
		landmarks_root.add_child(gl)

func build_lava_stream_ribbon(pts: Array, width: float, mat: Material, stream_name: String) -> MeshInstance3D:
	var dense: Array[Vector3] = []
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var sub := 4
		for s in range(sub):
			dense.append(a.lerp(b, float(s) / float(sub)))
	dense.append(pts[pts.size() - 1] as Vector3)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_w := width * 0.5
	var dist_accum := 0.0
	var rows: Array[Array] = []
	var uvy_list: Array[float] = []

	for i in range(dense.size()):
		var p: Vector3 = dense[i]
		if i > 0:
			dist_accum += p.distance_to(dense[i - 1])
		var prev_p: Vector3 = dense[maxi(0, i - 1)]
		var next_p: Vector3 = dense[mini(dense.size() - 1, i + 1)]
		var dir_xz := Vector2(next_p.x - prev_p.x, next_p.z - prev_p.z).normalized()
		var lat := Vector3(-dir_xz.y, 0.0, dir_xz.x)
		var p_left := p - lat * half_w + Vector3(0.0, -0.22, 0.0)
		var p_mid  := p + Vector3(0.0, 0.05, 0.0)
		var p_right := p + lat * half_w + Vector3(0.0, -0.22, 0.0)
		rows.append([p_left, p_mid, p_right])
		uvy_list.append(dist_accum / 6.5)

	for i in range(rows.size() - 1):
		var r0: Array = rows[i]
		var r1: Array = rows[i + 1]
		var v0 := uvy_list[i]
		var v1 := uvy_list[i + 1]
		for seg in range(2):
			var u0 := float(seg) * 0.5
			var u1 := float(seg + 1) * 0.5
			var a00: Vector3 = r0[seg]
			var a10: Vector3 = r0[seg + 1]
			var a01: Vector3 = r1[seg]
			var a11: Vector3 = r1[seg + 1]
			st.set_uv(Vector2(u0, v0)); st.add_vertex(a00)
			st.set_uv(Vector2(u1, v0)); st.add_vertex(a10)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(a11)

			st.set_uv(Vector2(u0, v0)); st.add_vertex(a00)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(a11)
			st.set_uv(Vector2(u0, v1)); st.add_vertex(a01)

	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = stream_name
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	landmarks_root.add_child(mi)
	return mi

func build_volcanic_caldera_features() -> void:
	spawn_static_prop("Prop_TitanFossil", Vector3(-1.5, terrain_mesh_height_at(-1.5, -133.5) - 0.45, -133.5),
		Vector3(0, 12.0, 0), Vector3(1.60, 1.60, 1.60))
	spawn_static_prop("Prop_TitanFossil", Vector3(-28.0, terrain_mesh_height_at(-28.0, -166.0) - 0.55, -166.0),
		Vector3(6.0, -42.0, 4.0), Vector3(1.90, 1.80, 1.90))
	spawn_static_prop("Prop_TitanFossil", Vector3(68.0, WATER_Y - 0.25, 132.0),
		Vector3(4.0, 64.0, -5.0), Vector3(1.20, 1.20, 1.20))

	var lava_pool_mat := ShaderMaterial.new()
	lava_pool_mat.shader = LAVA_SHADER
	lava_pool_mat.set_shader_parameter("is_pool", true)
	lava_pool_mat.set_shader_parameter("flow_speed", 0.22)

	var lava_stream_mat := ShaderMaterial.new()
	lava_stream_mat.shader = LAVA_SHADER
	lava_stream_mat.set_shader_parameter("is_pool", false)
	lava_stream_mat.set_shader_parameter("flow_speed", 0.44)

	# 1. Spawn the 3 Geologically Ordered Magma Pools (Summit Caldera Lake + West & East Foothill Catch-Pools)
	for pool: Dictionary in LAVA_POOLS:
		var pc: Vector2 = pool["center"]
		var pr := float(pool["radius"])
		var py := float(pool["lava_y"])
		var p_mi := MeshInstance3D.new()
		p_mi.name = str(pool["name"])
		var cyl := CylinderMesh.new()
		cyl.top_radius = pr + 0.65
		cyl.bottom_radius = pr + 0.85
		cyl.height = 0.26
		cyl.radial_segments = 32
		p_mi.mesh = cyl
		p_mi.position = Vector3(pc.x, py, pc.y)
		p_mi.material_override = lava_pool_mat
		p_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		landmarks_root.add_child(p_mi)

		var p_glow := OmniLight3D.new()
		p_glow.light_color = Color("#ff5e1f")
		p_glow.light_energy = 3.2 if pr > 16.0 else 2.2
		p_glow.omni_range = 36.0 if pr > 16.0 else 23.0
		p_glow.distance_fade_enabled = true
		p_glow.distance_fade_begin = 135.0
		p_glow.distance_fade_length = 30.0
		p_glow.position = Vector3(pc.x, py + 2.6, pc.y)
		landmarks_root.add_child(p_glow)

	# 2. Spawn the 2 Dedicated Downhill Flowing Lava Stream Ribbons inside their carved basalt trenches!
	for s_idx in range(LAVA_STREAMS.size()):
		build_lava_stream_ribbon(LAVA_STREAMS[s_idx], 7.1, lava_stream_mat, "LavaStream_%d" % s_idx)

	# 3. Rising Volcanic Embers above Mount Ignis Summit Caldera
	var ember_mat := StandardMaterial3D.new()
	ember_mat.albedo_color = Color("#ff6a1a")
	ember_mat.emission_enabled = true
	ember_mat.emission = Color("#ff5914")
	ember_mat.emission_energy_multiplier = 3.2

	var summit_y := 22.80
	var embers := GPUParticles3D.new()
	embers.amount = 42
	embers.lifetime = 3.8
	embers.position = Vector3(VOLCANO_CENTER.x, summit_y + 0.6, VOLCANO_CENTER.y)
	var ep := ParticleProcessMaterial.new()
	ep.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	ep.emission_sphere_radius = 15.0
	ep.direction = Vector3(0, 1, 0)
	ep.spread = 24.0
	ep.initial_velocity_min = 2.2
	ep.initial_velocity_max = 5.0
	ep.gravity = Vector3(0.25, 0.85, 0.0)
	embers.process_material = ep
	var e_sp := SphereMesh.new()
	e_sp.radius = 0.16; e_sp.height = 0.32
	e_sp.material = ember_mat
	embers.draw_pass_1 = e_sp
	landmarks_root.add_child(embers)

	# Jagged Basalt Spires crowning the Mount Ignis Caldera Rim (skipping West/East Lava Breach Channels & South Overlook!)
	for c_i in range(14):
		var ang := float(c_i) * (TAU / 14.0)
		var cx := VOLCANO_CENTER.x + cos(ang) * 25.5
		var cz := VOLCANO_CENTER.y + sin(ang) * 25.5
		if is_in_lava_hazard(cx, cz, 4.5):
			continue
		if absf(cx) < 6.5 and cz > VOLCANO_CENTER.y:
			continue
		var c_fp := terrain_footprint_stats(cx, cz, 2.2)
		var cy := lerpf(float(c_fp["center"]), float(c_fp["min"]), 0.45) - 0.65
		spawn_static_prop("Prop_BasaltColumns", Vector3(cx, cy, cz),
			Vector3(rng.randf_range(-8, 8), rng.randf_range(0, 360), 0), Vector3(2.0, 2.7, 2.0))

func build_snowy_mountain_features() -> void:
	# 1. Walkable Translucent Glacier-Ice Frozen Alpine Tarn nestled in the Frostpeak Cirque (-68, 174)!
	var tarn_body := StaticBody3D.new()
	tarn_body.name = "FrozenAlpineTarn"
	tarn_body.position = Vector3(FROZEN_TARN_CENTER.x, FROZEN_TARN_Y, FROZEN_TARN_CENTER.y)
	tarn_body.collision_layer = 1
	tarn_body.collision_mask = 0

	var ice_mat := StandardMaterial3D.new()
	ice_mat.albedo_color = Color(0.74, 0.90, 0.98, 0.88)
	ice_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ice_mat.roughness = 0.14
	ice_mat.metallic = 0.08
	ice_mat.emission_enabled = true
	ice_mat.emission = Color("#56b7d6")
	ice_mat.emission_energy_multiplier = 0.22

	var ice_mi := MeshInstance3D.new()
	var ice_cyl := CylinderMesh.new()
	ice_cyl.top_radius = 16.8
	ice_cyl.bottom_radius = 17.2
	ice_cyl.height = 0.32
	ice_cyl.radial_segments = 32
	ice_mi.mesh = ice_cyl
	ice_mi.material_override = ice_mat
	ice_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tarn_body.add_child(ice_mi)

	var ice_col := CollisionShape3D.new()
	var ice_shp := CylinderShape3D.new()
	ice_shp.radius = 16.8
	ice_shp.height = 0.36
	ice_col.shape = ice_shp
	tarn_body.add_child(ice_col)
	landmarks_root.add_child(tarn_body)

	# 2. Wind-Carved Alpine Granite Crags & Glacial Ice-Crystal Spires ringing Frostpeak & Cirque Tarn
	for crag_i in range(10):
		var ang := float(crag_i) * (TAU / 10.0) + 0.35
		# Leave the northern Trail 7 approach open into the Frozen Tarn!
		if sin(ang) < -0.55:
			continue
		var rx := FROZEN_TARN_CENTER.x + cos(ang) * 20.5
		var rz := FROZEN_TARN_CENTER.y + sin(ang) * 20.5
		var crag_fp := terrain_footprint_stats(rx, rz, 2.5)
		var crag_y := lerpf(float(crag_fp["center"]), float(crag_fp["min"]), 0.45) - 0.55
		spawn_static_prop("Prop_CragBoulder", Vector3(rx, crag_y, rz),
			Vector3(rng.randf_range(-10, 10), rng.randf_range(0, 360), rng.randf_range(-8, 8)),
			Vector3(2.4, 2.8, 2.3))

	# Harvestable Glacial Crystal & Iron-Rich Alpine Veins along Frostpeak's ridges
	for ridge_pt: Vector2 in [
		Vector2(-84.0, 184.0), Vector2(-54.0, 182.0), Vector2(-78.0, 198.0),
		Vector2(-108.0, 196.0), Vector2(-92.0, 210.0), Vector2(-46.0, 204.0),
	]:
		var g_pt := snap_to_gentle_ledge(ridge_pt.x, ridge_pt.y, 1.20)
		spawn_resource_node("crystal_outcrop", g_pt.x, g_pt.y)

	for ore_pt: Vector2 in [
		Vector2(-80.0, 166.0), Vector2(-98.0, 182.0), Vector2(-60.0, 194.0),
		Vector2(-112.0, 208.0), Vector2(-40.0, 212.0),
	]:
		var o_pt := snap_to_gentle_ledge(ore_pt.x, ore_pt.y, 1.35)
		spawn_resource_node("metal_vein", o_pt.x, o_pt.y)

	# 3. Lightweight Drifting Alpine Snowfall Particles across Frostpeak Massif & Cirque Tarn
	var snow_fx := GPUParticles3D.new()
	snow_fx.name = "FrostpeakSnowfall"
	snow_fx.amount = 68
	snow_fx.lifetime = 5.5
	snow_fx.visibility_aabb = AABB(Vector3(-95.0, -28.0, -95.0), Vector3(190.0, 64.0, 190.0))
	snow_fx.position = Vector3(-80.0, 34.0, 190.0)
	var spm := ParticleProcessMaterial.new()
	spm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	spm.emission_box_extents = Vector3(78.0, 12.0, 72.0)
	spm.direction = Vector3(0.28, -1.0, -0.18)
	spm.spread = 22.0
	spm.initial_velocity_min = 2.4
	spm.initial_velocity_max = 4.2
	spm.gravity = Vector3(0.35, -1.1, -0.20)
	spm.scale_min = 0.65
	spm.scale_max = 1.35
	snow_fx.process_material = spm

	var flake_q := SphereMesh.new()
	flake_q.radius = 0.11; flake_q.height = 0.22
	flake_q.radial_segments = 6; flake_q.rings = 3
	var flake_mat := StandardMaterial3D.new()
	flake_mat.albedo_color = Color(0.95, 0.98, 1.0, 0.78)
	flake_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flake_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flake_q.material = flake_mat
	snow_fx.draw_pass_1 = flake_q
	landmarks_root.add_child(snow_fx)

# ==============================================================================
# 3-LAYER BOTANICAL GROUND ECOSYSTEM (CUTOUT GRASS, PINNATE FERNS & CATTAIL REEDS)
# ==============================================================================
func make_crossed_card_mesh(width: float, height: float, planes := 3, tilt_out := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p_i in range(planes):
		var ang := float(p_i) * (PI / float(planes))
		var dx := cos(ang) * (width * 0.5)
		var dz := sin(ang) * (width * 0.5)
		var ox := -sin(ang) * tilt_out
		var oz := cos(ang) * tilt_out
		var p0 := Vector3(-dx, 0.0, -dz)
		var p1 := Vector3(dx, 0.0, dz)
		var p2 := Vector3(dx + ox, height, dz + oz)
		var p3 := Vector3(-dx + ox, height, -dz + oz)
		var n := Vector3(0.0, 1.0, 0.0)
		# UV.y = 1.0 at bottom root (p0,p1), UV.y = 0.0 at top blade tip (p3,p2)!
		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p1)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)

		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p3)
	return st.commit()

func make_rosette_fern_mesh(radius: float, height: float, fronds := 5) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f_i in range(fronds):
		var ang := float(f_i) * (TAU / float(fronds))
		var fwd := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-sin(ang), 0.0, cos(ang)) * (radius * 0.44)
		var p0 := -side * 0.35
		var p1 := side * 0.35
		var p2 := fwd * radius + side + Vector3(0, height, 0)
		var p3 := fwd * radius - side + Vector3(0, height, 0)
		var n := Vector3(0.0, 1.0, 0.0)
		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p1)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)

		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p2)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p3)
	return st.commit()

func build_ground_foliage_multimesh() -> void:
	ground_clutter_mats.clear()
	ground_clutter_chunks.clear()

	# 1. Botanical Wildflower & Meadow Grass Tufts (2-plane crossed tuft = 33% fewer vertices with full 360 look!)
	var grass_mesh := make_crossed_card_mesh(1.15, 0.98, 2, 0.12)
	var grass_mat := make_foliage_mat(TEX_GRASS_TUFT, Color.WHITE, 0.18, true)
	grass_mat.set_shader_parameter("fade_dist", 70.0)
	ground_clutter_mats.append(grass_mat)
	grass_mesh.surface_set_material(0, grass_mat)

	var g_xforms: Array[Transform3D] = []
	var g_cols: Array[Color] = []
	for _i in range(12400):
		var gx := rng.randf_range(-384.0, 384.0)
		var gz := rng.randf_range(-372.0, 384.0)
		if is_in_upper_river_or_spillway(gx, gz, 0.45): continue
		if Vector2(gx - GEOTHERMAL_CENTER.x, gz - GEOTHERMAL_CENTER.y).length() < 23.0: continue
		var gy := elevation(gx, gz)
		if gy < WATER_Y + 0.25: continue
		if trail_weight_at(gx, gz) > 0.38: continue
		if is_in_lava_hazard(gx, gz, 2.5): continue
		if Vector2(gx - FROZEN_TARN_CENTER.x, gz - FROZEN_TARN_CENTER.y).length() < 18.5: continue
		if absf(elevation(gx + 1.2, gz) - gy) > 0.85 or absf(elevation(gx, gz + 1.2) - gy) > 0.85:
			continue
		var bw := biome_weights_at(gx, gz, gy)
		var w_snow_g := snow_weight_at(gx, gz, gy)
		# Gradual grass thinning across deep volcanic badlands AND high alpine snowpack!
		if rng.randf() < maxf(smoothstep_val(0.22, 0.78, bw.g), smoothstep_val(0.32, 0.84, w_snow_g)):
			continue

		var base_meadow := Color(0.46, 0.50, 0.42, 0.0).lightened(rng.randf_range(-0.05, 0.05))
		var tint := base_meadow
		tint = tint.lerp(Color(0.35, 0.46, 0.36, 0.0), bw.r)
		tint = tint.lerp(Color(0.54, 0.54, 0.40, 0.0), bw.a)
		tint = tint.lerp(Color(0.60, 0.50, 0.32, 0.0), clampf(bw.g * 1.6, 0.0, 1.0)) # Golden savanna grass ecotone!
		tint = tint.lerp(Color(0.54, 0.62, 0.68, 0.0), clampf(w_snow_g * 1.5, 0.0, 1.0)) # Frosted silver subalpine tundra!
		tint = tint.lerp(Color(0.26, 0.56, 0.58, 1.15), bw.b)

		var sc_h := rng.randf_range(0.68, 1.28) * lerpf(1.0, 0.65, maxf(bw.g, w_snow_g))
		var sc_w := rng.randf_range(0.82, 1.32)

		var b := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(sc_w, sc_h, sc_w))
		g_xforms.append(Transform3D(b, Vector3(gx, gy - 0.04, gz)))
		g_cols.append(tint)
	spawn_multimesh_layer("PrimevalGroundFoliage", grass_mesh, g_xforms, g_cols)

	# 2. Broad Pinnate Forest & Ravine Ground Ferns (4-frond rosette, smooth ecotone density)
	var fern_mesh := make_rosette_fern_mesh(1.18, 0.72, 4)
	var fern_mat := make_foliage_mat(TEX_PINNATE_FROND, Color.WHITE, 0.16, true)
	fern_mat.set_shader_parameter("fade_dist", 70.0)
	ground_clutter_mats.append(fern_mat)
	fern_mesh.surface_set_material(0, fern_mat)

	var f_xforms: Array[Transform3D] = []
	var f_cols: Array[Color] = []
	for _i in range(4600):
		var fx := rng.randf_range(-382.0, 375.0)
		var fz := rng.randf_range(-225.0, 375.0)
		if is_in_upper_river_or_spillway(fx, fz, 0.45): continue
		if Vector2(fx - GEOTHERMAL_CENTER.x, fz - GEOTHERMAL_CENTER.y).length() < 23.0: continue
		var fy := elevation(fx, fz)
		if fy < WATER_Y + 0.25 or trail_weight_at(fx, fz) > 0.45 or is_in_lava_hazard(fx, fz, 2.5): continue
		var bw := biome_weights_at(fx, fz, fy)
		var w_snow_f := snow_weight_at(fx, fz, fy)
		var keep_prob := lerpf(0.16, 0.90, clampf(bw.r + bw.b + bw.a * 0.45, 0.0, 1.0)) * (1.0 - smoothstep_val(0.12, 0.55, maxf(bw.g, w_snow_f)))
		if Vector2(fx - 84.0, fz - (-10.0)).length() < 38.0:
			keep_prob = maxf(keep_prob, 0.85)
		if rng.randf() > keep_prob: continue

		var ftint := Color(0.44, 0.50, 0.40, 0.0).lerp(Color(0.24, 0.58, 0.62, 1.25), bw.b)
		var fsc := rng.randf_range(0.75, 1.40)
		var fb := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3.ONE * fsc)
		f_xforms.append(Transform3D(fb, Vector3(fx, fy - 0.02, fz)))
		f_cols.append(ftint)
	spawn_multimesh_layer("PrimevalFernUndergrowth", fern_mesh, f_xforms, f_cols)

	# 3. Shoreline Cattail Reeds & River Rushes across the extended river & coral bay
	var reed_mesh := make_crossed_card_mesh(1.10, 1.65, 2, 0.06)
	var reed_mat := make_foliage_mat(TEX_CATTAIL_REEDS, Color.WHITE, 0.20, true)
	reed_mat.set_shader_parameter("fade_dist", 70.0)
	ground_clutter_mats.append(reed_mat)
	reed_mesh.surface_set_material(0, reed_mat)

	var r_xforms: Array[Transform3D] = []
	var r_cols: Array[Color] = []
	for _i in range(2300):
		var rx := 0.0
		var rz := 0.0
		var r_pick := rng.randf()
		if r_pick < 0.62:
			rx = rng.randf_range(-382.0, 88.0)
			var side := -1.0 if rng.randf() < 0.5 else 1.0
			rz = river_center_z(rx) + side * rng.randf_range(4.2, 12.2)
		elif r_pick < 0.84:
			var ang := rng.randf_range(0.0, TAU)
			var rad := rng.randf_range(38.0, 74.0)
			rx = LAGOON_CENTER.x + cos(ang) * (rad * 1.38)
			rz = LAGOON_CENTER.y + sin(ang) * rad
		else:
			var isl := ATOLL_WEST_CENTER if rng.randf() < 0.5 else ATOLL_EAST_CENTER
			var ang2 := rng.randf_range(0.0, TAU)
			var rad2 := rng.randf_range(18.0, 34.0)
			rx = isl.x + cos(ang2) * rad2
			rz = isl.y + sin(ang2) * rad2
		var ry := elevation(rx, rz)
		if ry < WATER_Y - 0.35 or ry > WATER_Y + 0.65:
			continue
		if trail_weight_at(rx, rz) > 0.35:
			continue
		var rsc := rng.randf_range(0.85, 1.38)
		var rb := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(rsc, rsc, rsc))
		r_xforms.append(Transform3D(rb, Vector3(rx, ry - 0.08, rz)))
		r_cols.append(Color(0.46, 0.50, 0.42, 0.0))
	spawn_multimesh_layer("PrimevalShorelineReeds", reed_mesh, r_xforms, r_cols)

func spawn_multimesh_layer(node_name: String, mesh: Mesh, xforms: Array[Transform3D], cols: Array[Color]) -> void:
	# Spatially bucket instances into a 6x6 chunk grid so Godot frustum-culls & distance-culls distant cells!
	var group_node := Node3D.new()
	group_node.name = node_name
	group_node.set_meta("total_instances", xforms.size())
	landmarks_root.add_child(group_node)

	var span := HALF_SIZE * 2.0
	var cell_size := span / float(FOLIAGE_CHUNKS)
	var buckets_xf: Dictionary = {}
	var buckets_col: Dictionary = {}

	for i in range(xforms.size()):
		var p := xforms[i].origin
		var cx := clampi(int((p.x + HALF_SIZE) / cell_size), 0, FOLIAGE_CHUNKS - 1)
		var cz := clampi(int((p.z + HALF_SIZE) / cell_size), 0, FOLIAGE_CHUNKS - 1)
		var key := cz * FOLIAGE_CHUNKS + cx
		if not buckets_xf.has(key):
			buckets_xf[key] = []
			buckets_col[key] = []
		(buckets_xf[key] as Array).append(xforms[i])
		(buckets_col[key] as Array).append(cols[i])

	for key in buckets_xf.keys():
		var b_xfs: Array = buckets_xf[key]
		var b_cls: Array = buckets_col[key]
		var cx := int(key) % FOLIAGE_CHUNKS
		var cz := int(key) / FOLIAGE_CHUNKS
		var chunk_center := Vector3(
			-HALF_SIZE + (float(cx) + 0.5) * cell_size,
			0.0,
			-HALF_SIZE + (float(cz) + 0.5) * cell_size
		)
		chunk_center.y = elevation(chunk_center.x, chunk_center.z)

		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = b_xfs.size()
		for idx in range(b_xfs.size()):
			var local_xf: Transform3D = b_xfs[idx]
			local_xf.origin -= chunk_center
			mm.set_instance_transform(idx, local_xf)
			mm.set_instance_custom_data(idx, b_cls[idx])

		var mmi := MultiMeshInstance3D.new()
		mmi.position = chunk_center
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 73.0
		group_node.add_child(mmi)
		ground_clutter_chunks.append(mmi)

# ==============================================================================
# HARVESTABLE BIOME FLORA (REDWOODS, PINES, RIVER-OAKS, PALMS, SHRUBS) & VEINS
# ==============================================================================
func is_near_explorer_ruin(x: float, z: float, radius := 8.5) -> bool:
	for r_pt: Vector2 in [
		Vector2(97.6, -9.8), Vector2(-152.0, 18.0), Vector2(110.0, -26.0),
		Vector2(138.0, 106.5), Vector2(-4.0, -132.0),
		Vector2(GEOTHERMAL_CENTER.x - 16.5, GEOTHERMAL_CENTER.y + 8.0),
		ATOLL_EAST_CENTER,
		Vector2(ICE_ARCH_CENTER.x + 6.5, ICE_ARCH_CENTER.y - 7.5),
	]:
		if Vector2(x, z).distance_to(r_pt) < radius:
			return true
	if Vector2(x - GEOTHERMAL_CENTER.x, z - GEOTHERMAL_CENTER.y).length() < 23.5:
		return true
	if Vector2(x - BONEYARD_CENTER.x, z - BONEYARD_CENTER.y).length() < 19.5:
		return true
	if Vector2(x - ICE_ARCH_CENTER.x, z - ICE_ARCH_CENTER.y).length() < 14.5:
		return true
	if Vector2(x - AMBER_RING_CENTER.x, z - AMBER_RING_CENTER.y).length() < 14.0:
		return true
	return false

func populate_resources() -> void:
	var starter_spots := [
		{"t": "bush", "x": -6.0, "z": 22.0},
		{"t": "bush", "x": -8.2, "z": 19.6},
		{"t": "bush", "x": 5.5, "z": 23.5},
		{"t": "bush", "x": 7.8, "z": 25.8},
		{"t": "bush", "x": -3.2, "z": 17.5},
		{"t": "bush", "x": 3.4, "z": 31.5},
		{"t": "bush", "x": -7.4, "z": 32.0},
		{"t": "bush", "x": 13.5, "z": 21.5},
		{"t": "fiber_fern", "x": -10.5, "z": 28.5},
		{"t": "fiber_fern", "x": 12.2, "z": 31.0},
		{"t": "reed_clump", "x": -6.5, "z": 6.8},
		{"t": "reed_clump", "x": 4.5, "z": 5.2},
		{"t": "rock", "x": 8.0, "z": 20.5},
		{"t": "rock", "x": -8.5, "z": 25.0},
		{"t": "tree", "x": -11.5, "z": 20.0},
		{"t": "tree", "x": 11.0, "z": 27.0},
		{"t": "tree", "x": 9.5, "z": 36.5},
		{"t": "emergent_tree", "x": -22.5, "z": 34.0},
		{"t": "emergent_tree", "x": 27.5, "z": 39.0},
		{"t": "metal_vein", "x": 21.0, "z": 16.0},
		{"t": "crystal_outcrop", "x": 26.0, "z": 12.0},
	]
	for sp: Dictionary in starter_spots:
		var st_t := str(sp["t"])
		if st_t == "emergent_tree":
			spawn_resource_node("tree", float(sp["x"]), float(sp["z"]), true)
		else:
			spawn_resource_node(st_t, float(sp["x"]), float(sp["z"]))

	# Probabilistic Ecotone Woodland Distribution across the expanded 896x896m island!
	for _i in range(520):
		var tx := rng.randf_range(-382.0, 376.0)
		var tz := rng.randf_range(-365.0, 376.0)
		if Vector2(tx, tz - 26.0).length() < 11.5: continue
		if Vector2(tx - (-30.0), tz - river_center_z(-30.0)).length() < 12.0: continue
		if trail_weight_at(tx, tz) > 0.35: continue
		if is_in_any_water_channel(tx, tz, 0.65): continue
		var ty := terrain_mesh_height_at(tx, tz)
		if Vector2(tx - 134.0, tz - 104.0).length() < 34.0: continue
		if Vector2(tx - CENOTE_CENTER.x, tz - CENOTE_CENTER.y).length() < 56.0: continue
		if Vector2(tx - FROZEN_TARN_CENTER.x, tz - FROZEN_TARN_CENTER.y).length() < 20.5: continue
		if is_in_lava_hazard(tx, tz, 4.0) or is_near_explorer_ruin(tx, tz, 10.0): continue
		var bw := biome_weights_at(tx, tz, ty)
		var w_snow_t := snow_weight_at(tx, tz, ty)
		var alpine_treeline := 1.0 - smoothstep_val(30.0, 38.5, ty) * smoothstep_val(0.45, 0.90, w_snow_t)
		var volc_crater_clear := 1.0 - smoothstep_val(42.0, 24.0, Vector2(tx - VOLCANO_CENTER.x, tz - VOLCANO_CENTER.y).length())
		var tree_density := lerpf(0.62, 0.96, clampf(bw.r + bw.a * 0.7 + w_snow_t * 0.45, 0.0, 1.0)) * lerpf(1.0, 0.58, bw.g) * alpine_treeline * volc_crater_clear
		if rng.randf() < tree_density:
			spawn_resource_node("tree", tx, tz)

	# Dedicated Sauropod-Browse Emergent Canopy Groves (22m-36m Araucarias, Canopy Kapoks & Giant Ginkgos across Meadows, Savanna, Riverbanks & Highlands!)
	for _i in range(115):
		var etx := rng.randf_range(-370.0, 368.0)
		var etz := rng.randf_range(-175.0, 360.0)
		if Vector2(etx, etz - 26.0).length() < 15.0: continue
		if Vector2(etx - (-30.0), etz - river_center_z(-30.0)).length() < 13.0: continue
		if trail_weight_at(etx, etz) > 0.30 or is_in_any_water_channel(etx, etz, 0.85): continue
		if Vector2(etx - 134.0, etz - 104.0).length() < 34.0 or Vector2(etx - CENOTE_CENTER.x, etz - CENOTE_CENTER.y).length() < 56.0:
			continue
		if Vector2(etx - FROZEN_TARN_CENTER.x, etz - FROZEN_TARN_CENTER.y).length() < 21.0: continue
		if is_in_lava_hazard(etx, etz, 5.0) or is_near_explorer_ruin(etx, etz, 11.0): continue
		var ety := terrain_mesh_height_at(etx, etz)
		var e_bw := biome_weights_at(etx, etz, ety)
		var e_snow := snow_weight_at(etx, etz, ety)
		if e_bw.r > 0.45 or e_bw.g > 0.40 or e_snow > 0.20:
			continue
		spawn_resource_node("tree", etx, etz, true)

	# Dedicated Volcanic Charred Deadwood Forest Snags dotted across the expanded Ash Badlands & Mount Ignis Slopes!
	for _i in range(125):
		var vtx := rng.randf_range(-375.0, 365.0)
		var vtz := rng.randf_range(-380.0, -88.0)
		if trail_weight_at(vtx, vtz) > 0.35 or is_in_lava_hazard(vtx, vtz, 4.2) or is_near_explorer_ruin(vtx, vtz, 10.0):
			continue
		if Vector2(vtx - VOLCANO_CENTER.x, vtz - VOLCANO_CENTER.y).length() < 28.0:
			continue
		if is_in_any_water_channel(vtx, vtz, 0.65):
			continue
		var vty := terrain_mesh_height_at(vtx, vtz)
		if biome_weights_at(vtx, vtz, vty).g > 0.34:
			spawn_resource_node("tree", vtx, vtz)

	# Dedicated Snow-Laden Alpine Evergreens dotted all across the expanded Snowy Taiga, Frostpeak & Western Frosthorn!
	for _i in range(145):
		var stx := rng.randf_range(-382.0, 24.0)
		var stz := rng.randf_range(70.0, 382.0)
		if trail_weight_at(stx, stz) > 0.35 or is_near_explorer_ruin(stx, stz, 10.0):
			continue
		if Vector2(stx - FROZEN_TARN_CENTER.x, stz - FROZEN_TARN_CENTER.y).length() < 20.0:
			continue
		if is_in_any_water_channel(stx, stz, 0.65):
			continue
		var sty := terrain_mesh_height_at(stx, stz)
		if sty > 37.5:
			continue
		if snow_weight_at(stx, stz, sty) > 0.16:
			spawn_resource_node("tree", stx, stz)

	# Abundant Wild Berry Shrubs + Natural 2-3 Bush Foraging Thickets across Meadows, Woodlands & Coastlines!
	for _i in range(760):
		var bx := rng.randf_range(-382.0, 378.0)
		var bz := rng.randf_range(-285.0, 380.0)
		if is_in_any_water_channel(bx, bz, 0.45): continue
		var by := terrain_mesh_height_at(bx, bz)
		if by < WATER_Y + 0.35: continue
		if trail_weight_at(bx, bz) > 0.5 or is_near_explorer_ruin(bx, bz, 7.0) or is_in_lava_hazard(bx, bz, 3.0): continue
		if Vector2(bx - FROZEN_TARN_CENTER.x, bz - FROZEN_TARN_CENTER.y).length() < 19.5: continue
		var bw_b := biome_weights_at(bx, bz, by)
		var w_snow_b := snow_weight_at(bx, bz, by)
		if rng.randf() < maxf(smoothstep_val(0.32, 0.85, bw_b.g), smoothstep_val(0.45, 0.90, w_snow_b)): continue
		spawn_resource_node("bush", bx, bz)

		# Form natural multi-shrub berry patches (1-2 companion berry bushes nearby!)
		if rng.randf() < 0.44 * (1.0 - maxf(bw_b.g, w_snow_b)):
			var patch_cnt := 2 if rng.randf() < 0.35 else 1
			for _p in range(patch_cnt):
				var p_ang := rng.randf_range(0.0, TAU)
				var p_rad := rng.randf_range(2.2, 4.1)
				var cbx := clampf(bx + cos(p_ang) * p_rad, -384.0, 380.0)
				var cbz := clampf(bz + sin(p_ang) * p_rad, -285.0, 380.0)
				if is_in_any_water_channel(cbx, cbz, 0.45): continue
				var cby := terrain_mesh_height_at(cbx, cbz)
				if cby < WATER_Y + 0.35 or trail_weight_at(cbx, cbz) > 0.48 or is_near_explorer_ruin(cbx, cbz, 7.0) or is_in_lava_hazard(cbx, cbz, 3.0):
					continue
				if Vector2(cbx - FROZEN_TARN_CENTER.x, cbz - FROZEN_TARN_CENTER.y).length() < 19.5:
					continue
				spawn_resource_node("bush", cbx, cbz)

	# Harvestable Shoreline Cattail & Papyrus Reed Clumps (Rich Plant Fiber + Thatch along Rivers, Highland Banks & Lagoon Shores!)
	for _i in range(360):
		var rx_f := 0.0
		var rz_f := 0.0
		var r_zone := rng.randf()
		if r_zone < 0.56:
			rx_f = rng.randf_range(-380.0, 84.0)
			var side_r := -1.0 if rng.randf() < 0.5 else 1.0
			rz_f = river_center_z(rx_f) + side_r * rng.randf_range(6.8, 13.8)
		elif r_zone < 0.74:
			var l_ang := rng.randf_range(0.0, TAU)
			var l_rad := rng.randf_range(40.0, 76.0)
			rx_f = LAGOON_CENTER.x + cos(l_ang) * (l_rad * 1.36)
			rz_f = LAGOON_CENTER.y + sin(l_ang) * l_rad
		elif r_zone < 0.88:
			var atoll_c := ATOLL_WEST_CENTER if rng.randf() < 0.5 else ATOLL_EAST_CENTER
			var a_ang := rng.randf_range(0.0, TAU)
			var a_rad := rng.randf_range(16.0, 32.0)
			rx_f = atoll_c.x + cos(a_ang) * a_rad
			rz_f = atoll_c.y + sin(a_ang) * a_rad
		else:
			rx_f = rng.randf_range(112.0, 336.0)
			var u_side := -1.0 if rng.randf() < 0.5 else 1.0
			rz_f = upper_river_center_z(rx_f) + u_side * rng.randf_range(8.4, 12.2)

		if is_in_upper_river_or_spillway(rx_f, rz_f, 0.45): continue
		if Vector2(rx_f - (-30.0), rz_f - river_center_z(-30.0)).length() < 9.5: continue
		if trail_weight_at(rx_f, rz_f) > 0.38 or is_near_explorer_ruin(rx_f, rz_f, 7.5) or is_in_lava_hazard(rx_f, rz_f, 4.0):
			continue
		var ry_f := terrain_mesh_height_at(rx_f, rz_f)
		var valid_shore := (ry_f >= WATER_Y - 0.12 and ry_f <= WATER_Y + 1.35) or (r_zone >= 0.88 and ry_f >= 16.50 and ry_f <= 18.20)
		if not valid_shore:
			continue
		if snow_weight_at(rx_f, rz_f, ry_f) > 0.45:
			continue
		spawn_resource_node("reed_clump", rx_f, rz_f)

	# Harvestable Giant Fibrous Bracken & Spore-Ferns (Dedicated Plant Fiber Clusters in Redwoods, Ravines, Woods & Spore Cenote!)
	for _i in range(420):
		var fx_h := rng.randf_range(-382.0, 376.0)
		var fz_h := rng.randf_range(-225.0, 376.0)
		if is_in_any_water_channel(fx_h, fz_h, 0.50): continue
		var fy_h := terrain_mesh_height_at(fx_h, fz_h)
		if fy_h < WATER_Y + 0.40: continue
		if trail_weight_at(fx_h, fz_h) > 0.42 or is_near_explorer_ruin(fx_h, fz_h, 7.5) or is_in_lava_hazard(fx_h, fz_h, 3.5):
			continue
		if Vector2(fx_h - FROZEN_TARN_CENTER.x, fz_h - FROZEN_TARN_CENTER.y).length() < 19.5:
			continue
		var bw_f := biome_weights_at(fx_h, fz_h, fy_h)
		var w_snow_fn := snow_weight_at(fx_h, fz_h, fy_h)
		var fern_prob := lerpf(0.24, 0.92, clampf(bw_f.r * 1.1 + bw_f.b * 1.1 + bw_f.a * 0.55, 0.0, 1.0)) * (1.0 - smoothstep_val(0.15, 0.55, maxf(bw_f.g, w_snow_fn)))
		if Vector2(fx_h - 78.0, fz_h - (-8.0)).length() < 42.0:
			fern_prob = maxf(fern_prob, 0.82)
		if rng.randf() <= fern_prob:
			spawn_resource_node("fiber_fern", fx_h, fz_h)

	for _i in range(225):
		var rx := rng.randf_range(-380.0, 380.0)
		var rz := rng.randf_range(-380.0, 375.0)
		if Vector2(rx, rz - 26.0).length() < 9.5 or trail_weight_at(rx, rz) > 0.45 or is_near_explorer_ruin(rx, rz, 8.5) or is_in_lava_hazard(rx, rz, 3.2): continue
		if Vector2(rx - FROZEN_TARN_CENTER.x, rz - FROZEN_TARN_CENTER.y).length() < 18.5: continue
		if Vector2(rx - (-30.0), rz - river_center_z(-30.0)).length() < 11.0: continue
		if is_in_upper_river_or_spillway(rx, rz, 0.65): continue
		var r_fp := terrain_footprint_stats(rx, rz, 1.55)
		if float(r_fp["center"]) < WATER_Y + 0.15 or float(r_fp["span"]) > 1.75: continue
		spawn_resource_node("rock", rx, rz)

	for _i in range(105):
		var mx := rng.randf_range(62.0, 372.0) if rng.randf() < 0.58 else rng.randf_range(-365.0, 310.0)
		var mz := rng.randf_range(-355.0, 88.0) if mx > 58.0 else rng.randf_range(-375.0, -95.0)
		if is_in_upper_river_or_spillway(mx, mz, 0.85): continue
		var m_fp := terrain_footprint_stats(mx, mz, 1.45)
		if float(m_fp["center"]) > WATER_Y + 0.5 and float(m_fp["span"]) <= 1.75 and not is_near_explorer_ruin(mx, mz, 8.5) and not is_in_lava_hazard(mx, mz, 3.5):
			spawn_resource_node("metal_vein", mx, mz)

	for _i in range(44):
		var use_cenote := rng.randf() < 0.55
		var c_hub := CENOTE_CENTER if use_cenote else Vector2(134.0, 104.0)
		var ang := rng.randf_range(0.0, TAU)
		var rad := rng.randf_range(8.0, 56.0 if use_cenote else 36.0)
		var gcx := c_hub.x + cos(ang) * rad
		var gcz := c_hub.y + sin(ang) * rad
		var gc_fp := terrain_footprint_stats(gcx, gcz, 1.15)
		if float(gc_fp["span"]) <= 1.65 and not is_near_explorer_ruin(gcx, gcz, 7.0):
			spawn_resource_node("crystal_outcrop", gcx, gcz)

	for _i in range(56):
		var cx := rng.randf_range(76.0, 370.0) if rng.randf() < 0.55 else rng.randf_range(-355.0, 220.0)
		var cz := rng.randf_range(-95.0, 62.0) if cx > 74.0 else rng.randf_range(-365.0, -108.0)
		if is_in_upper_river_or_spillway(cx, cz, 0.85): continue
		var c_fp := terrain_footprint_stats(cx, cz, 1.15)
		if float(c_fp["center"]) > WATER_Y + 0.5 and float(c_fp["span"]) <= 1.65 and not is_near_explorer_ruin(cx, cz, 8.0) and not is_in_lava_hazard(cx, cz, 3.5):
			spawn_resource_node("crystal_outcrop", cx, cz)

	# Starter Sanctuary & River-Ford Flint Cobble Beds (so early-game survivors immediately find Flint near spawn!)
	for sp_fl: Vector2 in [Vector2(-3.8, 13.5), Vector2(6.4, 15.2), Vector2(-13.5, 9.5), Vector2(14.2, 18.8)]:
		spawn_resource_node("flint_deposit", sp_fl.x, sp_fl.y)

	# Abundant Riverbank Chert/Flint Shingle Beds, Lagoon/Atoll Cobbles, Trailside Nodules & Volcanic Obsidian-Flint Outcrops!
	for _i in range(360):
		var fl_x := 0.0
		var fl_z := 0.0
		var fl_zone := rng.randf()
		if fl_zone < 0.38:
			# Lower & Upper River gravel bars and cobble banks
			if rng.randf() < 0.78:
				fl_x = rng.randf_range(-380.0, 82.0)
				var side_fl := -1.0 if rng.randf() < 0.5 else 1.0
				fl_z = river_center_z(fl_x) + side_fl * rng.randf_range(6.4, 16.5)
			else:
				fl_x = rng.randf_range(110.0, 336.0)
				var u_side_fl := -1.0 if rng.randf() < 0.5 else 1.0
				fl_z = upper_river_center_z(fl_x) + u_side_fl * rng.randf_range(8.2, 14.5)
		elif fl_zone < 0.54:
			# Lagoon & Atoll shingle beaches
			var l_ang_f := rng.randf_range(0.0, TAU)
			var l_rad_f := rng.randf_range(38.0, 82.0)
			fl_x = LAGOON_CENTER.x + cos(l_ang_f) * (l_rad_f * 1.35)
			fl_z = LAGOON_CENTER.y + sin(l_ang_f) * l_rad_f
		elif fl_zone < 0.78:
			# Volcanic Badlands & Mount Ignis Obsidian-Flint talus slopes
			fl_x = rng.randf_range(-375.0, 365.0)
			fl_z = rng.randf_range(-378.0, -85.0)
		else:
			# Inland rocky hillsides, cliff talus & explorer trail shoulders across all biomes
			fl_x = rng.randf_range(-378.0, 375.0)
			fl_z = rng.randf_range(-90.0, 372.0)

		if is_in_any_water_channel(fl_x, fl_z, 0.45): continue
		if Vector2(fl_x - (-30.0), fl_z - river_center_z(-30.0)).length() < 8.5: continue
		if Vector2(fl_x - FROZEN_TARN_CENTER.x, fl_z - FROZEN_TARN_CENTER.y).length() < 19.0: continue
		if is_near_explorer_ruin(fl_x, fl_z, 7.5) or is_in_lava_hazard(fl_x, fl_z, 3.4): continue
		var fl_fp := terrain_footprint_stats(fl_x, fl_z, 0.95)
		if float(fl_fp["center"]) < WATER_Y + 0.05 or float(fl_fp["span"]) > 1.85: continue
		spawn_resource_node("flint_deposit", fl_x, fl_z)

func snap_to_gentle_ledge(x: float, z: float, radius := 1.30) -> Vector2:
	var best := Vector2(x, z)
	var best_span := float(terrain_footprint_stats(x, z, radius)["span"])
	if best_span <= 1.65:
		return best
	for r_step: float in [2.4, 4.4]:
		for a_i in range(8):
			var ang := float(a_i) * (TAU / 8.0)
			var cx := x + cos(ang) * r_step
			var cz := z + sin(ang) * r_step
			var sp := float(terrain_footprint_stats(cx, cz, radius)["span"])
			if sp < best_span:
				best_span = sp
				best = Vector2(cx, cz)
	return best

func orient_and_embed_mineral_node(body: Node3D, x: float, z: float, foot_r: float, root_depth: float) -> float:
	var fp := terrain_footprint_stats(x, z, foot_r)
	var yc := float(fp["center"])
	var min_y := float(fp["min"])
	var drop := maxf(0.0, yc - min_y)
	var nrm := terrain_mesh_normal_at(x, z, foot_r)
	var up_vec := Vector3.UP.lerp(nrm, 0.45).normalized()
	var yaw_ang := rng.randf_range(0.0, TAU)
	var flat_fwd := Vector3(sin(yaw_ang), 0.0, cos(yaw_ang))
	var right_v := up_vec.cross(flat_fwd).normalized()
	if right_v.length_squared() < 0.01:
		right_v = Vector3.RIGHT
	var fwd_v := right_v.cross(up_vec).normalized()
	body.basis = Basis(right_v, up_vec, fwd_v)

	# Account for 45% slope tilt + deep subterranean root skirt so 360-deg perimeter stays buried without over-sinking the crown!
	var max_safe_y := yc - drop * 0.58 + root_depth * up_vec.y - 0.18
	var sink_y := minf(yc - drop * 0.34 - 0.10, max_safe_y)
	body.position = Vector3(x, sink_y, z)
	return maxf(0.0, yc - sink_y)

func spawn_resource_node(res_type: String, x: float, z: float, force_emergent := false) -> Node3D:
	var y := terrain_mesh_height_at(x, z)
	var body := StaticBody3D.new()
	body.position = Vector3(x, y, z)
	body.rotation.y = rng.randf_range(0.0, TAU)
	body.add_to_group("resource_nodes")
	body.set_meta("res_type", res_type)

	if res_type == "bush":
		body.position.y = y - 0.06
		body.collision_layer = 2
		body.collision_mask = 0
		body.set_meta("hp", 3)
		body.set_meta("label", "Berry Bush [E / LMB: Berries & Fiber]")
		body.set_meta("mesh_key", "Prop_BerryFernBush")
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get("Prop_BerryFernBush")
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var s := rng.randf_range(0.90, 1.35)
		mi.scale = Vector3(s, rng.randf_range(0.88, 1.28), s)
		body.add_child(mi)

		var col := CollisionShape3D.new()
		var shp := SphereShape3D.new()
		shp.radius = 0.95
		col.shape = shp
		col.position = Vector3(0, 0.55, 0)
		body.add_child(col)

	elif res_type == "reed_clump":
		body.position.y = y - 0.06
		body.collision_layer = 2
		body.collision_mask = 0
		body.set_meta("hp", 3)
		body.set_meta("label", "Reeds [E / LMB: Fiber & Thatch]")
		body.set_meta("mesh_key", "Prop_HarvestReedClump")
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get("Prop_HarvestReedClump")
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var s := rng.randf_range(0.92, 1.32)
		mi.scale = Vector3(s, rng.randf_range(0.90, 1.26), s)
		body.add_child(mi)

		var col := CollisionShape3D.new()
		var shp := CylinderShape3D.new()
		shp.radius = 0.82
		shp.height = 1.95
		col.shape = shp
		col.position = Vector3(0, 0.95, 0)
		body.add_child(col)

	elif res_type == "fiber_fern":
		body.position.y = y - 0.05
		body.collision_layer = 2
		body.collision_mask = 0
		var bw_fn := biome_weights_at(x, z, y)
		var is_spore_fn := (bw_fn.b > 0.35) or (Vector2(x - 134.0, z - 104.0).length() < 48.0) or (Vector2(x - CENOTE_CENTER.x, z - CENOTE_CENTER.y).length() < 78.0)
		body.set_meta("is_spore_fern", is_spore_fn)
		body.set_meta("hp", 3)
		body.set_meta("label", "Glowing Fern [E / LMB: Fiber & Spores]" if is_spore_fn else "Fern [E / LMB: Fiber]")
		var f_key := "Prop_SporeFiberFern" if is_spore_fn else "Prop_GiantFiberFern"
		body.set_meta("mesh_key", f_key)
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get(f_key)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var s := rng.randf_range(0.92, 1.36)
		mi.scale = Vector3(s, rng.randf_range(0.92, 1.30), s)
		body.add_child(mi)

		var col := CollisionShape3D.new()
		var shp := SphereShape3D.new()
		shp.radius = 1.05
		col.shape = shp
		col.position = Vector3(0, 0.58, 0)
		body.add_child(col)

	elif res_type == "tree":
		var t_fp := terrain_footprint_stats(x, z, 0.85)
		body.position.y = lerpf(y, float(t_fp["min"]), 0.45) - 0.12
		body.collision_layer = 3
		body.collision_mask = 0
		var bw_t := biome_weights_at(x, z, y)
		var w_snow_tr := snow_weight_at(x, z, y)
		# 100% of trees inside the snowy area are Snow-Laden Evergreens; volcanic ash badlands spawn Charred Burnt Trees!
		var is_snow_evergreen := (w_snow_tr >= 0.22) or (w_snow_tr > 0.10 and rng.randf() < smoothstep_val(0.10, 0.22, w_snow_tr))
		var is_burnt := (not is_snow_evergreen) and ((bw_t.g >= 0.42) or (bw_t.g > 0.24 and rng.randf() < smoothstep_val(0.24, 0.44, bw_t.g)))
		var redwood_prob := clampf(bw_t.r * 0.88, 0.0, 0.84) * (1.0 - w_snow_tr)
		var palm_prob := clampf(bw_t.a * 0.88 + (0.28 if (y < WATER_Y + 1.4 and z > 18.0 and x > -8.0) else 0.0), 0.0, 0.88) * (1.0 - w_snow_tr)
		var is_redwood := (not force_emergent) and (not is_snow_evergreen and not is_burnt) and (bw_t.r > 0.06 and rng.randf() < redwood_prob)
		var is_palm := (not force_emergent) and (not is_snow_evergreen and not is_burnt and not is_redwood) and (palm_prob > 0.06 and rng.randf() < palm_prob)

		# Multi-Strata Canopy Tier Roll: Young Understory (28%), Mature Mid-Canopy (44%), Sauropod-Browse Emergent Giant (28% or forced!)
		var strata_roll := 1.0 if force_emergent else rng.randf()
		var is_emergent_tier := strata_roll > 0.72
		var is_sapling_tier := (not force_emergent) and (strata_roll < 0.28)

		var mesh_name := "Prop_ConiferTree"
		var sc_y := 1.25
		var crown_aspect := rng.randf_range(0.80, 1.18) # Slender towering vs wide spreading silhouette variety!
		var hp_val := 5
		var is_araucaria := false
		var is_banyan := false
		var is_ginkgo := false

		if is_snow_evergreen and prop_meshes.has("Prop_SnowEvergreen"):
			mesh_name = "Prop_SnowEvergreen"
			var alt_damp := lerpf(1.08, 0.78, smoothstep_val(16.0, 35.0, y))
			if is_emergent_tier:
				sc_y = rng.randf_range(1.44, 1.78) * alt_damp
				hp_val = 6
			elif is_sapling_tier:
				sc_y = rng.randf_range(0.77, 0.98)
			else:
				sc_y = rng.randf_range(1.02, 1.42) * alt_damp
			sc_y = maxf(0.77, sc_y)
			body.set_meta("label", "Pine Tree [Chop: Wood & Thatch]")

		elif is_burnt and prop_meshes.has("Prop_BurntTree"):
			mesh_name = "Prop_BurntTree"
			sc_y = rng.randf_range(1.01, 1.84)
			hp_val = 4
			body.set_meta("label", "Burnt Tree [Chop: Wood & Sulfur]")

		elif is_redwood:
			mesh_name = "Prop_RedwoodTree"
			if is_sapling_tier:
				sc_y = rng.randf_range(0.86, 1.12)
				hp_val = 6
			else:
				sc_y = lerpf(1.18, 1.74, bw_t.r) * rng.randf_range(0.95, 1.22)
				hp_val = 8
			body.set_meta("label", "Redwood Tree [Chop: Wood & Amber]")

		elif is_palm:
			mesh_name = "Prop_PalmLush" if rng.randf() < 0.45 and prop_meshes.has("Prop_PalmLush") else "Prop_PalmTree"
			if is_emergent_tier:
				# Towering 19m-25m Royal King Palms for coastal sauropod browsing!
				sc_y = rng.randf_range(1.72, 2.26)
				crown_aspect = rng.randf_range(0.74, 0.94)
				hp_val = 6
			elif is_sapling_tier:
				sc_y = rng.randf_range(0.99, 1.22)
			else:
				sc_y = rng.randf_range(1.24, 1.68)
			body.set_meta("label", "Palm Tree [Chop: Wood, Thatch & Fiber]")

		elif is_emergent_tier:
			# Sauropod-Browse High-Canopy Giants (21m - 36m!) outside the Redwoods!
			var em_pick := rng.randf()
			var highland_bias := smoothstep_val(7.5, 18.0, y) + bw_t.g * 0.35
			var warm_bias := bw_t.a * 0.65 + smoothstep_val(-40.0, 80.0, z) * 0.25
			if em_pick < clampf(0.38 + highland_bias * 0.25 - warm_bias * 0.15, 0.22, 0.58) and prop_meshes.has("Prop_AraucariaTree"):
				is_araucaria = true
				mesh_name = "Prop_AraucariaSage" if (rng.randf() < 0.40 and prop_meshes.has("Prop_AraucariaSage")) else "Prop_AraucariaTree"
				sc_y = rng.randf_range(1.16, 1.80) # 23.5m .. 36.5m Jurassic Monkey-Puzzle Umbrella Giant!
				crown_aspect = rng.randf_range(0.84, 1.12)
				hp_val = 7
				body.set_meta("label", "Tall Pine [Chop: Wood & Amber]")
			elif em_pick < clampf(0.76 + warm_bias * 0.18, 0.60, 0.88) and prop_meshes.has("Prop_CanopyBanyanTree"):
				is_banyan = true
				mesh_name = "Prop_CanopyBanyanDeep" if (rng.randf() < 0.44 and prop_meshes.has("Prop_CanopyBanyanDeep")) else "Prop_CanopyBanyanTree"
				sc_y = rng.randf_range(1.12, 1.80) # 21.5m .. 34.5m Buttressed Kapok / Savanna Canopy Giant!
				crown_aspect = rng.randf_range(0.88, 1.18)
				hp_val = 7
				body.set_meta("label", "Canopy Tree [Chop: Wood & Thatch]")
			elif prop_meshes.has("Prop_GoldenGinkgoTree"):
				is_ginkgo = true
				mesh_name = "Prop_GoldenGinkgoAmber" if (rng.randf() < 0.42 and prop_meshes.has("Prop_GoldenGinkgoAmber")) else "Prop_GoldenGinkgoTree"
				sc_y = rng.randf_range(1.30, 1.75) # 22.5m .. 30.2m Ancient Golden Ginkgo Giant!
				crown_aspect = rng.randf_range(0.85, 1.14)
				hp_val = 6
				body.set_meta("label", "Ginkgo Tree [Chop: Wood & Thatch]")

		else:
			# Diverse Understory & Mid-Canopy Woodland Mix (10.6m saplings .. 25m old-growth firs, river-oaks, acacias & ginkgos!)
			var sp_roll := rng.randf()
			var ginkgo_chance := 0.22
			var broadleaf_chance := clampf(0.56 - (y - 5.0) * 0.032 - bw_t.g * 0.55, 0.12, 0.62)
			if sp_roll < ginkgo_chance and prop_meshes.has("Prop_GoldenGinkgoTree"):
				is_ginkgo = true
				mesh_name = "Prop_GoldenGinkgoAmber" if (rng.randf() < 0.38 and prop_meshes.has("Prop_GoldenGinkgoAmber")) else "Prop_GoldenGinkgoTree"
				sc_y = rng.randf_range(0.78, 1.02) if is_sapling_tier else rng.randf_range(1.04, 1.38)
				body.set_meta("label", "Ginkgo Tree [Chop: Wood & Thatch]")
			elif sp_roll < ginkgo_chance + broadleaf_chance:
				var br_var := rng.randf()
				if br_var < 0.34 and prop_meshes.has("Prop_BroadleafSpring"):
					mesh_name = "Prop_BroadleafSpring"
				elif br_var < 0.66 and prop_meshes.has("Prop_BroadleafAcacia"):
					mesh_name = "Prop_BroadleafAcacia"
				else:
					mesh_name = "Prop_BroadleafTree"
				sc_y = rng.randf_range(0.99, 1.28) if is_sapling_tier else rng.randf_range(1.32, 2.18)
				body.set_meta("label", "Acacia Tree [Chop: Wood & Thatch]" if mesh_name == "Prop_BroadleafAcacia" else "Oak Tree [Chop: Wood & Thatch]")
			else:
				mesh_name = "Prop_ConiferBlue" if (rng.randf() < 0.42 and prop_meshes.has("Prop_ConiferBlue")) else "Prop_ConiferTree"
				sc_y = rng.randf_range(0.79, 1.08) if is_sapling_tier else rng.randf_range(1.14, 1.88)
				body.set_meta("label", "Fir Tree [Chop: Wood & Thatch]")

		var sc_xz := sc_y * crown_aspect
		var tree_mesh_res := prop_meshes.get(mesh_name) as Mesh
		var world_tree_h := 14.0 * sc_y
		if tree_mesh_res != null:
			var m_aabb := tree_mesh_res.get_aabb()
			world_tree_h = (m_aabb.position.y + m_aabb.size.y) * sc_y

		body.set_meta("is_amber", is_redwood or is_araucaria)
		body.set_meta("is_palm", is_palm)
		body.set_meta("is_burnt", is_burnt)
		body.set_meta("is_snow_evergreen", is_snow_evergreen)
		body.set_meta("is_sauropod_canopy", (not is_burnt) and world_tree_h >= 21.0)
		body.set_meta("tree_species", "araucaria" if is_araucaria else ("banyan" if is_banyan else ("ginkgo" if is_ginkgo else mesh_name)))
		body.set_meta("tree_height_m", world_tree_h)
		body.set_meta("hp", hp_val)

		body.set_meta("mesh_key", mesh_name)
		var mi := MeshInstance3D.new()
		mi.mesh = tree_mesh_res
		mi.scale = Vector3(sc_xz, sc_y, sc_xz)
		body.add_child(mi)

		var col := CollisionShape3D.new()
		var cap := CylinderShape3D.new()
		var base_rad := 0.84 if is_redwood else (0.76 if is_banyan else (0.56 if is_araucaria else 0.44))
		cap.radius = base_rad * sc_xz
		cap.height = minf(world_tree_h * 0.65, (11.5 if (is_redwood or is_araucaria or is_banyan) else 7.2) * sc_y)
		col.shape = cap
		col.position = Vector3(0.55 * sc_xz if is_palm else 0.0, cap.height * 0.5, 0.0)
		body.add_child(col)

	elif res_type in ["rock", "metal_vein"]:
		body.collision_layer = 3
		body.collision_mask = 0
		var is_metal := (res_type == "metal_vein")
		body.set_meta("hp", 6 if is_metal else 4)
		body.set_meta("label", "Metal Vein [Mine: Metal Ore & Sulfur]" if is_metal else "Rock [Mine: Stone & Flint]")

		var rock_key := "Prop_MetalSulfurVein" if is_metal else "Prop_CragBoulder"
		body.set_meta("mesh_key", rock_key)
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get(rock_key)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sc := rng.randf_range(0.90, 1.40)
		var sc_y := sc * rng.randf_range(0.86, 1.16)
		mi.scale = Vector3(sc, sc_y, sc)
		body.add_child(mi)

		var foot_r := (1.22 if is_metal else 1.34) * sc
		var root_d := (1.08 if is_metal else 1.20) * sc_y
		var extra_sink := orient_and_embed_mineral_node(body, x, z, foot_r, root_d)
		body.set_meta("footprint_r", foot_r)

		var col := CollisionShape3D.new()
		var shp := SphereShape3D.new()
		shp.radius = 1.22 * sc
		col.shape = shp
		col.position = Vector3(0, 0.68 * sc + extra_sink * 0.45, 0)
		body.add_child(col)

	elif res_type == "crystal_outcrop":
		body.collision_layer = 3
		body.collision_mask = 0
		var in_grotto := Vector2(x - 134.0, z - 104.0).length() < 56.0 or Vector2(x - CENOTE_CENTER.x, z - CENOTE_CENTER.y).length() < 78.0
		var in_frostpeak := snow_weight_at(x, z, y) > 0.45
		var is_spore := in_grotto or in_frostpeak or (rng.randf() < 0.48)
		body.set_meta("is_spore", is_spore)
		body.set_meta("hp", 5)
		var crys_lbl := "Ice Crystal [Mine: Crystal & Spores]" if in_frostpeak else (
			"Glowing Crystal [Mine: Crystal & Spores]" if is_spore else "Crystal [Mine: Crystal & Amber]"
		)
		body.set_meta("label", crys_lbl)

		var crys_key := "Prop_CrystalCyan" if is_spore else "Prop_CrystalAmber"
		body.set_meta("mesh_key", crys_key)
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get(crys_key)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sc := rng.randf_range(0.95, 1.32)
		mi.scale = Vector3.ONE * sc
		body.add_child(mi)

		var foot_r := 0.96 * sc
		var root_d := 0.94 * sc
		var extra_sink := orient_and_embed_mineral_node(body, x, z, foot_r, root_d)
		body.set_meta("footprint_r", foot_r)

		var col := CollisionShape3D.new()
		var shp := SphereShape3D.new()
		shp.radius = 1.0 * sc
		col.shape = shp
		col.position = Vector3(0, 0.78 * sc + extra_sink * 0.45, 0)
		body.add_child(col)

	elif res_type == "flint_deposit":
		body.collision_layer = 2
		body.collision_mask = 0
		var bw_fl := biome_weights_at(x, z, y)
		var is_obs := bw_fl.g > 0.32
		body.set_meta("is_obsidian", is_obs)
		body.set_meta("hp", 3)
		body.set_meta("label", "Obsidian Rock [E / Mine: Flint & Sulfur]" if is_obs else "Flint Rock [E / Mine: Flint]")
		var fl_key := "Prop_ObsidianFlintNode" if is_obs else "Prop_FlintCobbleBed"
		body.set_meta("mesh_key", fl_key)
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get(fl_key)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sc := rng.randf_range(0.88, 1.30)
		mi.scale = Vector3(sc, sc * rng.randf_range(0.88, 1.18), sc)
		body.add_child(mi)

		var extra_sink := orient_and_embed_mineral_node(body, x, z, 0.72 * sc, 0.30 * sc)
		body.set_meta("footprint_r", 0.72 * sc)

		var col := CollisionShape3D.new()
		var shp := SphereShape3D.new()
		shp.radius = 0.96 * sc
		col.shape = shp
		col.position = Vector3(0, 0.34 * sc + extra_sink * 0.4, 0)
		body.add_child(col)

	resources_root.add_child(body)
	return body

func finalize_resource_multimesh_and_physics_streaming() -> void:
	resource_phys_grid.clear()
	active_phys_cell = Vector2i(9999, 9999)
	active_resource_collider_count = 0

	var chunk_span := (HALF_SIZE * 2.0) / float(RES_BATCH_CHUNKS)
	var buckets: Dictionary = {}

	for ch in resources_root.get_children():
		if not (ch is Node3D):
			continue
		var body := ch as Node3D
		var mi: MeshInstance3D = null
		var col: CollisionShape3D = null
		for sub in body.get_children():
			if sub is MeshInstance3D and mi == null:
				mi = sub as MeshInstance3D
			elif sub is CollisionShape3D and col == null:
				col = sub as CollisionShape3D

		if col != null:
			var p_cell := Vector2i(int(floor(body.position.x / PHYS_STREAM_CELL)), int(floor(body.position.z / PHYS_STREAM_CELL)))
			col.disabled = true
			body.set_meta("phys_cell", p_cell)
			body.set_meta("phys_col", col)
			if not resource_phys_grid.has(p_cell):
				resource_phys_grid[p_cell] = []
			(resource_phys_grid[p_cell] as Array).append(col)

		if mi == null or mi.mesh == null:
			continue
		# Hide individual MeshInstance3D so GPU draw calls are handled by chunked MultiMeshInstance3D batches!
		mi.visible = false
		var m_key := str(body.get_meta("mesh_key", ""))
		if m_key.is_empty():
			continue
		var cx_i := clampi(int(floor((body.position.x + HALF_SIZE) / chunk_span)), 0, RES_BATCH_CHUNKS - 1)
		var cz_i := clampi(int(floor((body.position.z + HALF_SIZE) / chunk_span)), 0, RES_BATCH_CHUNKS - 1)
		var b_key := "%d_%d_%s" % [cx_i, cz_i, m_key]
		if not buckets.has(b_key):
			buckets[b_key] = {
				"mesh": mi.mesh,
				"is_tree": str(body.get_meta("res_type", "")) == "tree",
				"items": [],
			}
		(buckets[b_key]["items"] as Array).append({"body": body, "world_xf": body.transform * mi.transform})

	for b_key: String in buckets.keys():
		var info: Dictionary = buckets[b_key]
		var items: Array = info["items"]
		if items.is_empty():
			continue
		var center_sum := Vector3.ZERO
		for it: Dictionary in items:
			center_sum += (it["world_xf"] as Transform3D).origin
		var chunk_center := center_sum / float(items.size())

		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = info["mesh"] as Mesh
		mm.instance_count = items.size()

		for idx in range(items.size()):
			var it_d: Dictionary = items[idx]
			var b_node: Node3D = it_d["body"]
			var local_xf: Transform3D = it_d["world_xf"]
			local_xf.origin -= chunk_center
			mm.set_instance_transform(idx, local_xf)
			b_node.set_meta("batch_mm", mm)
			b_node.set_meta("batch_idx", idx)
			b_node.set_meta("batch_local_xf", local_xf)
			b_node.set_meta("max_hp", int(b_node.get_meta("hp", 3)))

		var is_tree_b := bool(info["is_tree"])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Batch_" + b_key
		mmi.position = chunk_center
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if is_tree_b else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		resource_batches_root.add_child(mmi)
		if is_tree_b:
			tree_mesh_instances.append(mmi)
		else:
			small_prop_instances.append(mmi)

func update_resource_proximity_streaming(focus_pos: Vector3, force := false) -> void:
	var cell := Vector2i(int(floor(focus_pos.x / PHYS_STREAM_CELL)), int(floor(focus_pos.z / PHYS_STREAM_CELL)))
	if not force and cell == active_phys_cell:
		return

	if active_phys_cell.x < 9000:
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				var old_c := Vector2i(active_phys_cell.x + dx, active_phys_cell.y + dz)
				if absi(old_c.x - cell.x) <= 1 and absi(old_c.y - cell.y) <= 1:
					continue
				if resource_phys_grid.has(old_c):
					for col_o in (resource_phys_grid[old_c] as Array):
						if is_instance_valid(col_o) and not (col_o as CollisionShape3D).disabled:
							(col_o as CollisionShape3D).disabled = true
							active_resource_collider_count = maxi(0, active_resource_collider_count - 1)

	active_phys_cell = cell
	if force:
		active_resource_collider_count = 0
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var new_c := Vector2i(cell.x + dx, cell.y + dz)
			if resource_phys_grid.has(new_c):
				for col_n in (resource_phys_grid[new_c] as Array):
					if is_instance_valid(col_n):
						var cs := col_n as CollisionShape3D
						if cs.disabled:
							cs.disabled = false
							active_resource_collider_count += 1
						elif force:
							active_resource_collider_count += 1

func hit_resource_node(res_node: Node3D, tool_id: String, bonus_mult := 1.0) -> bool:
	if not is_instance_valid(res_node) or not res_node.is_in_group("resource_nodes"):
		return false
	var res_type: String = str(res_node.get_meta("res_type", "rock"))
	var tool_mult := 1.0
	if tool_id == "metal_hatchet":
		tool_mult = 3.2
	elif tool_id == "metal_pick":
		tool_mult = 3.0
	elif tool_id in ["stone_pick", "stone_hatchet"]:
		tool_mult = 1.8
	var total_m := tool_mult * bonus_mult
	var is_axe := tool_id in ["stone_hatchet", "metal_hatchet"]
	var is_pick := tool_id in ["stone_pick", "metal_pick"]

	match res_type:
		"bush":
			SoundFX.play_3d("bush_rustle", res_node.global_position + Vector3(0, 0.6, 0), -9.5, rng.randf_range(0.94, 1.08), 22.0)
			var blade_fib := 1.45 if (is_axe or is_pick or tool_id in ["spear", "metal_spear"]) else 1.0
			GameState.add_item("berries", maxi(1, int(round(2.4 * bonus_mult))))
			GameState.add_item("fiber", maxi(2, int(round(2.8 * bonus_mult * blade_fib))))
			if rng.randf() < 0.58:
				GameState.add_item("narcoberries", maxi(1, int(round(1.6 * bonus_mult))))
			if rng.randf() < 0.48:
				GameState.add_item("sweet_berries", maxi(1, int(round(1.5 * bonus_mult))))
			GameState.grant_xp(5.5)
		"reed_clump":
			SoundFX.play_3d("bush_rustle", res_node.global_position + Vector3(0, 0.9, 0), -9.0, rng.randf_range(0.86, 1.00), 24.0)
			var reed_tool := 1.75 if (is_axe or is_pick or tool_id in ["spear", "metal_spear"]) else 1.0
			GameState.add_item("fiber", maxi(3, int(round(4.5 * bonus_mult * reed_tool))))
			GameState.add_item("thatch", maxi(1, int(round(1.6 * bonus_mult))))
			GameState.grant_xp(6.0)
		"fiber_fern":
			SoundFX.play_3d("bush_rustle", res_node.global_position + Vector3(0, 0.6, 0), -9.2, rng.randf_range(0.96, 1.10), 22.0)
			var fern_tool := 1.70 if (is_axe or is_pick or tool_id in ["spear", "metal_spear"]) else 1.0
			GameState.add_item("fiber", maxi(3, int(round(4.2 * bonus_mult * fern_tool))))
			if bool(res_node.get_meta("is_spore_fern", false)) and rng.randf() < 0.28:
				GameState.add_item("biolume_spore", 1)
			elif rng.randf() < 0.35:
				GameState.add_item("narcoberries", maxi(1, int(round(bonus_mult))))
			GameState.grant_xp(6.0)
		"tree":
			SoundFX.play_3d("wood_chop", res_node.global_position + Vector3(0, 1.2, 0), -6.5, rng.randf_range(0.92, 1.06), 34.0)
			var giant_bonus := 1.28 if bool(res_node.get_meta("is_sauropod_canopy", false)) else 1.0
			var wood_amt := maxi(1, int(round((2.7 if is_axe else 1.5) * total_m * 0.7 * giant_bonus)))
			var thatch_amt := maxi(1, int(round((2.5 if is_pick else 1.4) * total_m * 0.7 * giant_bonus)))
			GameState.add_item("wood", wood_amt)
			GameState.add_item("thatch", thatch_amt)
			if bool(res_node.get_meta("is_palm", false)):
				GameState.add_item("fiber", maxi(2, int(round(2.4 * total_m * 0.65))))
			elif not bool(res_node.get_meta("is_burnt", false)) and (is_axe or is_pick or rng.randf() < 0.65):
				GameState.add_item("fiber", maxi(1, int(round(1.2 * bonus_mult))))
			if bool(res_node.get_meta("is_amber", false)) and rng.randf() < (0.85 if tool_id == "metal_hatchet" else 0.55):
				GameState.add_item("amber_resin", 1)
			if bool(res_node.get_meta("is_burnt", false)) and rng.randf() < 0.45:
				GameState.add_item("sulfur", 1)
			GameState.grant_xp(7.5)
		"rock":
			SoundFX.play_3d("stone_mine", res_node.global_position + Vector3(0, 0.8, 0), -6.5, rng.randf_range(0.92, 1.08), 32.0)
			var stone_amt := maxi(1, int(round((2.5 if is_axe else 1.5) * total_m * 0.7)))
			var flint_amt := maxi(2, int(round((3.4 if is_pick else 1.6) * total_m * 0.75)))
			GameState.add_item("stone", stone_amt)
			GameState.add_item("flint", flint_amt)
			GameState.grant_xp(7.5)
		"flint_deposit":
			SoundFX.play_3d("stone_mine", res_node.global_position + Vector3(0, 0.4, 0), -7.5, rng.randf_range(1.02, 1.16), 28.0)
			var fl_yield := maxi(3, int(round((4.2 if is_pick else 2.5) * total_m * 0.85)))
			GameState.add_item("flint", fl_yield)
			GameState.add_item("stone", maxi(1, int(round(bonus_mult))))
			if bool(res_node.get_meta("is_obsidian", false)) and rng.randf() < 0.40:
				GameState.add_item("sulfur", 1)
			GameState.grant_xp(7.0)
		"metal_vein":
			SoundFX.play_3d("metal_clink", res_node.global_position + Vector3(0, 0.9, 0), -7.0, rng.randf_range(0.92, 1.04), 34.0)
			var ore_amt := maxi(1, int(round((2.2 if is_pick else 1.0) * total_m * 0.75)))
			var vein_flint := maxi(1, int(round((2.0 if is_pick else 1.0) * total_m * 0.65)))
			GameState.add_item("metal_ore", ore_amt)
			GameState.add_item("flint", vein_flint)
			GameState.add_item("stone", 1)
			if rng.randf() < 0.65:
				GameState.add_item("sulfur", maxi(1, int(round(bonus_mult))))
			GameState.grant_xp(12.0)
		"crystal_outcrop":
			SoundFX.play_3d("metal_clink", res_node.global_position + Vector3(0, 0.9, 0), -7.5, rng.randf_range(1.06, 1.18), 34.0)
			var crys_amt := maxi(1, int(round((1.8 if is_pick else 1.0) * total_m * 0.75)))
			GameState.add_item("crystal", crys_amt)
			GameState.add_item("flint", maxi(1, int(round((1.5 if is_pick else 0.9) * total_m * 0.65))))
			if bool(res_node.get_meta("is_spore", false)):
				GameState.add_item("biolume_spore", 1)
			else:
				GameState.add_item("amber_resin", 1)
			GameState.grant_xp(14.0)

	var hp_left := int(res_node.get_meta("hp", 3)) - 1
	res_node.set_meta("hp", hp_left)
	var batch_mm := res_node.get_meta("batch_mm", null) as MultiMesh
	var b_idx := int(res_node.get_meta("batch_idx", -1))
	if hp_left <= 0:
		if batch_mm != null and b_idx >= 0 and b_idx < batch_mm.instance_count:
			batch_mm.set_instance_transform(b_idx, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0.0, -500.0, 0.0)))
		var col_ref := res_node.get_meta("phys_col", null) as CollisionShape3D
		if is_instance_valid(col_ref):
			if not col_ref.disabled:
				col_ref.disabled = true
				active_resource_collider_count = maxi(0, active_resource_collider_count - 1)
			var p_cell: Vector2i = res_node.get_meta("phys_cell", Vector2i(9999, 9999))
			if resource_phys_grid.has(p_cell):
				(resource_phys_grid[p_cell] as Array).erase(col_ref)
		# Deactivate in-place & queue for Foundation-Suppressed Natural Regeneration!
		res_node.remove_from_group("resource_nodes")
		res_node.set_meta("is_depleted", true)
		var resp_t := RESPAWN_TIMBER_STONE_SEC
		if res_type in ["bush", "reed_clump", "fiber_fern"]:
			resp_t = RESPAWN_FLORA_SEC
		elif res_type in ["metal_vein", "crystal_outcrop"]:
			resp_t = RESPAWN_MINERAL_SEC
		depleted_resources.append({"node": res_node, "timer": resp_t})
	else:
		if batch_mm != null and b_idx >= 0 and b_idx < batch_mm.instance_count:
			var base_xf: Transform3D = res_node.get_meta("batch_local_xf", Transform3D.IDENTITY)
			batch_mm.set_instance_transform(b_idx, Transform3D(base_xf.basis.scaled(Vector3.ONE * 0.88), base_xf.origin))
			var tw_b := res_node.create_tween()
			tw_b.tween_method(func(w: float):
				if is_instance_valid(batch_mm):
					var cur_b := base_xf.basis.scaled(Vector3.ONE * lerpf(0.88, 1.0, w))
					batch_mm.set_instance_transform(b_idx, Transform3D(cur_b, base_xf.origin)),
				0.0, 1.0, 0.14)
		else:
			var orig := res_node.scale
			var tw := res_node.create_tween()
			tw.tween_property(res_node, "scale", orig * 0.88, 0.06)
			tw.tween_property(res_node, "scale", orig, 0.09)
	return true

func harvest_nearby_nodes(center: Vector3, radius: float, dino_power: String) -> int:
	var count := 0
	for node in get_tree().get_nodes_in_group("resource_nodes"):
		if not (node is Node3D): continue
		var n3 := node as Node3D
		if n3.global_position.distance_to(center) > radius: continue
		var rtype: String = str(n3.get_meta("res_type", ""))
		var is_flora_fiber := rtype in ["bush", "reed_clump", "fiber_fern"]
		if dino_power == "brachio" and (is_flora_fiber or rtype == "tree"):
			hit_resource_node(n3, "metal_hatchet", 3.6 if rtype == "tree" else 3.8)
			count += 1
		elif dino_power in ["ceratops", "stego"] and (is_flora_fiber or rtype == "tree"):
			var b_mult := (3.4 if dino_power == "stego" else 2.8) if is_flora_fiber else 2.2
			hit_resource_node(n3, "stone_hatchet", b_mult)
			count += 1
		elif dino_power in ["ankylo_club", "ankylo"] and rtype in ["rock", "flint_deposit", "metal_vein", "crystal_outcrop"]:
			hit_resource_node(n3, "metal_pick", 3.0 if dino_power == "ankylo" else 2.2)
			count += 1
		elif dino_power in ["horn_smash", "rex", "woolly_rhino", "spino"] and (is_flora_fiber or rtype in ["tree", "rock", "flint_deposit"]):
			hit_resource_node(n3, "stone_hatchet", 2.4)
			count += 1
		elif dino_power == "raptor" and is_flora_fiber:
			hit_resource_node(n3, "", 1.5)
			count += 1
	return count

func is_near_player_structure(pos: Vector3, min_dist: float) -> bool:
	var min_sq := min_dist * min_dist
	for st in structures_root.get_children():
		if not (st is Node3D):
			continue
		var sid := str(st.get_meta("struct_id", ""))
		if sid.is_empty() or sid == "explorer_chest":
			continue
		if (st as Node3D).global_position.distance_squared_to(pos) <= min_sq:
			return true
	return false

func _restore_single_depleted_resource(r_node: Node3D) -> void:
	if not is_instance_valid(r_node):
		return
	r_node.set_meta("is_depleted", false)
	r_node.set_meta("hp", maxi(1, int(r_node.get_meta("max_hp", 4))))
	if not r_node.is_in_group("resource_nodes"):
		r_node.add_to_group("resource_nodes")
	var batch_mm := r_node.get_meta("batch_mm", null) as MultiMesh
	var b_idx := int(r_node.get_meta("batch_idx", -1))
	if batch_mm != null and b_idx >= 0 and b_idx < batch_mm.instance_count:
		var base_xf: Transform3D = r_node.get_meta("batch_local_xf", Transform3D.IDENTITY)
		batch_mm.set_instance_transform(b_idx, base_xf)
	var col_ref := r_node.get_meta("phys_col", null) as CollisionShape3D
	if is_instance_valid(col_ref):
		var p_cell: Vector2i = r_node.get_meta("phys_cell", Vector2i(9999, 9999))
		if not resource_phys_grid.has(p_cell):
			resource_phys_grid[p_cell] = []
		var arr: Array = resource_phys_grid[p_cell]
		if not arr.has(col_ref):
			arr.append(col_ref)
		if active_phys_cell.x < 9000 and absi(p_cell.x - active_phys_cell.x) <= 1 and absi(p_cell.y - active_phys_cell.y) <= 1:
			if col_ref.disabled:
				col_ref.disabled = false
				active_resource_collider_count += 1
		else:
			col_ref.disabled = true

func tick_resource_regeneration(dt: float) -> int:
	if depleted_resources.is_empty():
		return 0
	if not is_instance_valid(cached_player):
		cached_player = get_tree().get_first_node_in_group("player") as Node3D
	var regrown := 0
	var i := depleted_resources.size() - 1
	while i >= 0:
		var entry: Dictionary = depleted_resources[i]
		var r_node := entry.get("node") as Node3D
		if not is_instance_valid(r_node):
			depleted_resources.remove_at(i)
			i -= 1
			continue
		var rem := float(entry["timer"]) - dt
		if rem > 0.0:
			entry["timer"] = rem
			i -= 1
			continue
		# Foundation Suppression: never regrow trees, rocks or bushes within 22m of player structures!
		if is_near_player_structure(r_node.global_position, STRUCTURE_RESOURCE_SUPPRESS_RADIUS):
			entry["timer"] = 45.0
			i -= 1
			continue
		# Safety clearance so solid boulders/trunks don't pop directly on top of the standing player
		var rtype := str(r_node.get_meta("res_type", ""))
		if rtype in ["tree", "rock", "metal_vein", "crystal_outcrop"] and is_instance_valid(cached_player):
			if cached_player.global_position.distance_squared_to(r_node.global_position) < 30.25:
				entry["timer"] = 12.0
				i -= 1
				continue
		_restore_single_depleted_resource(r_node)
		depleted_resources.remove_at(i)
		regrown += 1
		i -= 1
	return regrown

func reset_all_depleted_resources() -> void:
	for entry: Dictionary in depleted_resources:
		var rn := entry.get("node") as Node3D
		if is_instance_valid(rn):
			_restore_single_depleted_resource(rn)
	depleted_resources.clear()

# ==============================================================================
# WILDLIFE SPAWNING ACROSS THE 6 BIOMES
# ==============================================================================
func spawn_creature(dna: Dictionary, pos: Vector3, tamed := false, juvenile := false) -> CreatureActor:
	var actor := CreatureActor.new()
	var spawn_y := maxf(pos.y, elevation(pos.x, pos.z) + 0.18)
	actor.position = Vector3(pos.x, spawn_y, pos.z)
	actor.home_pos = actor.position
	creatures_root.add_child(actor)
	actor.setup_creature(dna, self, tamed, juvenile)
	return actor

func spawn_initial_wildlife() -> void:
	# Sanctuary Valley & Coastal Grazing Pachyrhinosaurus Herds
	var cera_m := Genome.create_wild("ceratops", 3, rng)
	cera_m["sex"] = "M"
	spawn_creature(cera_m, Vector3(-22.0, 0.0, 18.0))

	var cera_f := Genome.create_wild("ceratops", 4, rng)
	cera_f["sex"] = "F"
	spawn_creature(cera_f, Vector3(-26.0, 0.0, 12.0))

	for spot: Vector3 in [
		Vector3(24.0, 0.0, 72.0), Vector3(32.0, 0.0, 66.0),
		Vector3(38.0, 0.0, 114.0), Vector3(48.0, 0.0, 120.0),
		Vector3(24.0, 0.0, -32.0), Vector3(32.0, 0.0, -38.0),
		Vector3(-88.0, 0.0, 58.0), Vector3(145.0, 0.0, -18.0)
	]:
		spawn_creature(Genome.create_wild("ceratops", rng.randi_range(3, 9), rng), spot)

	# Western Redwood Foothills, Ravine & Spore Grotto Utahraptor Packs
	var rap_m := Genome.create_wild("raptor", 3, rng)
	rap_m["sex"] = "M"
	spawn_creature(rap_m, Vector3(-58.0, 0.0, -4.0))

	var rap_f := Genome.create_wild("raptor", 5, rng)
	rap_f["sex"] = "F"
	if (rap_f["mutations"] as Array).is_empty():
		(rap_f["mutations"] as Array).append("dorsal_sail")
		rap_f["mutation_count"] = 1
	spawn_creature(rap_f, Vector3(-66.0, 0.0, -10.0))

	for rw_pack_p: Vector3 in [Vector3(-136.0, 0.0, 26.0), Vector3(-144.0, 0.0, 20.0), Vector3(-192.0, 0.0, -16.0)]:
		spawn_creature(Genome.create_wild("raptor", rng.randi_range(5, 10), rng), rw_pack_p)

	var grotto_rap := Genome.create_wild("raptor", 8, rng)
	if (grotto_rap["mutations"] as Array).is_empty():
		(grotto_rap["mutations"] as Array).append("radiant_biolume")
		grotto_rap["coat"]["biolum_strength"] = 2.0
		grotto_rap["mutation_count"] = 1
	spawn_creature(grotto_rap, Vector3(124.0, 0.0, 96.0))

	for i in range(3):
		var r_dna := Genome.create_wild("raptor", rng.randi_range(4, 9), rng)
		spawn_creature(r_dna, Vector3(56.0 + i * 7.0, 0.0, 22.0 - i * 7.0))

	# Northern Mount Ignis Flanks & Obsidian Plateau Tyrannus Rexes + Alpha Tyrannus!
	var rex_f := Genome.create_wild("rex", 8, rng)
	rex_f["sex"] = "F"
	spawn_creature(rex_f, Vector3(-32.0, 0.0, -136.0))

	var rex_m := Genome.create_wild("rex", 10, rng)
	rex_m["sex"] = "M"
	spawn_creature(rex_m, Vector3(34.0, 0.0, -138.0))

	var highland_rex := Genome.create_wild("rex", 9, rng)
	spawn_creature(highland_rex, Vector3(188.0, 0.0, -48.0))

	var alpha_rex_actor := spawn_regional_alpha_champion("alpha_volcanic_rex")
	var alpha_rhino_actor := spawn_regional_alpha_champion("alpha_glacial_rhino")
	var alpha_spino_actor := spawn_regional_alpha_champion("alpha_abyssal_spino")
	assert(alpha_rex_actor != null and alpha_rhino_actor != null and alpha_spino_actor != null)

	# Frostpeak Subalpine Taiga & Cirque Pass Cold-Adapted Pale/Glacial Megafauna!
	for frost_cera_p: Vector3 in [Vector3(-46.0, 0.0, 126.0), Vector3(-56.0, 0.0, 134.0)]:
		var fc_dna := Genome.create_wild("ceratops", rng.randi_range(6, 11), rng)
		fc_dna["coat"]["primary"] = Color("#d8e4ec").to_html(false)
		fc_dna["coat"]["secondary"] = Color("#7c98ad").to_html(false)
		spawn_creature(fc_dna, frost_cera_p)

	for frost_rap_p: Vector3 in [Vector3(-76.0, 0.0, 152.0), Vector3(-84.0, 0.0, 158.0)]:
		var fr_dna := Genome.create_wild("raptor", rng.randi_range(7, 12), rng)
		fr_dna["coat"]["primary"] = Color("#dce8f2")
		fr_dna["coat"]["underbelly"] = Color("#5f7e96")
		spawn_creature(fr_dna, frost_rap_p)

	# 1. Stegosaurus Herds (River Valley Meadows, Redwood Outskirts & Subtropical Lushlands)
	var stego_m := Genome.create_wild("stego", 5, rng); stego_m["sex"] = "M"
	var stego_f := Genome.create_wild("stego", 6, rng); stego_f["sex"] = "F"
	spawn_creature(stego_m, Vector3(-36.0, 0.0, 30.0))
	spawn_creature(stego_f, Vector3(-44.0, 0.0, 36.0))
	for stego_p: Vector3 in [Vector3(44.0, 0.0, 48.0), Vector3(52.0, 0.0, 54.0), Vector3(-98.0, 0.0, -34.0)]:
		spawn_creature(Genome.create_wild("stego", rng.randi_range(4, 10), rng), stego_p)

	# 2. Pteranodon Sky & Cliff Flocks (Sanctuary Cliffs, Coral Bay Coast & Waterfall Highlands)
	var ptera_m := Genome.create_wild("pteranodon", 4, rng); ptera_m["sex"] = "M"
	var ptera_f := Genome.create_wild("pteranodon", 5, rng); ptera_f["sex"] = "F"
	spawn_creature(ptera_m, Vector3(18.0, 0.0, 52.0))
	spawn_creature(ptera_f, Vector3(25.0, 0.0, 56.0))
	for ptera_p: Vector3 in [Vector3(16.0, 0.0, 118.0), Vector3(88.0, 0.0, -24.0), Vector3(-74.0, 0.0, 68.0)]:
		spawn_creature(Genome.create_wild("pteranodon", rng.randi_range(4, 10), rng), ptera_p)

	# 3. Ankylosaurus Armored Quarry Pairs (Volcanic Ash Badlands & Basalt Iron Highlands)
	var anky_m := Genome.create_wild("ankylo", 6, rng); anky_m["sex"] = "M"
	var anky_f := Genome.create_wild("ankylo", 7, rng); anky_f["sex"] = "F"
	spawn_creature(anky_m, Vector3(-24.0, 0.0, -104.0))
	spawn_creature(anky_f, Vector3(-16.0, 0.0, -110.0))
	for anky_p: Vector3 in [Vector3(42.0, 0.0, -116.0), Vector3(118.0, 0.0, -14.0), Vector3(128.0, 0.0, -22.0)]:
		spawn_creature(Genome.create_wild("ankylo", rng.randi_range(5, 11), rng), anky_p)

	# 4. Woolly Rhinos (Frostpeak Glacial Massif & Subalpine Snowbound Taiga!)
	var rhino_m := Genome.create_wild("woolly_rhino", 7, rng); rhino_m["sex"] = "M"
	var rhino_f := Genome.create_wild("woolly_rhino", 8, rng); rhino_f["sex"] = "F"
	spawn_creature(rhino_m, Vector3(-52.0, 0.0, 138.0))
	spawn_creature(rhino_f, Vector3(-62.0, 0.0, 146.0))
	for rhino_p: Vector3 in [Vector3(-88.0, 0.0, 178.0), Vector3(-38.0, 0.0, 166.0)]:
		spawn_creature(Genome.create_wild("woolly_rhino", rng.randi_range(6, 12), rng), rhino_p)

	# 5. Spinosaurus Semi-Aquatic Leviathans (Deepened Coral Lagoon, Atoll Islands, Waterfall Plunge Pool & Western River!)
	var spino_m := Genome.create_wild("spino", 9, rng); spino_m["sex"] = "M"
	var spino_f := Genome.create_wild("spino", 10, rng); spino_f["sex"] = "F"
	spawn_creature(spino_m, Vector3(38.0, 0.0, 142.0))
	spawn_creature(spino_f, Vector3(78.0, 0.0, -10.0))
	spawn_creature(Genome.create_wild("spino", 8, rng), Vector3(-118.0, 0.0, -9.0))
	spawn_creature(Genome.create_wild("spino", 11, rng), Vector3(96.0, 0.0, 248.0))

	# 6. Wildlife Across Newly Enlarged Biomes & Landmarks (Cenote, Atolls, Frosthorn Pass, Boneyard, Geothermal Mesa & Deep Redwoods!)
	for cen_p: Vector3 in [Vector3(242.0, 0.0, 184.0), Vector3(264.0, 0.0, 204.0)]:
		var c_rap := Genome.create_wild("raptor", rng.randi_range(8, 13), rng)
		if not (c_rap["mutations"] as Array).has("radiant_biolume"):
			(c_rap["mutations"] as Array).append("radiant_biolume")
			c_rap["coat"]["biolum_strength"] = 2.2
		spawn_creature(c_rap, cen_p)
	for fh_p: Vector3 in [Vector3(-192.0, 0.0, 238.0), Vector3(-228.0, 0.0, 266.0)]:
		spawn_creature(Genome.create_wild("woolly_rhino", rng.randi_range(8, 13), rng), fh_p)
	spawn_creature(Genome.create_wild("rex", 12, rng), Vector3(-224.0, 0.0, -168.0))
	spawn_creature(Genome.create_wild("ankylo", 10, rng), Vector3(268.0, 0.0, -64.0))
	spawn_creature(Genome.create_wild("stego", 9, rng), Vector3(-262.0, 0.0, 52.0))
	spawn_creature(Genome.create_wild("pteranodon", 8, rng), Vector3(62.0, 0.0, 244.0))

	# 7. Brachiosaurus Towering Sauropod Canopy-Browser Herds (Sanctuary Meadows, River Groves, Savanna Foothills, Highlands & Lushlands!)
	var brachio_m := Genome.create_wild("brachio", 6, rng); brachio_m["sex"] = "M"
	var brachio_f := Genome.create_wild("brachio", 8, rng); brachio_f["sex"] = "F"
	spawn_creature(brachio_m, Vector3(-28.0, 0.0, 38.0))
	spawn_creature(brachio_f, Vector3(32.0, 0.0, 44.0))
	for br_spot: Vector3 in [
		Vector3(-76.0, 0.0, 22.0),
		Vector3(58.0, 0.0, -42.0),
		Vector3(-28.0, 0.0, -68.0),
		Vector3(148.0, 0.0, 14.0),
		Vector3(64.0, 0.0, 92.0),
	]:
		spawn_creature(Genome.create_wild("brachio", rng.randi_range(6, 13), rng), br_spot)
	# Extra Amber Megalith Redwood Guardian Brachiosaurus & Stegosaurus near the western wild nest
	spawn_creature(Genome.create_wild("brachio", 11, rng), Vector3(-258.0, 0.0, 34.0))

const BIOME_HABITAT_ZONES := [
	{"id": "sanctuary", "center": Vector2(8.0, 52.0), "radius": 72.0, "target": 9, "species": ["ceratops", "stego", "pteranodon", "brachio"], "lv": Vector2i(3, 9)},
	{"id": "redwoods", "center": Vector2(-168.0, 22.0), "radius": 82.0, "target": 8, "species": ["raptor", "stego", "brachio", "ceratops"], "lv": Vector2i(5, 11)},
	{"id": "spore_cenote", "center": Vector2(210.0, 162.0), "radius": 68.0, "target": 5, "species": ["raptor", "ceratops"], "lv": Vector2i(7, 13)},
	{"id": "coral_lagoon", "center": Vector2(66.0, 188.0), "radius": 82.0, "target": 7, "species": ["pteranodon", "spino", "ceratops", "brachio"], "lv": Vector2i(5, 12)},
	{"id": "basalt_highlands", "center": Vector2(182.0, -44.0), "radius": 76.0, "target": 6, "species": ["ankylo", "rex", "pteranodon", "brachio"], "lv": Vector2i(6, 12)},
	{"id": "volcanic", "center": Vector2(-68.0, -142.0), "radius": 82.0, "target": 6, "species": ["rex", "ankylo", "raptor"], "lv": Vector2i(8, 13)},
	{"id": "frostpeak", "center": Vector2(-128.0, 198.0), "radius": 84.0, "target": 7, "species": ["woolly_rhino", "ceratops", "raptor"], "lv": Vector2i(7, 13)},
]

func spawn_regional_alpha_champion(alpha_id: String) -> CreatureActor:
	var dir_rng := RandomNumberGenerator.new()
	dir_rng.randomize()
	if alpha_id == "alpha_volcanic_rex":
		var a_rex := Genome.create_wild("rex", 15, dir_rng, true)
		a_rex["nickname"] = "Alpha Volcanic Tyrannus"
		var actor := spawn_creature(a_rex, Vector3(0.0, 0.0, -158.0))
		actor.set_meta("is_alpha_boss", true)
		actor.set_meta("alpha_id", alpha_id)
		actor.update_nameplate_text()
		return actor
	elif alpha_id == "alpha_glacial_rhino":
		var a_rhino := Genome.create_wild("woolly_rhino", 16, dir_rng, true)
		a_rhino["nickname"] = "Alpha Glacial Woolly Rhino"
		a_rhino["coat"]["primary"] = Color("#1e3040")
		a_rhino["coat"]["underbelly"] = Color("#a8cee3")
		a_rhino["coat"]["pattern_col"] = Color("#42f2ff")
		a_rhino["coat"]["biolum_col"] = Color("#54f7ff")
		var actor2 := spawn_creature(a_rhino, Vector3(-188.0, 0.0, 244.0))
		actor2.set_meta("is_alpha_boss", true)
		actor2.set_meta("alpha_id", alpha_id)
		actor2.refresh_visual_dna()
		return actor2
	elif alpha_id == "alpha_abyssal_spino":
		var a_spino := Genome.create_wild("spino", 16, dir_rng, true)
		a_spino["nickname"] = "Alpha Abyssal Spinosaurus"
		a_spino["mutations"] = ["dorsal_sail", "venom_fangs", "radiant_biolume", "titan_frame"] as Array[String]
		a_spino["coat"]["primary"] = Color("#11282e")
		a_spino["coat"]["underbelly"] = Color("#559994")
		a_spino["coat"]["pattern_col"] = Color("#2effa8")
		a_spino["coat"]["biolum_col"] = Color("#24ffbe")
		var actor3 := spawn_creature(a_spino, Vector3(74.0, 0.0, 246.0))
		actor3.set_meta("is_alpha_boss", true)
		actor3.set_meta("alpha_id", alpha_id)
		actor3.refresh_visual_dna()
		return actor3
	return null

func tick_wildlife_respawn_director(dt: float, ignore_player_dist := false) -> int:
	if not is_instance_valid(cached_player):
		cached_player = get_tree().get_first_node_in_group("player") as Node3D
	var p_pos := cached_player.global_position if is_instance_valid(cached_player) else Vector3(0.0, 3.0, 26.0)
	var dir_rng := RandomNumberGenerator.new()
	dir_rng.randomize()

	var living_wild: Array[CreatureActor] = []
	var alive_alphas := {}
	for n in creatures_root.get_children():
		if not (n is CreatureActor):
			continue
		var c := n as CreatureActor
		if c.is_dead:
			continue
		if not c.is_tamed:
			living_wild.append(c)
			if c.has_meta("alpha_id"):
				alive_alphas[str(c.get_meta("alpha_id"))] = true

	var spawned_now := 0
	# 1. Maintain Regional Alpha Champion Respawn Timers
	var alpha_locs := {
		"alpha_volcanic_rex": Vector3(0.0, 0.0, -158.0),
		"alpha_glacial_rhino": Vector3(-188.0, 0.0, 244.0),
		"alpha_abyssal_spino": Vector3(74.0, 0.0, 246.0),
	}
	for aid: String in alpha_locs.keys():
		if alive_alphas.has(aid):
			alpha_respawn_timers.erase(aid)
		else:
			var cur_t := float(alpha_respawn_timers.get(aid, ALPHA_RESPAWN_SEC)) - dt
			if cur_t <= 0.0:
				var a_spot: Vector3 = alpha_locs[aid]
				if (ignore_player_dist or p_pos.distance_to(a_spot) >= 72.0) and not is_near_player_structure(a_spot, 38.0):
					if spawn_regional_alpha_champion(aid) != null:
						alpha_respawn_timers.erase(aid)
						spawned_now += 1
				else:
					alpha_respawn_timers[aid] = 30.0
			else:
				alpha_respawn_timers[aid] = cur_t

	# 2. Maintain Regional Biome Wild Population Budgets (Off-Camera & Away From Homesteads!)
	if living_wild.size() >= 68:
		return spawned_now
	for zone: Dictionary in BIOME_HABITAT_ZONES:
		if living_wild.size() + spawned_now >= 68:
			break
		var zc: Vector2 = zone["center"]
		var zr := float(zone["radius"])
		var count_here := 0
		for wc: CreatureActor in living_wild:
			if Vector2(wc.global_position.x - zc.x, wc.global_position.z - zc.y).length() <= zr * 1.25:
				count_here += 1
		var deficit := int(zone["target"]) - count_here
		if deficit <= 0:
			continue
		var to_spawn := mini(deficit, 2)
		var sp_pool: Array = zone["species"]
		var lv_range: Vector2i = zone["lv"]
		for _s_i in range(to_spawn):
			var ang := dir_rng.randf() * TAU
			var dist := dir_rng.randf_range(12.0, zr)
			var sx := clampf(zc.x + cos(ang) * dist, -HALF_SIZE + 36.0, HALF_SIZE - 36.0)
			var sz := clampf(zc.y + sin(ang) * dist, -HALF_SIZE + 36.0, HALF_SIZE - 36.0)
			var sy := elevation(sx, sz)
			var cand := Vector3(sx, maxf(WATER_Y, sy), sz)
			if not ignore_player_dist and p_pos.distance_to(cand) < 75.0:
				continue
			if is_near_player_structure(cand, 38.0) or is_in_lava_hazard(sx, sz, 1.5):
				continue
			var sp_pick := str(sp_pool[dir_rng.randi() % sp_pool.size()])
			if sy < WATER_Y - 1.2 and sp_pick != "spino" and sp_pick != "pteranodon":
				continue
			var w_dna := Genome.create_wild(sp_pick, dir_rng.randi_range(lv_range.x, lv_range.y), dir_rng)
			if str(zone["id"]) == "frostpeak" and sp_pick in ["ceratops", "raptor"]:
				w_dna["coat"]["primary"] = Color("#dce8f2")
				w_dna["coat"]["underbelly"] = Color("#5f7e96")
			elif str(zone["id"]) == "spore_cenote" and sp_pick == "raptor" and not (w_dna["mutations"] as Array).has("radiant_biolume"):
				(w_dna["mutations"] as Array).append("radiant_biolume")
				w_dna["coat"]["biolum_strength"] = 2.0
			spawn_creature(w_dna, cand)
			spawned_now += 1
	return spawned_now

# ==============================================================================
# GUARDED WILD MUTATED EGG-NEST HEISTS (6 LANDMARK CLUTCHES)
# ==============================================================================
const WILD_NEST_SITES := [
	{"id": "nest_cenote", "title": "Cenote Spore-Raptor Clutch", "pos": Vector2(248.0, 192.0), "species": "raptor", "level": 13, "muts": ["radiant_biolume", "acid_spit"], "glow": Color("#24f5e8")},
	{"id": "nest_boneyard", "title": "Boneyard Apex Rex Clutch", "pos": Vector2(-216.0, -176.0), "species": "rex", "level": 15, "muts": ["horns", "osteoderms"], "glow": Color("#ff6424")},
	{"id": "nest_geothermal", "title": "Geothermal Ankylo Clutch", "pos": Vector2(254.0, -68.0), "species": "ankylo", "level": 13, "muts": ["tail_club", "osteoderms"], "glow": Color("#ffba38")},
	{"id": "nest_atoll", "title": "Atoll Leviathan Spino Clutch", "pos": Vector2(60.0, 248.0), "species": "spino", "level": 14, "muts": ["dorsal_sail", "venom_fangs"], "glow": Color("#2effa8")},
	{"id": "nest_ice_arch", "title": "Frosthorn Rhino Clutch", "pos": Vector2(-198.0, 246.0), "species": "woolly_rhino", "level": 14, "muts": ["horns", "titan_frame"], "glow": Color("#54f0ff")},
	{"id": "nest_amber_ring", "title": "Amber Ring Brachio Clutch", "pos": Vector2(-268.0, 40.0), "species": "brachio", "level": 14, "muts": ["crest", "titan_frame"], "glow": Color("#ffd238")},
]

func _roll_wild_nest_egg_dna(site: Dictionary) -> Dictionary:
	var sp_id := str(site["species"])
	var lv := int(site["level"]) + rng.randi_range(0, 2)
	var dna := Genome.create_wild(sp_id, lv, rng, false)
	var mut_list: Array[String] = []
	for m in (site["muts"] as Array):
		var ms := str(m)
		if Genome.MUTATION_CATALOG.has(ms) and not mut_list.has(ms):
			mut_list.append(ms)
	dna["mutations"] = mut_list
	dna["mutation_count"] = maxi(1, mut_list.size())
	var glow_c: Color = site["glow"]
	dna["coat"]["biolum_col"] = glow_c
	dna["coat"]["pattern_col"] = glow_c
	dna["coat"]["pattern_type"] = 5 if sp_id == "brachio" else 4
	dna["coat"]["biolum_strength"] = 2.0
	if mut_list.has("titan_frame"):
		dna["morph"]["body_scale"] = clampf(float(dna["morph"]["body_scale"]) * 1.18, 1.05, 1.48)
		dna["stat_points"]["hp"] = int(dna["stat_points"]["hp"]) + 4
		dna["stat_points"]["melee"] = int(dna["stat_points"]["melee"]) + 3
	var titles: Array[String] = []
	for mk: String in mut_list:
		titles.append(str(Genome.MUTATION_CATALOG[mk]["title"]))
	dna["mutation_log"] = "Wild Mutated Clutch: " + ", ".join(titles)
	dna["lineage"] = "Wild Nest Heist (" + str(site["title"]) + ")"
	return dna

func build_wild_egg_nests() -> void:
	var thatch_mat := StandardMaterial3D.new()
	thatch_mat.albedo_color = Color("#96743c")
	thatch_mat.roughness = 0.92
	var mud_mat := make_rock_mat(Color(0.58, 0.48, 0.38), 0.25, 0.65)

	for site: Dictionary in WILD_NEST_SITES:
		var p2: Vector2 = site["pos"]
		var ny := maxf(WATER_Y + 0.32, elevation(p2.x, p2.y))
		var nest := StaticBody3D.new()
		nest.position = Vector3(p2.x, ny, p2.y)
		nest.collision_layer = 2
		nest.collision_mask = 0
		nest.add_to_group("wild_egg_nests")
		nest.set_meta("nest_id", str(site["id"]))
		nest.set_meta("nest_title", str(site["title"]))
		nest.set_meta("site_def", site)
		var egg_dna := _roll_wild_nest_egg_dna(site)
		nest.set_meta("egg_dna", egg_dna)
		nest.set_meta("has_egg", true)
		nest.set_meta("respawn_timer", 0.0)

		var mound := CylinderMesh.new(); mound.top_radius = 1.15; mound.bottom_radius = 1.55; mound.height = 0.36
		var m_mi := MeshInstance3D.new(); m_mi.mesh = mound; m_mi.position = Vector3(0, 0.14, 0); m_mi.material_override = mud_mat
		nest.add_child(m_mi)

		var rim := TorusMesh.new(); rim.inner_radius = 0.62; rim.outer_radius = 1.18
		var r_mi := MeshInstance3D.new(); r_mi.mesh = rim; r_mi.position = Vector3(0, 0.32, 0); r_mi.material_override = thatch_mat
		nest.add_child(r_mi)

		var egg_vis := Node3D.new()
		egg_vis.name = "NestEggVisual"
		nest.add_child(egg_vis)

		var glow_c: Color = site["glow"]
		var emat := StandardMaterial3D.new()
		emat.albedo_color = Color("#f4ecd8").lerp(glow_c, 0.25)
		emat.roughness = 0.30
		emat.emission_enabled = true
		emat.emission = glow_c
		emat.emission_energy_multiplier = 1.65

		var esp := SphereMesh.new(); esp.radius = 0.38; esp.height = 0.96
		var e_mi := MeshInstance3D.new(); e_mi.mesh = esp; e_mi.position = Vector3(0, 0.62, 0); e_mi.material_override = emat
		egg_vis.add_child(e_mi)

		for acc_i in range(2):
			var small_sp := SphereMesh.new(); small_sp.radius = 0.22; small_sp.height = 0.52
			var sm_mi := MeshInstance3D.new(); sm_mi.mesh = small_sp
			var ang := 0.8 + float(acc_i) * 2.3
			sm_mi.position = Vector3(cos(ang) * 0.42, 0.44, sin(ang) * 0.42)
			sm_mi.rotation = Vector3(0.18, ang, -0.22)
			sm_mi.material_override = emat
			egg_vis.add_child(sm_mi)

		var n_light := OmniLight3D.new()
		n_light.light_color = glow_c
		n_light.light_energy = 1.75
		n_light.omni_range = 11.0
		n_light.distance_fade_enabled = true
		n_light.distance_fade_begin = 62.0
		n_light.distance_fade_length = 16.0
		n_light.position = Vector3(0, 1.05, 0)
		egg_vis.add_child(n_light)

		var ncol := CollisionShape3D.new(); var nshp := CylinderShape3D.new(); nshp.radius = 1.25; nshp.height = 0.95
		ncol.shape = nshp; ncol.position = Vector3(0, 0.48, 0)
		nest.add_child(ncol)

		add_station_sign(nest, "", Vector3(0, 1.65, 0), glow_c.lightened(0.32))
		_refresh_wild_nest_label(nest)
		wild_nests_root.add_child(nest)

func _refresh_wild_nest_label(nest: Node3D) -> void:
	if not is_instance_valid(nest):
		return
	var title := str(nest.get_meta("nest_title", "Wild Dinosaur Nest"))
	var has_egg := bool(nest.get_meta("has_egg", false))
	var sign_lbl := nest.get_node_or_null("StationSign") as Label3D
	if has_egg:
		var edna: Dictionary = nest.get_meta("egg_dna", {})
		var lv := int(edna.get("level", 12))
		var mc := int(edna.get("mutation_count", 1))
		nest.set_meta("label", "%s (Lv %d ★Mut×%d) [Press E to Steal Mutated Wild Egg!]" % [title, lv, mc])
		if sign_lbl:
			sign_lbl.text = "🥚 %s (Lv %d ★Mut×%d)\n[E] Steal Mutated Egg (Alerts Guardians!)" % [title, lv, mc]
	else:
		var rem := maxf(0.0, float(nest.get_meta("respawn_timer", 0.0)))
		nest.set_meta("label", "%s (Empty — New Clutch in %.0fs)" % [title, rem])
		if sign_lbl:
			sign_lbl.text = "🪹 %s (Plundered)\nNew Clutch in %.0fs" % [title, rem]

func steal_wild_nest_egg(nest_node: Node3D, thief: Node3D) -> bool:
	if not is_instance_valid(nest_node) or not nest_node.is_in_group("wild_egg_nests"):
		return false
	if not bool(nest_node.get_meta("has_egg", false)):
		var rem := float(nest_node.get_meta("respawn_timer", 0.0))
		GameState.toast_requested.emit("This wild nest was recently raided — a new clutch will be laid in %.0fs!" % maxf(1.0, rem))
		return false

	var edna: Dictionary = (nest_node.get_meta("egg_dna", {}) as Dictionary).duplicate(true)
	GameState.push_stolen_egg(edna)
	GameState.grant_xp(55.0)
	nest_node.set_meta("has_egg", false)
	nest_node.set_meta("respawn_timer", 180.0)
	var vis := nest_node.get_node_or_null("NestEggVisual") as Node3D
	if vis:
		vis.visible = false
	_refresh_wild_nest_label(nest_node)

	SoundFX.play_3d("predator_growl", nest_node.global_position + Vector3(0, 1.5, 0), -4.5, 0.78, 72.0)
	var enraged_cnt := 0
	if is_instance_valid(thief):
		for node in get_tree().get_nodes_in_group("creatures"):
			if not (node is CreatureActor):
				continue
			var c := node as CreatureActor
			if c.is_tamed or c.is_dead or c.is_unconscious:
				continue
			if c.global_position.distance_to(nest_node.global_position) <= 48.0:
				c.aggro_target = thief
				enraged_cnt += 1

	var sp_name := str(Genome.SPECIES_DEFS.get(str(edna.get("species", "raptor")), {}).get("name", "Dino"))
	var lv := int(edna.get("level", 12))
	var mc := int(edna.get("mutation_count", 1))
	GameState.toast_requested.emit("⚠ EGG HEIST! Stole Mutated %s Egg (Lv %d ★Mut×%d)! %d wild guardian(s) enraged — RUN or FLY!" % [sp_name, lv, mc, enraged_cnt])
	return true

func update_wild_egg_nests(delta: float) -> void:
	for n in wild_nests_root.get_children():
		if not (n is Node3D) or bool(n.get_meta("has_egg", true)):
			continue
		var prev_rem := float(n.get_meta("respawn_timer", 0.0))
		var rem := prev_rem - delta
		if rem <= 0.0:
			var site: Dictionary = n.get_meta("site_def", WILD_NEST_SITES[0])
			n.set_meta("egg_dna", _roll_wild_nest_egg_dna(site))
			n.set_meta("has_egg", true)
			n.set_meta("respawn_timer", 0.0)
			var vis := n.get_node_or_null("NestEggVisual") as Node3D
			if vis:
				vis.visible = true
			_refresh_wild_nest_label(n)
		else:
			n.set_meta("respawn_timer", rem)
			if int(prev_rem) != int(rem):
				_refresh_wild_nest_label(n)

# ==============================================================================
# SNAP-GRID HOMESTEAD BUILDING, STATIONS & EXPLORER RELIC CHESTS
# ==============================================================================
func find_nearest_unoccupied_doorway(raw_pos: Vector3, max_dist := 5.5) -> Node3D:
	var best_frame: Node3D = null
	var best_d := max_dist
	for st in structures_root.get_children():
		if not (st is Node3D) or str(st.get_meta("struct_id", "")) != "doorway":
			continue
		var frame := st as Node3D
		var d := frame.global_position.distance_to(raw_pos)
		if d > best_d:
			continue
		var occupied := false
		for other in structures_root.get_children():
			if other is Node3D and str(other.get_meta("struct_id", "")) == "door":
				var fp: Vector3 = other.get_meta("frame_pos", (other as Node3D).global_position)
				if fp.distance_to(frame.global_position) < 0.55:
					occupied = true
					break
		if not occupied:
			best_d = d
			best_frame = frame
	return best_frame

func find_nearest_unoccupied_dino_gateframe(raw_pos: Vector3, max_dist := 7.5) -> Node3D:
	var best_frame: Node3D = null
	var best_d := max_dist
	for st in structures_root.get_children():
		if not (st is Node3D) or str(st.get_meta("struct_id", "")) != "dino_gateframe":
			continue
		var frame := st as Node3D
		var d := frame.global_position.distance_to(raw_pos)
		if d > best_d:
			continue
		var occupied := false
		for other in structures_root.get_children():
			if other is Node3D and str(other.get_meta("struct_id", "")) == "dino_gate":
				var fp: Vector3 = other.get_meta("frame_pos", (other as Node3D).global_position)
				if fp.distance_to(frame.global_position) < 0.75:
					occupied = true
					break
		if not occupied:
			best_d = d
			best_frame = frame
	return best_frame

func snap_build_position(raw_pos: Vector3, struct_id: String, yaw_steps: int, fine_yaw_override := -999.0) -> Transform3D:
	var is_grid_ortho := struct_id in ["foundation", "roof", "ramp", "wall", "window_wall", "fence", "doorway"]
	var rot_y := float(posmod(yaw_steps, 4)) * (PI * 0.5)
	if not is_grid_ortho and fine_yaw_override > -900.0:
		rot_y = fine_yaw_override
	var out_pos := raw_pos
	if struct_id == "door":
		var near_frame := find_nearest_unoccupied_doorway(raw_pos, 5.5)
		if is_instance_valid(near_frame):
			return near_frame.global_transform
	elif struct_id == "dino_gate":
		var near_gf := find_nearest_unoccupied_dino_gateframe(raw_pos, 7.5)
		if is_instance_valid(near_gf):
			return near_gf.global_transform
	if struct_id == "foundation":
		out_pos.x = roundf(raw_pos.x / 4.0) * 4.0
		out_pos.z = roundf(raw_pos.z / 4.0) * 4.0
		out_pos.y = elevation(out_pos.x, out_pos.z)
	elif struct_id in ["ramp", "dino_gateframe"]:
		out_pos.x = roundf(raw_pos.x / 4.0) * 4.0
		out_pos.z = roundf(raw_pos.z / 4.0) * 4.0
		out_pos.y = elevation(out_pos.x, out_pos.z)
		for st in structures_root.get_children():
			if st is Node3D and str(st.get_meta("struct_id", "")) == "foundation":
				if Vector2(out_pos.x - st.global_position.x, out_pos.z - st.global_position.z).length() < 0.65:
					out_pos.y = st.global_position.y + 0.30
	elif struct_id == "roof":
		out_pos.x = roundf(raw_pos.x / 4.0) * 4.0
		out_pos.z = roundf(raw_pos.z / 4.0) * 4.0
		out_pos.y = elevation(out_pos.x, out_pos.z) + 3.05
		for st in structures_root.get_children():
			if st is Node3D and str(st.get_meta("struct_id", "")) == "foundation":
				if Vector2(out_pos.x - st.global_position.x, out_pos.z - st.global_position.z).length() < 0.6:
					out_pos.y = st.global_position.y + 3.08
	elif struct_id in ["wall", "window_wall", "fence", "doorway", "door"]:
		var gx := roundf(raw_pos.x / 4.0) * 4.0
		var gz := roundf(raw_pos.z / 4.0) * 4.0
		var base_y := elevation(gx, gz) + 0.25
		for st in structures_root.get_children():
			if st is Node3D and str(st.get_meta("struct_id", "")) == "foundation":
				if Vector2(gx - st.global_position.x, gz - st.global_position.z).length() < 0.6:
					base_y = st.global_position.y + 0.30
		var dir := Vector3(0, 0, -2.0).rotated(Vector3.UP, rot_y)
		out_pos = Vector3(gx + dir.x, base_y, gz + dir.z)
	else:
		out_pos.y = elevation(out_pos.x, out_pos.z)
		for st in structures_root.get_children():
			if st is Node3D and str(st.get_meta("struct_id", "")) == "foundation":
				var d2 := Vector2(out_pos.x - st.global_position.x, out_pos.z - st.global_position.z)
				if absf(d2.x) <= 2.0 and absf(d2.y) <= 2.0:
					out_pos.y = maxf(out_pos.y, st.global_position.y + 0.32)
	var basis := Basis.from_euler(Vector3(0.0, rot_y, 0.0))
	return Transform3D(basis, out_pos)

func place_structure(struct_id: String, xform: Transform3D) -> Node3D:
	var body := StaticBody3D.new()
	body.transform = xform
	body.collision_layer = 3
	body.collision_mask = 0
	body.add_to_group("structures")
	body.set_meta("struct_id", struct_id)

	var wood_mat := make_bark_mat(Color(1.05, 0.96, 0.84), Vector2(1.6, 1.6))
	var stone_mat := make_rock_mat(Color(0.88, 0.88, 0.86), 0.15, 0.55)
	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color("#2d3338")
	iron_mat.metallic = 0.72
	iron_mat.roughness = 0.34

	if struct_id == "foundation":
		body.set_meta("label", "Timber Homestead Foundation")
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get("Struct_Foundation")
		body.add_child(mi)
		var col := CollisionShape3D.new(); var shp := BoxShape3D.new(); shp.size = Vector3(4.0, 0.64, 4.0); col.shape = shp
		body.add_child(col)

	elif struct_id == "wall":
		body.set_meta("label", "Timber Homestead Wall")
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get("Struct_Wall")
		body.add_child(mi)
		var col := CollisionShape3D.new(); var shp := BoxShape3D.new(); shp.size = Vector3(4.0, 2.8, 0.24); col.shape = shp; col.position = Vector3(0, 1.4, 0)
		body.add_child(col)

	elif struct_id == "window_wall":
		body.set_meta("label", "Windowed Cabin Wall")
		var mi := MeshInstance3D.new()
		mi.mesh = prop_meshes.get("Struct_WindowWall")
		body.add_child(mi)
		var low_col := CollisionShape3D.new(); var low_shp := BoxShape3D.new(); low_shp.size = Vector3(4.0, 1.05, 0.24); low_col.shape = low_shp; low_col.position = Vector3(0, 0.525, 0)
		body.add_child(low_col)
		var top_col := CollisionShape3D.new(); var top_shp := BoxShape3D.new(); top_shp.size = Vector3(4.0, 0.65, 0.24); top_col.shape = top_shp; top_col.position = Vector3(0, 2.475, 0)
		body.add_child(top_col)
		for pier_x: float in [-1.425, 1.425]:
			var p_col := CollisionShape3D.new(); var p_shp := BoxShape3D.new(); p_shp.size = Vector3(1.15, 1.10, 0.24); p_col.shape = p_shp; p_col.position = Vector3(pier_x, 1.60, 0)
			body.add_child(p_col)

	elif struct_id == "ramp":
		body.set_meta("label", "Timber Stairs & Ramp")
		var slope_pitch := 0.6384 # ~36.6 deg: rises 3.02m over 4.07m run so players & mounts walk straight up!
		var r_mi := MeshInstance3D.new()
		r_mi.mesh = prop_meshes.get("Struct_Ramp")
		body.add_child(r_mi)
		var r_col := CollisionShape3D.new(); var r_shp := BoxShape3D.new(); r_shp.size = Vector3(3.94, 0.22, 5.12)
		r_col.shape = r_shp; r_col.position = Vector3(0, 1.31, 0.015); r_col.rotation.x = slope_pitch
		body.add_child(r_col)

	elif struct_id == "dino_gateframe":
		body.set_meta("label", "Timber Dino Gateframe [Craft & Snap a Double Dino Paddock Gate inside]")
		var gf_mi := MeshInstance3D.new()
		gf_mi.mesh = prop_meshes.get("Struct_DinoGateframe")
		body.add_child(gf_mi)
		for side_s: float in [-1.0, 1.0]:
			var tw_col := CollisionShape3D.new(); var tw_shp := BoxShape3D.new(); tw_shp.size = Vector3(0.74, 5.30, 0.66)
			tw_col.shape = tw_shp; tw_col.position = Vector3(side_s * 2.60, 2.65, 0)
			body.add_child(tw_col)
		var lg_col := CollisionShape3D.new(); var lg_shp := BoxShape3D.new(); lg_shp.size = Vector3(6.15, 0.56, 0.68)
		lg_col.shape = lg_shp; lg_col.position = Vector3(0, 5.12, 0)
		body.add_child(lg_col)

	elif struct_id == "dino_gate":
		var gf_yaw := xform.basis.get_euler().y
		body.set_meta("frame_pos", xform.origin)
		body.set_meta("frame_yaw", gf_yaw)
		body.set_meta("gate_open", false)
		body.set_meta("gate_angle_frac", 0.0)
		body.set_meta("label", "Double Dino Paddock Gate [Press E to Open — Works While Mounted!]")
		for side_i in range(2):
			var is_left := (side_i == 0)
			var s_sign := -1.0 if is_left else 1.0
			var wing := Node3D.new()
			wing.name = "LeftGateWing" if is_left else "RightGateWing"
			wing.position = Vector3(s_sign * 2.25, 0.0, 0.0)
			body.add_child(wing)
			var w_mi := MeshInstance3D.new()
			w_mi.mesh = prop_meshes.get("Struct_DinoGateLeft" if is_left else "Struct_DinoGateRight")
			wing.add_child(w_mi)

			var g_col := CollisionShape3D.new()
			g_col.name = "LeftGateCol" if is_left else "RightGateCol"
			var g_shp := BoxShape3D.new(); g_shp.size = Vector3(2.26, 4.72, 0.24)
			g_col.shape = g_shp
			body.add_child(g_col)
		_apply_dino_gate_angle(body, 0.0)

	elif struct_id == "cabin_bed":
		body.add_to_group("cabin_beds")
		body.set_meta("is_active_bed", false)
		body.set_meta("label", "Homestead Cabin Bed [Press E to Bind Respawn & Sleep to Dawn]")
		var bed_mi := MeshInstance3D.new()
		bed_mi.mesh = prop_meshes.get("Struct_CabinBed")
		body.add_child(bed_mi)
		var b_col := CollisionShape3D.new(); var b_shp := BoxShape3D.new(); b_shp.size = Vector3(1.40, 0.85, 2.28)
		b_col.shape = b_shp; b_col.position = Vector3(0, 0.42, 0)
		body.add_child(b_col)
		add_station_sign(body, "🛏 Homestead Cabin Bed\n[E] Bind Respawn & Sleep to Dawn", Vector3(0, 1.38, 0), Color("#ffdba6"))

	elif struct_id == "feeding_trough":
		body.add_to_group("feeding_troughs")
		body.set_meta("trough_food", 0)
		body.set_meta("label", "Homestead Feeding Trough (Empty) [Press E to Stock Berries or Meat]")
		var tr_mi := MeshInstance3D.new()
		tr_mi.mesh = prop_meshes.get("Struct_FeedingTrough")
		body.add_child(tr_mi)

		var heap := Node3D.new()
		heap.name = "FeedHeap"
		heap.visible = false
		body.add_child(heap)
		var feed_cols := [Color("#d93848"), Color("#913dff"), Color("#c94e38"), Color("#56ab49"), Color("#d93848")]
		for f_i in range(5):
			var fm := StandardMaterial3D.new(); fm.albedo_color = feed_cols[f_i]; fm.roughness = 0.72
			var fsp := SphereMesh.new(); fsp.radius = 0.22; fsp.height = 0.26
			var f_mi := MeshInstance3D.new(); f_mi.mesh = fsp
			f_mi.position = Vector3(-0.74 + float(f_i) * 0.37, 0.66, (0.07 if f_i % 2 == 0 else -0.07))
			f_mi.material_override = fm
			heap.add_child(f_mi)

		var t_col := CollisionShape3D.new(); var t_shp := BoxShape3D.new(); t_shp.size = Vector3(2.32, 0.90, 0.94)
		t_col.shape = t_shp; t_col.position = Vector3(0, 0.46, 0)
		body.add_child(t_col)
		add_station_sign(body, "🍖 Feeding Trough (0 / 120 Rations)\n[E] Stock Berries or Meat (Heals Tames 34m)", Vector3(0, 1.38, 0), Color("#ffb899"))

	elif struct_id == "doorway":
		body.set_meta("label", "Timber Cabin Doorway [Craft & Snap a Timber Cabin Door inside]")
		var dw_mi := MeshInstance3D.new()
		dw_mi.mesh = prop_meshes.get("Struct_Doorway")
		body.add_child(dw_mi)
		for side_x: float in [-1.375, 1.375]:
			var scol := CollisionShape3D.new(); var sshp := BoxShape3D.new(); sshp.size = Vector3(1.25, 2.8, 0.24); scol.shape = sshp; scol.position = Vector3(side_x, 1.4, 0)
			body.add_child(scol)
		var lcol := CollisionShape3D.new(); var lshp := BoxShape3D.new(); lshp.size = Vector3(1.5, 0.65, 0.26); lcol.shape = lshp; lcol.position = Vector3(0, 2.475, 0)
		body.add_child(lcol)

	elif struct_id == "door":
		# Pivot StaticBody3D at left doorway jamb (-0.73m) so swinging rotation.y moves both visuals & collider!
		var frame_yaw := xform.basis.get_euler().y
		var hinge_pos := xform.origin + xform.basis.x * (-0.73)
		body.transform = Transform3D(xform.basis, hinge_pos)
		body.set_meta("frame_pos", xform.origin)
		body.set_meta("frame_yaw", frame_yaw)
		body.set_meta("closed_yaw", frame_yaw)
		body.set_meta("door_open", false)
		body.set_meta("label", "Timber Cabin Door [Press E to Open]")
		var dr_mi := MeshInstance3D.new()
		dr_mi.mesh = prop_meshes.get("Struct_Door")
		body.add_child(dr_mi)
		var dcol := CollisionShape3D.new(); var dshp := BoxShape3D.new(); dshp.size = Vector3(1.46, 2.12, 0.13); dcol.shape = dshp; dcol.position = Vector3(0.73, 1.06, 0.0)
		body.add_child(dcol)

	elif struct_id == "roof":
		body.set_meta("label", "Timber Thatch Roof / Ceiling")
		var rmi := MeshInstance3D.new()
		rmi.mesh = prop_meshes.get("Struct_Roof")
		body.add_child(rmi)
		var col := CollisionShape3D.new(); var shp := BoxShape3D.new(); shp.size = Vector3(4.12, 0.26, 4.12); col.shape = shp
		body.add_child(col)

	elif struct_id == "storage_box":
		body.set_meta("chest_inv", {})
		body.set_meta("label", "Homestead Supply Chest (Empty) [Press E to Open Storage]")
		var cmi := MeshInstance3D.new()
		if prop_meshes.has("Prop_ExplorerChest"):
			cmi.mesh = prop_meshes["Prop_ExplorerChest"]
		else:
			var bx := BoxMesh.new(); bx.size = Vector3(1.2, 0.8, 0.75); cmi.mesh = bx; cmi.position = Vector3(0, 0.4, 0)
		body.add_child(cmi)
		var col := CollisionShape3D.new(); var shp := BoxShape3D.new(); shp.size = Vector3(1.2, 0.85, 0.80); col.shape = shp; col.position = Vector3(0, 0.42, 0)
		body.add_child(col)
		add_station_sign(body, "📦 Supply Chest\n[E] Store & Retrieve Items", Vector3(0, 1.18, 0), Color("#ffe39e"))

	elif struct_id == "fence":
		body.set_meta("label", "Dino Paddock Railing")
		var f_mi := MeshInstance3D.new()
		f_mi.mesh = prop_meshes.get("Struct_Fence")
		body.add_child(f_mi)
		var col := CollisionShape3D.new(); var shp := BoxShape3D.new(); shp.size = Vector3(4.0, 1.35, 0.22); col.shape = shp; col.position = Vector3(0, 0.67, 0)
		body.add_child(col)

	elif struct_id == "standing_torch":
		body.add_to_group("standing_torches")
		body.set_meta("torch_lit", true)
		body.set_meta("label", "Standing Torch (Lit) [Press E to Extinguish]")
		var st_mi := MeshInstance3D.new()
		st_mi.mesh = prop_meshes.get("Struct_StandingTorch")
		body.add_child(st_mi)

		var flame_root := Node3D.new()
		flame_root.name = "FlameVisual"
		body.add_child(flame_root)

		var outer_fl_mat := StandardMaterial3D.new()
		outer_fl_mat.albedo_color = Color(1.0, 0.48, 0.10, 0.88)
		outer_fl_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		outer_fl_mat.emission_enabled = true; outer_fl_mat.emission = Color("#ff6a14"); outer_fl_mat.emission_energy_multiplier = 3.0
		var fl_cone := CylinderMesh.new(); fl_cone.top_radius = 0.012; fl_cone.bottom_radius = 0.145; fl_cone.height = 0.44
		var fl_mi := MeshInstance3D.new(); fl_mi.mesh = fl_cone; fl_mi.position = Vector3(0, 1.74, 0); fl_mi.material_override = outer_fl_mat
		fl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame_root.add_child(fl_mi)

		var core_fl_mat := StandardMaterial3D.new()
		core_fl_mat.albedo_color = Color("#fff099")
		core_fl_mat.emission_enabled = true; core_fl_mat.emission = Color("#ffd54f"); core_fl_mat.emission_energy_multiplier = 3.6
		var core_sp := SphereMesh.new(); core_sp.radius = 0.075; core_sp.height = 0.22
		var cr_mi := MeshInstance3D.new(); cr_mi.mesh = core_sp; cr_mi.position = Vector3(0, 1.66, 0); cr_mi.material_override = core_fl_mat
		cr_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame_root.add_child(cr_mi)

		var t_light := OmniLight3D.new()
		t_light.name = "TorchLight"
		t_light.light_color = Color("#ffa142")
		t_light.light_energy = 1.85
		t_light.omni_range = 16.0
		t_light.distance_fade_enabled = true
		t_light.distance_fade_begin = 50.0
		t_light.distance_fade_length = 14.0
		t_light.position = Vector3(0, 1.78, 0)
		body.add_child(t_light)

		var col := CollisionShape3D.new(); var shp := CylinderShape3D.new(); shp.radius = 0.24; shp.height = 1.68; col.shape = shp; col.position = Vector3(0, 0.84, 0)
		body.add_child(col)

	elif struct_id == "campfire":
		body.set_meta("label", "Campfire [Press E to Roast Raw Meat -> Cooked Meat]")
		var cf_mi := MeshInstance3D.new()
		cf_mi.mesh = prop_meshes.get("Struct_Campfire")
		body.add_child(cf_mi)

		var flame_mat := StandardMaterial3D.new()
		flame_mat.albedo_color = Color(1.0, 0.54, 0.14, 0.88); flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		flame_mat.emission_enabled = true; flame_mat.emission = Color("#ff6a14"); flame_mat.emission_energy_multiplier = 2.6
		var cone := CylinderMesh.new(); cone.top_radius = 0.02; cone.bottom_radius = 0.24; cone.height = 0.56
		var fmi := MeshInstance3D.new(); fmi.mesh = cone; fmi.position = Vector3(0, 0.42, 0); fmi.material_override = flame_mat
		fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(fmi)

		var light := OmniLight3D.new()
		light.light_color = Color("#ff9638"); light.light_energy = 1.45; light.omni_range = 9.0; light.position = Vector3(0, 0.75, 0)
		body.add_child(light)

		var col := CollisionShape3D.new(); var shp := CylinderShape3D.new(); shp.radius = 0.68; shp.height = 0.75; col.shape = shp; col.position = Vector3(0, 0.37, 0)
		body.add_child(col)
		add_station_sign(body, "🔥 Campfire\n[E] Cook Raw Meat", Vector3(0, 1.25, 0), Color("#ffc784"))

	elif struct_id == "hatchery_nest":
		body.set_meta("label", "Hatchery Nest [Press E to Breed Nearby Tamed Male + Female Pair]")
		var nmi := MeshInstance3D.new()
		nmi.mesh = prop_meshes.get("Struct_HatcheryNest")
		body.add_child(nmi)

		var col := CollisionShape3D.new(); var shp := CylinderShape3D.new(); shp.radius = 1.05; shp.height = 0.55; col.shape = shp; col.position = Vector3(0, 0.27, 0)
		body.add_child(col)
		add_station_sign(body, "🥚 Hatchery Nest (Tier 1)\n[E] Breed Nearby Tamed Pair", Vector3(0, 1.35, 0), Color("#ffe89e"))

	elif struct_id == "forge":
		body.set_meta("label", "Refining Forge [Press E to Smelt 2x Raw Metal Ore + 1x Wood -> Metal Ingot]")
		var fg_mi := MeshInstance3D.new()
		fg_mi.mesh = prop_meshes.get("Struct_Forge")
		body.add_child(fg_mi)

		var fg_light := OmniLight3D.new()
		fg_light.light_color = Color("#ff7626"); fg_light.light_energy = 1.25; fg_light.omni_range = 7.5; fg_light.position = Vector3(0, 0.62, 1.05)
		fg_light.distance_fade_enabled = true; fg_light.distance_fade_begin = 48.0
		body.add_child(fg_light)

		var col := CollisionShape3D.new(); var shp := CylinderShape3D.new(); shp.radius = 1.04; shp.height = 2.65; col.shape = shp; col.position = Vector3(0, 1.32, 0)
		body.add_child(col)
		add_station_sign(body, "⚒ Refining Forge (Tier 2)\n[E] Smelt Metal Ingots", Vector3(0, 2.92, 0), Color("#ffb278"))

	elif struct_id == "gene_crucible":
		body.set_meta("label", "TIER-3 GENE CRUCIBLE [Press E to Open Selective Gene Editor & Mutagen Lab!]")
		var gc_mi := MeshInstance3D.new()
		gc_mi.mesh = prop_meshes.get("Struct_GeneCrucible")
		body.add_child(gc_mi)

		var light := OmniLight3D.new()
		light.light_color = Color("#24e0f5"); light.light_energy = 2.1; light.omni_range = 12.0; light.position = Vector3(0, 1.6, 0)
		body.add_child(light)

		var col := CollisionShape3D.new(); var shp := CylinderShape3D.new(); shp.radius = 1.48; shp.height = 2.75; col.shape = shp; col.position = Vector3(0, 1.37, 0)
		body.add_child(col)
		add_station_sign(body, "🧬 GENE CRUCIBLE (Tier 3)\n[E] Selective Gene Editor & Mutagen Lab", Vector3(0, 3.15, 0), Color("#6ef7ff"))

	structures_root.add_child(body)
	if struct_id == "cabin_bed" and not is_instance_valid(active_bed_node):
		set_active_cabin_bed(body, true)
	return body

func add_station_sign(parent_node: Node3D, txt: String, pos: Vector3, col: Color) -> void:
	var lbl := Label3D.new()
	lbl.name = "StationSign"
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.pixel_size = 0.0065
	lbl.font_size = 24
	lbl.outline_size = 8
	lbl.text = txt
	lbl.modulate = col
	lbl.position = pos
	parent_node.add_child(lbl)

func interact_structure(struct_node: Node3D) -> bool:
	if not is_instance_valid(struct_node):
		return false
	var sid: String = str(struct_node.get_meta("struct_id", ""))

	if sid == "explorer_chest":
		var relic_id := str(struct_node.get_meta("relic_id", "site"))
		var title := str(struct_node.get_meta("relic_title", "Explorer Field Note"))
		var lore := str(struct_node.get_meta("relic_lore", ""))
		if bool(struct_node.get_meta("opened", false)):
			explorer_note_discovered.emit(title, lore, discovered_relics.size(), TOTAL_RELIC_SITES)
			return true
		struct_node.set_meta("opened", true)
		struct_node.set_meta("label", "%s (Recovered — Press E to Re-read Field Note)" % title)
		discovered_relics[relic_id] = true
		var sign_lbl := struct_node.get_node_or_null("StationSign") as Label3D
		if sign_lbl:
			sign_lbl.text = "✓ %s\n[E] Re-read Note" % title
			sign_lbl.modulate = Color("#98f5b8")
		var loot: Dictionary = struct_node.get_meta("relic_loot", {})
		for item_k: String in loot.keys():
			GameState.add_item(item_k, int(loot[item_k]))
		GameState.grant_xp(110.0)
		explorer_note_discovered.emit(title, lore, discovered_relics.size(), TOTAL_RELIC_SITES)
		return true

	elif sid == "campfire":
		var raw_cnt := mini(5, GameState.count_item("raw_meat"))
		if raw_cnt <= 0:
			GameState.toast_requested.emit("Campfire: Need Raw Meat in inventory to roast!")
			return false
		GameState.remove_item("raw_meat", raw_cnt)
		GameState.add_item("cooked_meat", raw_cnt)
		GameState.grant_xp(6.0 * float(raw_cnt))
		return true

	elif sid == "forge":
		var max_batches := mini(5, mini(GameState.count_item("metal_ore") / 2, GameState.count_item("wood")))
		if max_batches <= 0:
			GameState.toast_requested.emit("Refining Forge: Need 2x Raw Metal Ore + 1x Wood to smelt Metal Ingots!")
			return false
		GameState.remove_item("metal_ore", max_batches * 2)
		GameState.remove_item("wood", max_batches)
		GameState.add_item("metal_ingot", max_batches)
		GameState.grant_xp(18.0 * float(max_batches))
		return true

	elif sid == "hatchery_nest":
		if GameState.count_item("wild_chimera_egg") > 0:
			GameState.remove_item("wild_chimera_egg", 1)
			var stolen_dna := GameState.pop_stolen_egg()
			spawn_incubating_egg(stolen_dna, struct_node.global_position + Vector3(0, 0.35, 0), 16.0)
			GameState.toast_requested.emit("Placed Stolen %s Egg (Lv %d ★Mut×%d) into Hatchery Nest! Incubating (16s — or press E on Egg to flash-hatch)!" % [
				str(stolen_dna.get("nickname", "Mutated Dino")), int(stolen_dna.get("level", 12)), int(stolen_dna.get("mutation_count", 1))
			])
			return true
		var pair := find_nearby_breeding_pair(struct_node.global_position, 32.0)
		if pair.is_empty():
			GameState.toast_requested.emit("Hatchery Nest: Bring a tamed Male (♂) & Female (♀) of the same species within 30m!")
			return false
		var sire: CreatureActor = pair["sire"]
		var dam: CreatureActor = pair["dam"]
		var child_dna := Genome.breed_offspring(sire.dna, dam.dna, rng)
		spawn_incubating_egg(child_dna, struct_node.global_position + Vector3(0, 0.35, 0), 22.0)
		GameState.toast_requested.emit("Fertilized %s Egg laid! Incubating (22s — or press E on Egg to warm-hatch)!" % str(child_dna["nickname"]))
		return true

	elif sid == "gene_crucible":
		gene_crucible_requested.emit(struct_node)
		return true

	elif sid == "door":
		toggle_door(struct_node, false)
		return true

	elif sid == "dino_gate":
		toggle_dino_gate(struct_node, false)
		return true

	elif sid == "cabin_bed":
		return interact_cabin_bed(struct_node)

	elif sid == "feeding_trough":
		return stock_feeding_trough(struct_node)

	elif sid == "standing_torch":
		var now_lit := not bool(struct_node.get_meta("torch_lit", true))
		set_standing_torch_lit(struct_node, now_lit)
		return true

	elif sid == "storage_box":
		if not struct_node.has_meta("chest_inv"):
			struct_node.set_meta("chest_inv", {})
		storage_box_opened.emit(struct_node)
		return true

	return false

func toggle_door(door_node: Node3D, instant := false) -> void:
	if not is_instance_valid(door_node):
		return
	var now_open := not bool(door_node.get_meta("door_open", false))
	door_node.set_meta("door_open", now_open)
	door_node.set_meta("label", "Timber Cabin Door [Press E to Close]" if now_open else "Timber Cabin Door [Press E to Open]")
	var closed_yaw := float(door_node.get_meta("closed_yaw", door_node.rotation.y))
	var target_yaw := closed_yaw + (deg_to_rad(95.0) if now_open else 0.0)
	if door_node.has_meta("door_tween"):
		var prev_tw = door_node.get_meta("door_tween")
		if prev_tw is Tween and (prev_tw as Tween).is_valid():
			(prev_tw as Tween).kill()
	if instant:
		door_node.rotation.y = target_yaw
	else:
		var tw := door_node.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(door_node, "rotation:y", target_yaw, 0.22)
		door_node.set_meta("door_tween", tw)

func _apply_dino_gate_angle(gate_node: Node3D, open_frac: float) -> void:
	if not is_instance_valid(gate_node):
		return
	gate_node.set_meta("gate_angle_frac", open_frac)
	var ang := open_frac * deg_to_rad(95.0)
	var lw := gate_node.get_node_or_null("LeftGateWing") as Node3D
	var rw := gate_node.get_node_or_null("RightGateWing") as Node3D
	if lw:
		lw.rotation.y = ang
	if rw:
		rw.rotation.y = -ang
	var lcol := gate_node.get_node_or_null("LeftGateCol") as CollisionShape3D
	var rcol := gate_node.get_node_or_null("RightGateCol") as CollisionShape3D
	if lcol:
		var lb := Basis(Vector3.UP, ang)
		lcol.transform = Transform3D(lb, Vector3(-2.25, 0.0, 0.0) + lb * Vector3(1.125, 2.38, 0.0))
	if rcol:
		var rb := Basis(Vector3.UP, -ang)
		rcol.transform = Transform3D(rb, Vector3(2.25, 0.0, 0.0) + rb * Vector3(-1.125, 2.38, 0.0))

func toggle_dino_gate(gate_node: Node3D, instant := false) -> void:
	if not is_instance_valid(gate_node):
		return
	var now_open := not bool(gate_node.get_meta("gate_open", false))
	gate_node.set_meta("gate_open", now_open)
	gate_node.set_meta("label", "Double Dino Paddock Gate [Press E to Close — Works While Mounted!]" if now_open else "Double Dino Paddock Gate [Press E to Open — Works While Mounted!]")
	var target_frac := 1.0 if now_open else 0.0
	if gate_node.has_meta("gate_tween"):
		var prev_tw = gate_node.get_meta("gate_tween")
		if prev_tw is Tween and (prev_tw as Tween).is_valid():
			(prev_tw as Tween).kill()
	if not instant:
		SoundFX.play_3d("wood_chop", gate_node.global_position + Vector3(0, 2.0, 0), -4.5, 0.72 if now_open else 0.62, 34.0)
	if instant:
		_apply_dino_gate_angle(gate_node, target_frac)
	else:
		var start_frac := float(gate_node.get_meta("gate_angle_frac", 0.0 if now_open else 1.0))
		var tw := gate_node.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float) -> void: _apply_dino_gate_angle(gate_node, v), start_frac, target_frac, 0.30)
		gate_node.set_meta("gate_tween", tw)

func set_active_cabin_bed(bed_node: Node3D, silent := false) -> void:
	if not is_instance_valid(bed_node):
		return
	active_bed_node = bed_node
	for b in get_tree().get_nodes_in_group("cabin_beds"):
		if not (b is Node3D):
			continue
		var bn := b as Node3D
		var is_act := (bn == bed_node)
		bn.set_meta("is_active_bed", is_act)
		bn.set_meta("label", ("Homestead Cabin Bed (★ Active Respawn) [Press E to Rest / Sleep to Dawn]" if is_act else "Homestead Cabin Bed [Press E to Bind Respawn & Sleep to Dawn]"))
		var sign_lbl := bn.get_node_or_null("StationSign") as Label3D
		if sign_lbl:
			sign_lbl.text = ("🛏 Cabin Bed (★ Active Respawn)\n[E] Rest & Sleep to Dawn" if is_act else "🛏 Homestead Cabin Bed\n[E] Bind Respawn & Sleep to Dawn")
			sign_lbl.modulate = Color("#98f7b2") if is_act else Color("#ffdba6")
	if not silent:
		SoundFX.play_2d("ui_click", -3.0, 1.12)

func interact_cabin_bed(bed_node: Node3D) -> bool:
	if not is_instance_valid(bed_node):
		return false
	set_active_cabin_bed(bed_node, false)
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if is_instance_valid(pl):
		if "max_health" in pl and "health" in pl:
			pl.set("health", float(pl.get("max_health")))
		if "max_stamina" in pl and "stamina" in pl:
			pl.set("stamina", float(pl.get("max_stamina")))
	# Sleep through dusk/night (time_of_day >= 0.48 or < 0.10) straight to golden morning dawn (0.16)!
	if time_of_day >= 0.48 or time_of_day < 0.10:
		time_of_day = 0.16
		sky_tick_accum = 1.0
		SoundFX.play_2d("tame_chime", -4.5, 1.05)
		GameState.toast_requested.emit("🛏 Homestead Respawn Bound! Slept peacefully through the night until morning dawn (HP & Stamina restored)!")
	else:
		GameState.toast_requested.emit("🛏 Homestead Respawn Point Bound & Rested (HP & Stamina restored)! Return at dusk/night to sleep to dawn.")
	return true

func get_active_respawn_position() -> Dictionary:
	if not is_instance_valid(active_bed_node) or not active_bed_node.is_inside_tree():
		active_bed_node = null
		for b in get_tree().get_nodes_in_group("cabin_beds"):
			if b is Node3D and (b as Node3D).is_inside_tree():
				set_active_cabin_bed(b as Node3D, true)
				break
	if is_instance_valid(active_bed_node) and active_bed_node.is_inside_tree():
		var bp := active_bed_node.global_position
		return {
			"has_bed": true,
			"pos": bp + Vector3(0.0, 0.92, 0.0),
			"bed": active_bed_node,
		}
	return {
		"has_bed": false,
		"pos": Vector3(0.0, elevation(0.0, 26.0) + 1.8, 26.0),
		"bed": null,
	}

func update_feeding_trough_sign(trough_node: Node3D) -> void:
	if not is_instance_valid(trough_node):
		return
	var rations := int(trough_node.get_meta("trough_food", 0))
	var heap := trough_node.get_node_or_null("FeedHeap") as Node3D
	if heap:
		heap.visible = (rations > 0)
	var status := "Empty" if rations <= 0 else "%d / 120 Rations" % rations
	trough_node.set_meta("label", "Homestead Feeding Trough (%s) [Press E to Stock Berries or Meat]" % status)
	var sign_lbl := trough_node.get_node_or_null("StationSign") as Label3D
	if sign_lbl:
		sign_lbl.text = "🍖 Feeding Trough (%s)\n[E] Stock Food (Heals Tames & 2.2x Baby Growth 34m)" % status
		sign_lbl.modulate = Color("#98f7b2") if rations > 0 else Color("#ffb899")

func stock_feeding_trough(trough_node: Node3D) -> bool:
	if not is_instance_valid(trough_node):
		return false
	var cur := int(trough_node.get_meta("trough_food", 0))
	var room := 120 - cur
	if room <= 0:
		GameState.toast_requested.emit("Feeding Trough is already fully stocked (120 / 120 Rations)!")
		return false
	var added := 0
	var candidates := [
		{"id": "berries", "val": 1, "max_take": 25},
		{"id": "raw_meat", "val": 1, "max_take": 20},
		{"id": "sweet_berries", "val": 2, "max_take": 15},
		{"id": "cooked_meat", "val": 2, "max_take": 12},
	]
	for cand: Dictionary in candidates:
		if added >= room:
			break
		var cid := str(cand["id"])
		var val := int(cand["val"])
		var avail := GameState.count_item(cid)
		if avail <= 0:
			continue
		var need_units := maxi(1, (room - added) / val)
		var take := mini(avail, mini(int(cand["max_take"]), need_units))
		if take > 0 and GameState.remove_item(cid, take):
			added += take * val
	if added <= 0:
		GameState.toast_requested.emit("Feeding Trough: Need Berries or Meat in inventory to stock rations!")
		return false
	trough_node.set_meta("trough_food", mini(120, cur + added))
	update_feeding_trough_sign(trough_node)
	SoundFX.play_2d("pickup", -3.5, 1.05)
	GameState.toast_requested.emit("Stocked Feeding Trough (+%d Rations -> %d / 120)!" % [added, int(trough_node.get_meta("trough_food", 0))])
	return true

func _tick_feeding_troughs(delta: float) -> void:
	_trough_accum += delta
	if _trough_accum < 3.0:
		return
	_trough_accum = 0.0
	var troughs := get_tree().get_nodes_in_group("feeding_troughs")
	if troughs.is_empty():
		return
	var dinos := get_tree().get_nodes_in_group("creatures")
	for tr in troughs:
		if not (tr is Node3D) or not is_instance_valid(tr):
			continue
		var tn := tr as Node3D
		var rations := int(tn.get_meta("trough_food", 0))
		if rations <= 0:
			continue
		var consumed := 0
		for dn in dinos:
			if rations - consumed <= 0:
				break
			if not (dn is CreatureActor):
				continue
			var c := dn as CreatureActor
			if not c.is_tamed or c.is_dead:
				continue
			if c.global_position.distance_to(tn.global_position) > 34.0:
				continue
			var used_for_dino := false
			if c.health < c.max_hp - 0.5:
				c.health = minf(c.max_hp, c.health + 18.0)
				c.update_nameplate_text()
				used_for_dino = true
			if c.is_juvenile:
				c.trough_growth_boost_timer = 4.5
				used_for_dino = true
			if used_for_dino:
				consumed += 1
		if consumed > 0:
			tn.set_meta("trough_food", maxi(0, rations - consumed))
			update_feeding_trough_sign(tn)

func update_storage_box_sign(chest_node: Node3D) -> void:
	if not is_instance_valid(chest_node):
		return
	var cinv: Dictionary = chest_node.get_meta("chest_inv", {})
	var stacks := 0
	var total_items := 0
	for k in cinv.keys():
		var c := int(cinv[k])
		if c > 0:
			stacks += 1
			total_items += c
	var summary := "Empty" if stacks == 0 else "%d Stacks (%d Items)" % [stacks, total_items]
	chest_node.set_meta("label", "Homestead Supply Chest (%s) [Press E to Open Storage]" % summary)
	var sign_lbl := chest_node.get_node_or_null("StationSign") as Label3D
	if sign_lbl:
		sign_lbl.text = "📦 Supply Chest (%s)\n[E] Store & Retrieve" % summary

func set_standing_torch_lit(torch_node: Node3D, lit: bool) -> void:
	if not is_instance_valid(torch_node):
		return
	torch_node.set_meta("torch_lit", lit)
	torch_node.set_meta("label", "Standing Torch (Lit) [Press E to Extinguish]" if lit else "Standing Torch (Extinguished) [Press E to Light]")
	var fl := torch_node.get_node_or_null("FlameVisual") as Node3D
	if fl:
		fl.visible = lit
	var tl := torch_node.get_node_or_null("TorchLight") as OmniLight3D
	if tl:
		tl.visible = lit

func demolish_structure(struct_node: Node3D) -> bool:
	if not is_instance_valid(struct_node) or not struct_node.is_in_group("structures"):
		return false
	var sid := str(struct_node.get_meta("struct_id", ""))
	if sid.is_empty() or sid == "explorer_chest":
		return false

	# If demolishing a Cabin Doorway that holds a snapped Cabin Door, demolish & refund the Door too!
	if sid == "doorway":
		var frame_p := struct_node.global_position
		var attached_doors: Array[Node3D] = []
		for other in structures_root.get_children():
			if other is Node3D and other != struct_node and str(other.get_meta("struct_id", "")) == "door":
				var fp: Vector3 = other.get_meta("frame_pos", (other as Node3D).global_position)
				if fp.distance_to(frame_p) < 0.55:
					attached_doors.append(other as Node3D)
		for d_node: Node3D in attached_doors:
			demolish_structure(d_node)
	elif sid == "dino_gateframe":
		var gf_p := struct_node.global_position
		var attached_gates: Array[Node3D] = []
		for other in structures_root.get_children():
			if other is Node3D and other != struct_node and str(other.get_meta("struct_id", "")) == "dino_gate":
				var gfp: Vector3 = other.get_meta("frame_pos", (other as Node3D).global_position)
				if gfp.distance_to(gf_p) < 0.75:
					attached_gates.append(other as Node3D)
		for g_node: Node3D in attached_gates:
			demolish_structure(g_node)

	# Return all crafting materials for this structure unit
	var refund := GameState.get_structure_refund(sid)
	var parts: Array[String] = []
	for req_id: String in refund.keys():
		var amt := int(refund[req_id])
		if amt > 0:
			GameState.add_item(req_id, amt, true)
			var short_nm := str(GameState.ITEM_INFO.get(req_id, {}).get("short", req_id))
			parts.append("+%d %s" % [amt, short_nm])

	# If demolishing a Supply Chest, recover any stored items inside so nothing is lost!
	var recovered_items := 0
	if sid == "storage_box" and struct_node.has_meta("chest_inv"):
		var cinv: Dictionary = struct_node.get_meta("chest_inv", {})
		for ck in cinv.keys():
			var c_amt := int(cinv[ck])
			if c_amt > 0:
				GameState.add_item(str(ck), c_amt, true)
				recovered_items += c_amt

	var s_name := str(GameState.ITEM_INFO.get(sid, {}).get("name", sid))
	var parent_n := struct_node.get_parent()
	if parent_n:
		parent_n.remove_child(struct_node)
	if struct_node == active_bed_node:
		active_bed_node = null
		for b in get_tree().get_nodes_in_group("cabin_beds"):
			if b is Node3D and b != struct_node and (b as Node3D).is_inside_tree():
				set_active_cabin_bed(b as Node3D, true)
				break
	struct_node.queue_free()

	var extra_chest := (" + %d Stored Chest Items" % recovered_items) if recovered_items > 0 else ""
	var refund_txt := (", ".join(parts) + extra_chest) if not parts.is_empty() else "Cleared"
	GameState.toast_requested.emit("Demolished %s  (Refunded: %s)" % [s_name, refund_txt])
	return true

func find_nearby_breeding_pair(origin: Vector3, radius: float) -> Dictionary:
	var males := {}
	var females := {}
	for node in get_tree().get_nodes_in_group("creatures"):
		if not (node is CreatureActor): continue
		var c := node as CreatureActor
		if not c.is_tamed or c.is_dead or c.is_unconscious or c.is_juvenile: continue
		if c.global_position.distance_to(origin) > radius: continue
		if str(c.dna.get("sex", "M")) == "M":
			males[c.species_id] = c
		else:
			females[c.species_id] = c
	for sp_id: String in males.keys():
		if females.has(sp_id):
			return {"sire": males[sp_id], "dam": females[sp_id]}
	return {}

# ==============================================================================
# 3D EGG INCUBATION & MUTATED JUVENILE HATCHING
# ==============================================================================
func spawn_incubating_egg(offspring_dna: Dictionary, pos: Vector3, duration := 18.0) -> Node3D:
	var egg_body := StaticBody3D.new()
	egg_body.position = pos
	egg_body.collision_layer = 2
	egg_body.collision_mask = 0
	egg_body.add_to_group("eggs")
	egg_body.set_meta("dna", offspring_dna)
	egg_body.set_meta("timer", duration)

	var coat: Dictionary = offspring_dna.get("coat", {})
	var emat := StandardMaterial3D.new()
	emat.albedo_color = (coat.get("primary", Color("#e3dec8")) as Color).lightened(0.25)
	emat.roughness = 0.35
	if int(offspring_dna.get("mutation_count", 0)) > 0:
		emat.emission_enabled = true
		emat.emission = coat.get("biolum_col", Color("#24e0f5"))
		emat.emission_energy_multiplier = 1.15

	var sp := SphereMesh.new(); sp.radius = 0.32; sp.height = 0.82
	var mi := MeshInstance3D.new(); mi.mesh = sp; mi.position = Vector3(0, 0.38, 0); mi.material_override = emat
	egg_body.add_child(mi)

	var col := CollisionShape3D.new(); var shp := SphereShape3D.new(); shp.radius = 0.45; col.shape = shp; col.position = Vector3(0, 0.38, 0)
	egg_body.add_child(col)

	var lbl := Label3D.new()
	lbl.name = "EggLabel"
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.pixel_size = 0.0065
	lbl.font_size = 24
	lbl.outline_size = 8
	lbl.modulate = Color("#87f7ff")
	lbl.position = Vector3(0, 1.05, 0)
	egg_body.add_child(lbl)

	eggs_root.add_child(egg_body)
	return egg_body

# ==============================================================================
# SURVIVAL MODE LOST EXPEDITION DEATH-PACK BEACONS
# ==============================================================================
func spawn_death_pack(pos: Vector3, items: Dictionary) -> Node3D:
	var clean_items := {}
	var tot_cnt := 0
	for k in items.keys():
		var c := int(items[k])
		if c > 0:
			clean_items[str(k)] = c
			tot_cnt += c
	if clean_items.is_empty():
		return null

	var pack := StaticBody3D.new()
	var py := maxf(WATER_Y + 0.15, elevation(pos.x, pos.z))
	pack.position = Vector3(pos.x, maxf(py, pos.y - 0.5), pos.z)
	pack.collision_layer = 2
	pack.collision_mask = 0
	pack.add_to_group("death_packs")
	pack.set_meta("pack_inv", clean_items)
	pack.set_meta("label", "Lost Expedition Supply Pack (%d Items) [Press E to Recover All Gear!]" % tot_cnt)

	var cmi := MeshInstance3D.new()
	if prop_meshes.has("Prop_ExplorerChest"):
		cmi.mesh = prop_meshes["Prop_ExplorerChest"]
		cmi.scale = Vector3.ONE * 0.88
	else:
		var bm := BoxMesh.new(); bm.size = Vector3(0.95, 0.65, 0.65); cmi.mesh = bm; cmi.position = Vector3(0, 0.32, 0)
	pack.add_child(cmi)

	# Glowing skyward beacon beam so players can spot their pack through foliage & dusk!
	var beam_mat := StandardMaterial3D.new()
	beam_mat.albedo_color = Color(1.0, 0.86, 0.34, 0.34)
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var beam_cyl := CylinderMesh.new(); beam_cyl.top_radius = 0.08; beam_cyl.bottom_radius = 0.28; beam_cyl.height = 16.0
	var beam_mi := MeshInstance3D.new(); beam_mi.mesh = beam_cyl; beam_mi.position = Vector3(0, 8.2, 0); beam_mi.material_override = beam_mat
	beam_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pack.add_child(beam_mi)

	var p_light := OmniLight3D.new()
	p_light.light_color = Color("#ffd95c"); p_light.light_energy = 1.9; p_light.omni_range = 12.0; p_light.position = Vector3(0, 1.2, 0)
	p_light.distance_fade_enabled = true; p_light.distance_fade_begin = 72.0
	pack.add_child(p_light)

	var col := CollisionShape3D.new(); var shp := BoxShape3D.new(); shp.size = Vector3(1.15, 0.95, 0.85); col.shape = shp; col.position = Vector3(0, 0.48, 0)
	pack.add_child(col)
	add_station_sign(pack, "🎒 Lost Expedition Pack (%d Items)\n[E] Recover All Gear" % tot_cnt, Vector3(0, 1.42, 0), Color("#ffe47a"))
	death_packs_root.add_child(pack)
	return pack

func recover_death_pack(pack_node: Node3D) -> int:
	if not is_instance_valid(pack_node) or not pack_node.is_in_group("death_packs"):
		return 0
	var pinv: Dictionary = pack_node.get_meta("pack_inv", {})
	var recovered := 0
	for k in pinv.keys():
		var cnt := int(pinv[k])
		if cnt > 0:
			GameState.add_item(str(k), cnt, true)
			recovered += cnt
	SoundFX.play_2d("tame_chime", -3.0, 1.12)
	var par := pack_node.get_parent()
	if par:
		par.remove_child(pack_node)
	pack_node.queue_free()
	GameState.toast_requested.emit("🎒 Recovered Lost Expedition Pack (%d items restored)!" % recovered)
	return recovered

func update_incubating_eggs(delta: float) -> void:
	for egg in eggs_root.get_children():
		if not (egg is Node3D) or not is_instance_valid(egg): continue
		var rem: float = float(egg.get_meta("timer", 0.0)) - delta
		egg.set_meta("timer", rem)
		var dna: Dictionary = egg.get_meta("dna", {})
		var lbl := egg.get_node_or_null("EggLabel") as Label3D
		if lbl:
			lbl.text = "🥚 Incubating %s (%.0fs)\n%s\n[Press E to Thermal Flash-Hatch]" % [
				str(dna.get("nickname", "Egg")), maxf(0.0, rem), str(dna.get("mutation_log", ""))
			]
		if rem <= 0.0:
			hatch_egg(egg)

func hatch_egg(egg: Node3D) -> CreatureActor:
	if not is_instance_valid(egg): return null
	var dna: Dictionary = egg.get_meta("dna", {})
	var spawn_pos := egg.global_position + Vector3(1.6, 0.1, 1.6)
	egg.queue_free()
	var baby := spawn_creature(dna, spawn_pos, true, true)
	GameState.grant_xp(55.0)
	GameState.toast_requested.emit("EGG HATCHED! %s (%s) — Press E on Juvenile to Imprint!" % [
		str(dna.get("nickname", "Juvenile")), str(dna.get("mutation_log", "Clean Lineage"))
	])
	return baby
