extends RefCounted
class_name Genome

const SPECIES_DEFS := {
	"raptor": {
		"name": "Utahraptor",
		"diet": "carnivore",
		"tame_food": "raw_meat",
		"prime_food": "prime_meat",
		"saddle_item": "raptor_saddle",
		"base_hp": 220.0,
		"base_stamina": 160.0,
		"base_melee": 26.0,
		"base_torpor": 160.0,
		"walk_speed": 4.8,
		"sprint_speed": 10.6,
		"palettes": [
			[Color("#3b5234"), Color("#8c8266"), Color("#1a2418")],
			[Color("#5c4430"), Color("#a39074"), Color("#291c13")],
			[Color("#344a52"), Color("#8d9996"), Color("#172429")],
			[Color("#4e5436"), Color("#9c9575"), Color("#222615")],
		]
	},
	"ceratops": {
		"name": "Pachyrhinos",
		"diet": "herbivore",
		"tame_food": "berries",
		"prime_food": "sweet_berries",
		"saddle_item": "ceratops_saddle",
		"base_hp": 460.0,
		"base_stamina": 150.0,
		"base_melee": 34.0,
		"base_torpor": 260.0,
		"walk_speed": 3.5,
		"sprint_speed": 7.8,
		"palettes": [
			[Color("#5e4b38"), Color("#9e8d76"), Color("#33271d")],
			[Color("#4d5742"), Color("#96947c"), Color("#272e21")],
			[Color("#694638"), Color("#ab8b76"), Color("#382119")],
			[Color("#4b4f54"), Color("#91928e"), Color("#25282c")],
		]
	},
	"rex": {
		"name": "Tyrannus Rex",
		"diet": "carnivore",
		"tame_food": "raw_meat",
		"prime_food": "prime_meat",
		"saddle_item": "rex_saddle",
		"base_hp": 980.0,
		"base_stamina": 210.0,
		"base_melee": 68.0,
		"base_torpor": 540.0,
		"walk_speed": 4.4,
		"sprint_speed": 9.4,
		"palettes": [
			[Color("#38322e"), Color("#7d7366"), Color("#1a1614")],
			[Color("#4a332b"), Color("#8a7464"), Color("#211410")],
			[Color("#2f3b34"), Color("#788071"), Color("#161d18")],
		]
	},
	"stego": {
		"name": "Stegosaurus",
		"diet": "herbivore",
		"tame_food": "berries",
		"prime_food": "sweet_berries",
		"saddle_item": "stego_saddle",
		"base_hp": 580.0,
		"base_stamina": 165.0,
		"base_melee": 40.0,
		"base_torpor": 320.0,
		"walk_speed": 3.3,
		"sprint_speed": 7.2,
		"palettes": [
			[Color("#4a593a"), Color("#999476"), Color("#8c4428")],
			[Color("#5e4c36"), Color("#a69578"), Color("#2c3824")],
			[Color("#3e4f4c"), Color("#8e998c"), Color("#9e552c")],
		]
	},
	"pteranodon": {
		"name": "Pteranodon",
		"diet": "carnivore",
		"tame_food": "raw_meat",
		"prime_food": "prime_meat",
		"saddle_item": "ptera_saddle",
		"base_hp": 195.0,
		"base_stamina": 230.0,
		"base_melee": 24.0,
		"base_torpor": 135.0,
		"walk_speed": 3.6,
		"sprint_speed": 8.4,
		"fly_speed": 11.2,
		"fly_sprint": 18.4,
		"palettes": [
			[Color("#2f545c"), Color("#9ab0ad"), Color("#c4452f")],
			[Color("#4d4238"), Color("#a69883"), Color("#276570")],
			[Color("#3b4a39"), Color("#98a18a"), Color("#b86b28")],
		]
	},
	"ankylo": {
		"name": "Ankylosaurus",
		"diet": "herbivore",
		"tame_food": "berries",
		"prime_food": "sweet_berries",
		"saddle_item": "ankylo_saddle",
		"base_hp": 650.0,
		"base_stamina": 155.0,
		"base_melee": 44.0,
		"base_torpor": 340.0,
		"walk_speed": 2.9,
		"sprint_speed": 6.5,
		"palettes": [
			[Color("#47423d"), Color("#8c8375"), Color("#9e5a2b")],
			[Color("#3b3e42"), Color("#7f8285"), Color("#222528")],
			[Color("#574636"), Color("#998873"), Color("#33281e")],
		]
	},
	"woolly_rhino": {
		"name": "Woolly Rhino",
		"diet": "herbivore",
		"tame_food": "berries",
		"prime_food": "sweet_berries",
		"saddle_item": "rhino_saddle",
		"base_hp": 690.0,
		"base_stamina": 180.0,
		"base_melee": 50.0,
		"base_torpor": 380.0,
		"walk_speed": 3.8,
		"sprint_speed": 9.8,
		"palettes": [
			[Color("#594638"), Color("#8c7c6e"), Color("#2e231c")],
			[Color("#6b6e73"), Color("#aeb8c2"), Color("#3a4047")],
			[Color("#4f3e31"), Color("#7d6c5d"), Color("#d6dee6")],
		]
	},
	"spino": {
		"name": "Spinosaurus",
		"diet": "carnivore",
		"tame_food": "raw_meat",
		"prime_food": "prime_meat",
		"saddle_item": "spino_saddle",
		"base_hp": 940.0,
		"base_stamina": 245.0,
		"base_melee": 64.0,
		"base_torpor": 520.0,
		"walk_speed": 4.7,
		"sprint_speed": 10.2,
		"palettes": [
			[Color("#284c52"), Color("#829996"), Color("#b83b28")],
			[Color("#3c4738"), Color("#8a917d"), Color("#1d5e69")],
			[Color("#3b3532"), Color("#857b70"), Color("#c95a24")],
		]
	},
	"brachio": {
		"name": "Brachiosaurus",
		"diet": "herbivore",
		"tame_food": "berries",
		"prime_food": "sweet_berries",
		"saddle_item": "brachio_saddle",
		"base_hp": 1360.0,
		"base_stamina": 225.0,
		"base_melee": 74.0,
		"base_torpor": 640.0,
		"walk_speed": 3.1,
		"sprint_speed": 6.6,
		"palettes": [
			[Color("#9e835c"), Color("#d6c7a7"), Color("#4f331d")], # Sunlit Reticulated Giraffe-Ochre & Sienna Patches!
			[Color("#687a56"), Color("#c7c4a3"), Color("#2c3d24")], # Primeval Canopy Sage-Olive & Cypress Mosaic
			[Color("#667880"), Color("#c4ccd0"), Color("#3c444d")], # Highland Blue-Slate & Basalt Patchwork
			[Color("#8f674b"), Color("#cfb897"), Color("#422519")], # Redwood Terracotta & Mahogany Bull
		]
	}
}

# Physical, Physiological & Mythic Mutation Definitions (Unlockable rarely in wild Alphas or intentionally via Tier-3 Gene Crucible!)
const MUTATION_CATALOG := {
	"horns": {
		"title": "Ramming War-Horns",
		"node": "MutHorns",
		"mutagen": "sulfur",
		"desc": "+35% Charge/Gore damage, heavy knockback, and 2.5x wood/thatch smashing."
	},
	"venom_fangs": {
		"title": "Hollow Venom Fangs",
		"node": "MutVenomFangs",
		"mutagen": "venom_gland",
		"desc": "Bites inject paralytic Torpor venom—helping knock out wild dinosaurs!"
	},
	"crest": {
		"title": "Resonant Alpha Crest",
		"node": "MutCrest",
		"mutagen": "amber_resin",
		"desc": "RMB unleashes an Alpha Pack Roar (+30% pack speed & melee for 12s)."
	},
	"dorsal_sail": {
		"title": "Thermal Spino-Sail",
		"node": "MutSail",
		"mutagen": "amber_resin",
		"desc": "+55% max Stamina and 2x faster Stamina regeneration."
	},
	"osteoderms": {
		"title": "Obsidian Osteoderm Scutes",
		"node": "MutOsteoderms",
		"mutagen": "sulfur",
		"desc": "Reduces incoming damage by 30% and reflects thorny bleed damage."
	},
	"tail_club": {
		"title": "Ankylo Bone-Club Tail",
		"node": "MutTailClub",
		"mutagen": "crystal",
		"desc": "Shatters boulders—harvests Metal Ore, Crystal & Stone 3.5x faster!"
	},
	"tail_stinger": {
		"title": "Barbed Wyvern Stinger",
		"node": "MutTailStinger",
		"mutagen": "venom_gland",
		"desc": "Inflicts stacking toxic DoT and high-torpor sting."
	},
	"acid_spit": {
		"title": "Pressurized Acid Gland",
		"node": "",
		"mutagen": "biolume_spore",
		"desc": "RMB fires a ranged corrosive bio-plasma bolt that melts armor."
	},
	"titan_frame": {
		"title": "Mythic Titan Stature",
		"node": "",
		"mutagen": "apex_marrow",
		"desc": "+22% physical creature size, +35% Max Health, and +25% Melee."
	},
	"radiant_biolume": {
		"title": "Nocturnal Bioluminescence",
		"node": "",
		"mutagen": "biolume_spore",
		"desc": "Glowing mythic dermal veins & dorsal markings that illuminate the night."
	}
}

const RADIANT_COLORS := [
	Color("#24e0f5"), # Abyssal Cyan
	Color("#ff5d24"), # Volcanic Magma
	Color("#a838ff"), # Void Amethyst
	Color("#47ff6c"), # Venom Emerald
	Color("#ffd230"), # Solar Amber
	Color("#f2f5f8"), # Ghost Albino
]

const PATTERN_NAMES := ["Countershaded", "Tiger Stripes", "Apex Rosettes", "Diamond Scales", "Mythic Vein Filigree", "Reticulated Mosaic"]

static func create_wild(species_id: String, level: int, rng: RandomNumberGenerator, force_alpha := false) -> Dictionary:
	var def: Dictionary = SPECIES_DEFS.get(species_id, SPECIES_DEFS["raptor"])
	var palettes: Array = def["palettes"]
	var pal: Array = palettes[rng.randi() % palettes.size()]

	# Distribute wild ARK-style stat points across Health, Stamina, Melee, Speed
	var pts_hp := 0
	var pts_stam := 0
	var pts_melee := 0
	var pts_speed := 0
	for _i in range(maxi(0, level - 1)):
		match rng.randi() % 4:
			0: pts_hp += 1
			1: pts_stam += 1
			2: pts_melee += 1
			3: pts_speed += 1

	var dna := {
		"species": species_id,
		"nickname": ("Alpha " if force_alpha else "") + str(def["name"]),
		"sex": "M" if rng.randf() < 0.5 else "F",
		"level": level,
		"generation": 0,
		"mutation_count": 0,
		"imprinted": false,
		"lineage": "Wild-Caught",
		"stat_points": {
			"hp": pts_hp + (8 if force_alpha else 0),
			"stamina": pts_stam + (5 if force_alpha else 0),
			"melee": pts_melee + (8 if force_alpha else 0),
			"speed": pts_speed + (4 if force_alpha else 0),
		},
		"morph": {
			"body_scale": rng.randf_range(0.93, 1.09) * (1.26 if force_alpha else 1.0),
			"head_scale": rng.randf_range(0.95, 1.08),
			"tail_scale": rng.randf_range(0.95, 1.08),
			"leg_stride": rng.randf_range(0.96, 1.06),
		},
		"coat": {
			"primary": (pal[0] as Color).lightened(rng.randf_range(-0.06, 0.06)),
			"underbelly": (pal[1] as Color).lightened(rng.randf_range(-0.05, 0.05)),
			"pattern_col": pal[2] as Color,
			"biolum_col": RADIANT_COLORS[rng.randi() % RADIANT_COLORS.size()],
			"pattern_type": (5 if rng.randf() < 0.68 else 2) if species_id == "brachio" else rng.randi_range(0, 2),
			"biolum_strength": 0.0,
		},
		"mutations": [] as Array[String],
	}

	# Rare natural wild mutations (just like spotting a rare mutated dino in ARK—plus physical traits on Alphas!)
	if force_alpha:
		dna["mutations"] = ["horns", "osteoderms", "radiant_biolume", "titan_frame"]
		dna["coat"]["primary"] = Color("#1c1a1e")
		dna["coat"]["pattern_col"] = Color("#ff491c")
		dna["coat"]["biolum_col"] = Color("#ff591f")
		dna["coat"]["pattern_type"] = 4
		dna["coat"]["biolum_strength"] = 2.1
		dna["mutation_count"] = 4
	elif rng.randf() < 0.14:
		# 14% of wild dinos carry a natural color or minor organ mutation worth hunting for!
		dna["mutation_count"] = 1
		if rng.randf() < 0.55:
			dna["coat"]["pattern_col"] = RADIANT_COLORS[rng.randi() % RADIANT_COLORS.size()]
			dna["coat"]["pattern_type"] = rng.randi_range(1, 3)
		else:
			var wild_pool := ["horns", "dorsal_sail", "osteoderms", "crest"]
			dna["mutations"].append(wild_pool[rng.randi() % wild_pool.size()])

	return dna

static func breed_offspring(sire: Dictionary, dam: Dictionary, rng: RandomNumberGenerator,
		gene_locks: Dictionary = {}, mutagen_id: String = "", high_voltage := false) -> Dictionary:
	"""
	Combines Sire + Dam DNA!
	- Natural Hatchery Nest: inherits random 55/45 split favoring stronger parent stats + ~12% spontaneous ARK-style mutation!
	- Tier-3 Gene Crucible: allows locking specific parent stats/colors AND injecting Mutagen Catalysts to intentionally evolve 3D organs, abilities, and mythic coats!
	"""
	var species_id: String = str(dam.get("species", "raptor"))
	var def: Dictionary = SPECIES_DEFS.get(species_id, SPECIES_DEFS["raptor"])

	var child_stats := {}
	var total_pts := 1
	for k: String in ["hp", "stamina", "melee", "speed"]:
		var s_val := int(sire["stat_points"].get(k, 0))
		var d_val := int(dam["stat_points"].get(k, 0))
		var lock_choice: String = str(gene_locks.get("stat_" + k, "auto"))
		var picked := s_val
		if lock_choice == "sire":
			picked = maxi(s_val, d_val) if gene_locks.get("favor_best", false) else s_val
		elif lock_choice == "dam":
			picked = d_val
		else:
			var hi := maxi(s_val, d_val)
			var lo := mini(s_val, d_val)
			picked = hi if rng.randf() < 0.60 else lo
		child_stats[k] = picked
		total_pts += picked

	var child_morph := {}
	for mk: String in ["body_scale", "head_scale", "tail_scale", "leg_stride"]:
		child_morph[mk] = lerpf(float(sire["morph"][mk]), float(dam["morph"][mk]), rng.randf_range(0.3, 0.7))

	var coat_from_sire: bool = (str(gene_locks.get("coat_source", "auto")) == "sire") or (str(gene_locks.get("coat_source", "auto")) == "auto" and rng.randf() < 0.5)
	var base_coat: Dictionary = (sire["coat"] if coat_from_sire else dam["coat"]).duplicate()

	# Inherit existing structural mutations from parents (75% chance each, or 100% when using Gene Crucible!)
	var child_muts: Array[String] = []
	var keep_chance := 1.0 if not gene_locks.is_empty() else 0.72
	for parent_dna: Dictionary in [sire, dam]:
		for m_id in parent_dna.get("mutations", []):
			var ms := str(m_id)
			if not child_muts.has(ms) and rng.randf() <= keep_chance:
				child_muts.append(ms)

	var mut_counter := maxi(int(sire.get("mutation_count", 0)), int(dam.get("mutation_count", 0)))
	var mut_notes: Array[String] = []

	# 1. Spontaneous ARK-style Random Stat + Color Mutation (15% natural, 45% in High-Voltage Crucible!)
	var spont_chance := 0.48 if high_voltage else 0.16
	if rng.randf() < spont_chance:
		var stat_keys := ["hp", "stamina", "melee", "speed"]
		var boosted: String = stat_keys[rng.randi() % stat_keys.size()]
		child_stats[boosted] = int(child_stats[boosted]) + (4 if high_voltage else 2)
		total_pts += (4 if high_voltage else 2)
		var rad_col: Color = RADIANT_COLORS[rng.randi() % RADIANT_COLORS.size()]
		if rng.randf() < 0.5:
			base_coat["pattern_col"] = rad_col
		else:
			base_coat["primary"] = (base_coat["primary"] as Color).lerp(rad_col, 0.55)
		base_coat["pattern_type"] = rng.randi_range(1, 4)
		mut_counter += 1
		mut_notes.append("Spontaneous Color + " + boosted.to_upper() + " Mutation")

	# 2. Intentional Tier-3 Directed Mutagen Gene-Editing!
	var targeted_trait: String = str(gene_locks.get("target_mutation", ""))
	if not targeted_trait.is_empty() and MUTATION_CATALOG.has(targeted_trait):
		if not child_muts.has(targeted_trait):
			child_muts.append(targeted_trait)
		mut_counter += 1
		mut_notes.append("Engineered " + str(MUTATION_CATALOG[targeted_trait]["title"]))
	elif not mutagen_id.is_empty():
		var matching: Array[String] = []
		for cand_key: String in MUTATION_CATALOG.keys():
			if str(MUTATION_CATALOG[cand_key]["mutagen"]) == mutagen_id and not child_muts.has(cand_key):
				matching.append(cand_key)
		if not matching.is_empty():
			var gained: String = matching[rng.randi() % matching.size()]
			child_muts.append(gained)
			mut_counter += 1
			mut_notes.append("Mutagen Evolved " + str(MUTATION_CATALOG[gained]["title"]))

	# Apply physical morph consequences of evolved genes!
	if child_muts.has("titan_frame"):
		child_morph["body_scale"] = clampf(float(child_morph["body_scale"]) * 1.20, 1.0, 1.55)
		child_stats["hp"] = int(child_stats["hp"]) + 5
		child_stats["melee"] = int(child_stats["melee"]) + 4
		total_pts += 9
	if child_muts.has("horns") or child_muts.has("venom_fangs"):
		child_morph["head_scale"] = clampf(float(child_morph["head_scale"]) * 1.10, 0.95, 1.28)
	if child_muts.has("tail_club") or child_muts.has("tail_stinger"):
		child_morph["tail_scale"] = clampf(float(child_morph["tail_scale"]) * 1.14, 0.95, 1.32)
	if child_muts.has("radiant_biolume") or child_muts.has("acid_spit"):
		base_coat["biolum_strength"] = maxf(1.85, float(base_coat.get("biolum_strength", 0.0)))
		if int(base_coat["pattern_type"]) == 0:
			base_coat["pattern_type"] = 4

	var gen := maxi(int(sire.get("generation", 0)), int(dam.get("generation", 0))) + 1
	return {
		"species": species_id,
		"nickname": "G%d %s" % [gen, str(def["name"])],
		"sex": "M" if rng.randf() < 0.5 else "F",
		"level": total_pts,
		"generation": gen,
		"mutation_count": mut_counter,
		"mutation_log": ", ".join(mut_notes) if not mut_notes.is_empty() else "Clean Inheritance",
		"imprinted": false,
		"lineage": "%s × %s" % [str(sire.get("nickname", "Sire")), str(dam.get("nickname", "Dam"))],
		"stat_points": child_stats,
		"morph": child_morph,
		"coat": base_coat,
		"mutations": child_muts,
	}

static func max_health(dna: Dictionary) -> float:
	var def: Dictionary = SPECIES_DEFS[str(dna["species"])]
	var base: float = float(def["base_hp"]) * (1.0 + float(dna["stat_points"]["hp"]) * 0.14)
	if dna.get("imprinted", false): base *= 1.20
	return roundf(base)

static func max_stamina(dna: Dictionary) -> float:
	var def: Dictionary = SPECIES_DEFS[str(dna["species"])]
	var base: float = float(def["base_stamina"]) * (1.0 + float(dna["stat_points"]["stamina"]) * 0.12)
	if (dna["mutations"] as Array).has("dorsal_sail"): base *= 1.55
	return roundf(base)

static func melee_damage(dna: Dictionary) -> float:
	var def: Dictionary = SPECIES_DEFS[str(dna["species"])]
	var base: float = float(def["base_melee"]) * (1.0 + float(dna["stat_points"]["melee"]) * 0.11)
	if dna.get("imprinted", false): base *= 1.20
	return roundf(base)

static func max_torpor(dna: Dictionary) -> float:
	var def: Dictionary = SPECIES_DEFS[str(dna["species"])]
	return roundf(float(def["base_torpor"]) * (1.0 + float(dna["level"]) * 0.06))

static func speed_multiplier(dna: Dictionary) -> float:
	var base := 1.0 + float(dna["stat_points"]["speed"]) * 0.045
	if dna.get("imprinted", false): base *= 1.12
	return clampf(base * float(dna["morph"]["leg_stride"]), 0.85, 1.85)

static func summary_line(dna: Dictionary) -> String:
	var muts: Array = dna.get("mutations", [])
	var titles: Array[String] = []
	for m in muts:
		if MUTATION_CATALOG.has(str(m)):
			titles.append(str(MUTATION_CATALOG[str(m)]["title"]))
	var mut_text := "None (Wild Type)" if titles.is_empty() else ", ".join(titles)
	return "%s (%s • Lv %d • Gen %d • Mut %d)\nHP %.0f   STAM %.0f   MELEE %.0f   SPD %.0f%%   Coat: %s\nTraits: %s" % [
		str(dna["nickname"]), str(dna["sex"]), int(dna["level"]), int(dna.get("generation", 0)), int(dna.get("mutation_count", 0)),
		max_health(dna), max_stamina(dna), melee_damage(dna), speed_multiplier(dna) * 100.0,
		PATTERN_NAMES[clampi(int(dna["coat"]["pattern_type"]), 0, PATTERN_NAMES.size() - 1)],
		mut_text
	]
