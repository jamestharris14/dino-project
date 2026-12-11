extends Node

# Core ARK / 7DTD-inspired Survival Inventory, Engram Unlock Progression, Crafting & Full World Save/Load

signal inventory_changed
signal engrams_changed
signal player_stats_changed
signal level_up(new_level: int)
signal survivor_xp_earned(amount: float)
signal toast_requested(msg: String)
signal item_collected(item_id: String, amount: int, new_total: int)
signal combat_number_spawned(world_pos: Vector3, label_text: String, tint: Color, scale_mult: float)
signal directional_hit_received(world_from: Vector3, intensity: float)
signal player_respawned

const STARTER_FREE_ENGRAMS := ["stone_pick", "torch", "standing_torch", "campfire"]
const EP_PER_LEVEL := 22
const BASE_LV1_EP := 10
const BASE_PLAYER_HP := 100.0
const BASE_PLAYER_STAM := 100.0
const BASE_PLAYER_WEIGHT := 350.0
const HP_PER_STAT_POINT := 20.0
const STAM_PER_STAT_POINT := 20.0
const WEIGHT_PER_STAT_POINT := 55.0
const SPEED_PER_STAT_POINT := 0.06
const SETTINGS_CFG_PATH := "user://chimera_settings.cfg"
var active_settings_cfg_path := SETTINGS_CFG_PATH
var active_save_prefix := "user://chimera_wild"

const ITEM_WEIGHTS := {
	"berries": 0.05, "sweet_berries": 0.05, "narcoberries": 0.05,
	"fiber": 0.04, "thatch": 0.08, "stone_arrow": 0.08, "tranq_arrow": 0.10, "tranq_dart": 0.12,
	"raw_meat": 0.20, "cooked_meat": 0.18, "prime_meat": 0.25, "narcotic": 0.15,
	"hide": 0.12, "keratin": 0.18,
	"sulfur": 0.30, "amber_resin": 0.25, "biolume_spore": 0.15, "venom_gland": 0.25, "apex_marrow": 0.40,
	"wood": 0.35, "stone": 0.40, "flint": 0.22, "crystal": 0.45, "metal_ore": 0.80, "metal_ingot": 0.70,
	"bola": 0.45, "spyglass": 0.80, "torch": 1.0, "wooden_club": 1.4,
	"stone_pick": 1.8, "stone_hatchet": 1.8, "spear": 2.0, "bow": 1.8,
	"metal_pick": 2.8, "metal_hatchet": 3.0, "metal_spear": 3.4, "crossbow": 3.6, "longneck_rifle": 4.2,
	"wild_chimera_egg": 4.5, "hide_armor": 2.5, "scale_armor": 5.5,
	"ptera_saddle": 2.5, "raptor_saddle": 3.0, "ceratops_saddle": 3.8, "stego_saddle": 4.2,
	"ankylo_saddle": 4.6, "rhino_saddle": 4.8, "spino_saddle": 5.5, "rex_saddle": 5.8, "brachio_saddle": 6.8,
	"standing_torch": 1.2, "campfire": 2.2, "fence": 1.6, "door": 1.8,
	"window_wall": 2.4, "doorway": 2.4, "wall": 2.6, "ramp": 2.8, "roof": 3.0, "foundation": 3.4,
	"hatchery_nest": 2.6, "storage_box": 2.8, "cabin_bed": 3.5, "feeding_trough": 3.6,
	"dino_gate": 4.5, "dino_gateframe": 5.5, "forge": 6.0, "gene_crucible": 7.5,
}

const ITEM_INFO := {
	# Raw Gathered & Hunted Resources
	"wood": {"name": "Wood", "short": "Wood", "cat": "Resource", "desc": "Sturdy primeval timber harvested from trees."},
	"thatch": {"name": "Thatch", "short": "Thatch", "cat": "Resource", "desc": "Fibrous bark & frond thatch for roofing, kindling & arrows."},
	"fiber": {"name": "Fiber", "short": "Fiber", "cat": "Resource", "desc": "Plant fibers gathered from berry bushes, reeds, ferns & palm trees."},
	"stone": {"name": "Stone", "short": "Stone", "cat": "Resource", "desc": "Fieldstone used in tools, walls & furnaces."},
	"flint": {"name": "Flint", "short": "Flint", "cat": "Resource", "desc": "Sharp chipped flint gathered from flint rocks, obsidian & boulders."},
	"metal_ore": {"name": "Metal Ore", "short": "Metal Ore", "cat": "Resource", "desc": "Heavy iron ore mined from metal veins. Smelt in a Refining Forge."},
	"metal_ingot": {"name": "Metal Ingot", "short": "Metal Ingot", "cat": "Resource", "desc": "Forged iron bar used for Tier-2 metal tools, weapons, saddles & Tier-3 bio-labs."},
	"crystal": {"name": "Crystal", "short": "Crystal", "cat": "Mutagen", "desc": "Clear crystal lens & mutagen catalyst (evolves Ankylo Bone-Club Tails)."},
	"hide": {"name": "Dinosaur Hide", "short": "Hide", "cat": "Resource", "desc": "Thick scaled leather harvested from creatures; essential for saddles & armor."},
	"keratin": {"name": "Horn Keratin", "short": "Keratin", "cat": "Resource", "desc": "Dense bony horn & scute plates harvested from Pachyrhinos & Rexes."},
	"narcoberries": {"name": "Narcoberries", "short": "Narcoberry", "cat": "Resource", "desc": "Dark sedative berries used to brew Narcotic Paste."},
	"narcotic": {"name": "Narcotic Paste", "short": "Narcotic", "cat": "Resource", "desc": "Concentrated sedative used for Tranq Arrows, Bio-Tranq Darts & keeping tames asleep."},

	# Foods & Taming Baits
	"raw_meat": {"name": "Raw Meat", "short": "Raw Meat", "cat": "Food", "desc": "Tames unconscious Carnivores, or roast at a Campfire into Cooked Meat."},
	"cooked_meat": {"name": "Cooked Meat", "short": "Cooked Meat", "cat": "Food", "desc": "Restores +38 Food and +28 Health when eaten."},
	"prime_meat": {"name": "Raw Prime Meat", "short": "Prime Meat", "cat": "Food", "desc": "Choice apex cut — tames Carnivores 2x faster!"},
	"berries": {"name": "Tintoberries", "short": "Berries", "cat": "Food", "desc": "Restores +12 Food, or feed to unconscious Herbivores to tame."},
	"sweet_berries": {"name": "Mejoberries", "short": "Mejoberry", "cat": "Food", "desc": "Sweet prime berries — tames Herbivores 2x faster!"},

	# Rare Harvested Mutagen Catalysts (Tier-3 Gene Crucible)
	"sulfur": {"name": "Volcanic Sulfur Mutagen", "short": "Sulfur Mut.", "cat": "Mutagen", "desc": "Mutagen catalyst from iron-sulfur veins. Evolves Ramming War-Horns or Obsidian Osteoderms."},
	"amber_resin": {"name": "Fossil Amber Resin", "short": "Amber Mut.", "cat": "Mutagen", "desc": "Ancient redwood resin mutagen. Evolves Thermal Spino-Sails or Resonant Alpha Crests."},
	"biolume_spore": {"name": "Bioluminescent Cavespore", "short": "Biolume Mut.", "cat": "Mutagen", "desc": "Glowing grotto spore mutagen. Evolves Pressurized Acid Spit or Nocturnal Bioluminescence."},
	"venom_gland": {"name": "Apex Venom Gland", "short": "Venom Mut.", "cat": "Mutagen", "desc": "Predator toxin sac. Evolves Hollow Venom Fangs or Barbed Wyvern Stingers."},
	"apex_marrow": {"name": "Titan Bone Marrow", "short": "Titan Marrow", "cat": "Mutagen", "desc": "Apex marrow mutagen. Evolves Mythic Titan Stature (+22% size & massive HP/Melee)."},

	# Tools, Melee & Ranged Weapons
	"torch": {"name": "Explorer Torch", "short": "Torch", "cat": "Tool", "desc": "Casts warm firelight in dark caverns, grottos & dusk; deals light burning strikes."},
	"wooden_club": {"name": "Wooden Torpor Club", "short": "Wood Club", "cat": "Tool", "desc": "Blunt knockout bludgeon — inflicts high Torpor (28) with minimal lethal damage!"},
	"stone_pick": {"name": "Stone Pick", "short": "Stone Pick", "cat": "Tool", "desc": "Primitive pickaxe favoring Flint, Thatch, Raw Meat, Metal Ore & Crystal."},
	"stone_hatchet": {"name": "Stone Hatchet", "short": "Stone Axe", "cat": "Tool", "desc": "Primitive hatchet favoring Wood, Stone & Dinosaur Hide (1.8x yield)."},
	"spear": {"name": "Wooden Hunting Spear", "short": "Wood Spear", "cat": "Tool", "desc": "Long-reach flint-tipped hunting spear (30 melee dmg, 4.4m reach)."},
	"spyglass": {"name": "Tracker's DNA Monocular", "short": "Monocular", "cat": "Tool", "desc": "Hold RMB to scope in (Scroll Wheel adjusts 2x–7x zoom) & scan dinosaur Level, Sex, Stats, Taming Food & Mutations from 140m."},
	"metal_pick": {"name": "Forged Metal Pick", "short": "Metal Pick", "cat": "Tool", "desc": "Tempered iron pickaxe — 3.0x Flint, Metal Ore, Crystal, Meat & Mutagen yield!"},
	"metal_hatchet": {"name": "Forged Metal Hatchet", "short": "Metal Axe", "cat": "Tool", "desc": "Heavy iron felling axe — 3.2x Wood, Stone, Hide & Keratin yield + 34 melee dmg!"},
	"metal_spear": {"name": "Forged Iron Pike", "short": "Iron Pike", "cat": "Tool", "desc": "Extended 4.8m tempered steel war-spear dealing 62 armor-piercing melee damage!"},
	"bow": {"name": "Wooden Hunting Bow", "short": "Wood Bow", "cat": "Tool", "desc": "Fires Stone Arrows or Tranq Arrows (Press R to toggle ammo)."},
	"crossbow": {"name": "Iron Tranq Crossbow", "short": "Crossbow", "cat": "Tool", "desc": "High-draw iron crossbow delivering 2.2x Torpor (136) with Tranq Arrows!"},
	"longneck_rifle": {"name": "Precision Longneck Rifle", "short": "Longneck", "cat": "Tool", "desc": "Tier-3 rifled longarm firing Bio-Tranq Darts (245 Torpor!) to safely KO apex Rexes."},
	"wild_chimera_egg": {"name": "Stolen Mutated Dino Egg", "short": "Wild Egg", "cat": "Tool", "desc": "High-level wild fertilized egg pre-loaded with rare natural mutations! Equip & Left-Click on ground (or press [E] at a Hatchery Nest) to incubate & hatch!"},

	# Ammunition & Snares
	"bola": {"name": "Hunting Bola", "short": "Bola", "cat": "Ammo", "desc": "Throw to immobilize Raptors & medium creatures for 14 seconds."},
	"stone_arrow": {"name": "Stone Arrow", "short": "Stone Arrow", "cat": "Ammo", "desc": "Lethal flint-tipped hunting arrow for Bow & Crossbow."},
	"tranq_arrow": {"name": "Tranq Arrow", "short": "Tranq Arrow", "cat": "Ammo", "desc": "Narcotic-tipped arrow that knocks dinosaurs unconscious alive for taming."},
	"tranq_dart": {"name": "Bio-Tranq Dart", "short": "Tranq Dart", "cat": "Ammo", "desc": "Precision sedative dart for the Longneck Rifle (245 Torpor, low lethal damage)."},

	# Survivor Armor (Passive Protection While Carried / Equipped!)
	"hide_armor": {"name": "Hide Survivor Tunic", "short": "Hide Armor", "cat": "Armor", "desc": "Stitched dinosaur-hide armor — reduces incoming player damage by 35%."},
	"scale_armor": {"name": "Keratin-Iron Scale Armor", "short": "Scale Armor", "cat": "Armor", "desc": "Reinforced horn-plate & iron cuirass — reduces incoming player damage by 60%!"},

	# Dinosaur Saddles
	"raptor_saddle": {"name": "Utahraptor Saddle", "short": "Raptor Sad.", "cat": "Saddle", "desc": "Equip on a tamed Utahraptor [E] to ride in 1st or 3rd-Person [V]!"},
	"ptera_saddle": {"name": "Pteranodon Sky-Saddle", "short": "Ptera Sad.", "cat": "Saddle", "desc": "Lightweight flight harness for Pteranodon ([Space] Fly/Ascend, [Ctrl] Descend/Land)!"},
	"ceratops_saddle": {"name": "Pachyrhinos Pack-Saddle", "short": "Pachy Sad.", "cat": "Saddle", "desc": "Equip on a tamed Pachyrhinos [E] to ride & smash trees/berry bushes!"},
	"stego_saddle": {"name": "Stegosaurus Plate-Saddle", "short": "Stego Sad.", "cat": "Saddle", "desc": "Contoured saddle fitted between Stegosaurus plates — sweeping Thagomizer harvests Berries & Wood!"},
	"ankylo_saddle": {"name": "Ankylosaurus Quarry-Saddle", "short": "Ankylo Sad.", "cat": "Saddle", "desc": "Reinforced quarry saddle — tail-club shatters Metal Veins, Crystal & Stone at 3.5x yield!"},
	"rhino_saddle": {"name": "Woolly Rhino Charge-Saddle", "short": "Rhino Sad.", "cat": "Saddle", "desc": "Fur-lined alpine saddle — builds sprinting momentum for devastating Woolly Rhino horn charges!"},
	"spino_saddle": {"name": "Spinosaurus Leviathan Saddle", "short": "Spino Sad.", "cat": "Saddle", "desc": "Amphibious apex saddle — high-speed river/lagoon swimming + hydrated combat fury!"},
	"rex_saddle": {"name": "Tyrannus Apex Saddle", "short": "Rex Saddle", "cat": "Saddle", "desc": "Heavy war-saddle allowing you to ride a tamed Tyrannus Rex!"},
	"brachio_saddle": {"name": "Brachiosaurus Canopy-Saddle", "short": "Brachio Sad.", "cat": "Saddle", "desc": "High-withers sauropod expedition saddle — mass-harvests tall canopy trees & unleashes Seismic Forelimb Stomps [RMB]!"},

	# Placeable Homestead Structures & Tech Stations
	"standing_torch": {"name": "Standing Torch", "short": "Stand Torch", "cat": "Structure", "desc": "Placeable timber & iron-brazier torch post — illuminates homesteads, trails & caverns ([E] Toggle Flame)."},
	"campfire": {"name": "Campfire", "short": "Campfire", "cat": "Structure", "desc": "Place on ground & press [E] to roast Raw Meat into Cooked Meat."},
	"foundation": {"name": "Timber Foundation", "short": "Foundation", "cat": "Structure", "desc": "Snap-grid 4×4m level timber homestead floor."},
	"wall": {"name": "Timber Cabin Wall", "short": "Wall", "cat": "Structure", "desc": "Snap-grid 4m solid timber cabin wall."},
	"doorway": {"name": "Timber Cabin Doorway", "short": "Doorway", "cat": "Structure", "desc": "Snap-grid 4m timber wall with framed central walk-through doorway."},
	"door": {"name": "Timber Cabin Door", "short": "Cabin Door", "cat": "Structure", "desc": "Hinged planked door — snaps into any placed Timber Cabin Doorway (Press [E] to open/close)."},
	"window_wall": {"name": "Windowed Cabin Wall", "short": "Window Wall", "cat": "Structure", "desc": "Snap-grid 4m timber wall with framed central lookout window, shutters & sill for scouting and archery defense."},
	"ramp": {"name": "Timber Stairs & Ramp", "short": "Ramp/Stairs", "cat": "Structure", "desc": "Snap-grid 4×4m sloped timber stair-ramp connecting steep ground to foundations or climbing up to 2nd-story roof decks."},
	"roof": {"name": "Timber Thatch Roof", "short": "Roof/Ceil", "cat": "Structure", "desc": "Snap-grid 4×4m overhead roof/ceiling panel that snaps atop cabin walls."},
	"fence": {"name": "Dino Paddock Railing", "short": "Fence", "cat": "Structure", "desc": "Snap-grid paddock railing for dinosaur breeding & taming pens."},
	"dino_gateframe": {"name": "Timber Dino Gateframe", "short": "Gateframe", "cat": "Structure", "desc": "Monumental braced timber paddock gateway wide & tall enough to ride tamed dinosaurs straight through!"},
	"dino_gate": {"name": "Double Dino Paddock Gate", "short": "Dino Gate", "cat": "Structure", "desc": "Heavy hinged double paddock doors — snap into a Timber Dino Gateframe & toggle [E] even while mounted!"},
	"cabin_bed": {"name": "Homestead Cabin Bed", "short": "Cabin Bed", "cat": "Structure", "desc": "Fur-lined timber bunk! Press [E] to bind your Active Respawn Point & sleep through night/dusk to morning dawn."},
	"feeding_trough": {"name": "Homestead Feeding Trough", "short": "Feed Trough", "cat": "Structure", "desc": "Stock with Berries or Meat [E] to passively heal nearby tamed dinosaurs & speed juvenile growth by 2.2x!"},
	"storage_box": {"name": "Homestead Supply Chest", "short": "Supply Box", "cat": "Structure", "desc": "Placeable timber-iron storage chest (increases homestead supply organization)."},
	"hatchery_nest": {"name": "Hatchery Nest", "short": "Hatchery", "cat": "Structure", "desc": "Natural breeding nest for nearby tamed Male + Female pairs (16% random mutation)."},
	"forge": {"name": "Refining Forge", "short": "Forge", "cat": "Structure", "desc": "Tier-2 furnace! Press [E] to smelt 2× Raw Metal Ore + 1× Wood -> Refined Metal Ingot."},
	"gene_crucible": {"name": "Gene Crucible Bio-Lab", "short": "Gene Lab", "cat": "Structure", "desc": "Tier-3 Selective Gene Editor! Lock parent stats/coats & inject Mutagens to evolve 3D organs!"},
}

const RECIPES := [
	# --- TIER 1: PRIMITIVE SURVIVAL, TOOLS & HOMESTEAD (Lv 1–3) ---
	{"id": "stone_pick", "tier": 1, "level": 1, "ep": 0, "yield": 1, "xp": 18.0, "group": "Tools", "cost": {"wood": 2, "stone": 2}, "desc": "Starter pickaxe for Flint, Thatch, Meat, Metal Ore & Crystal."},
	{"id": "torch", "tier": 1, "level": 1, "ep": 0, "yield": 1, "xp": 14.0, "group": "Tools", "cost": {"wood": 1, "flint": 1, "stone": 1}, "desc": "Handheld firelight for caverns, behind waterfalls & night exploration."},
	{"id": "standing_torch", "tier": 1, "level": 1, "ep": 0, "yield": 2, "xp": 16.0, "group": "Structures", "cost": {"wood": 4, "thatch": 4, "stone": 2}, "desc": "Placeable torch post to light up your homestead, doorways & cave trails (2× bundle, [E] Toggle)."},
	{"id": "campfire", "tier": 1, "level": 1, "ep": 0, "yield": 1, "xp": 25.0, "group": "Structures", "cost": {"wood": 4, "stone": 6, "thatch": 4}, "desc": "Place & press [E] to roast Raw Meat into Cooked Meat."},
	{"id": "stone_hatchet", "tier": 1, "level": 1, "ep": 2, "yield": 1, "xp": 18.0, "group": "Tools", "cost": {"wood": 2, "stone": 2, "flint": 2}, "desc": "Chops abundant Wood, Stone & Dinosaur Hide (1.8x yield)."},
	{"id": "wooden_club", "tier": 1, "level": 1, "ep": 2, "yield": 1, "xp": 18.0, "group": "Tools", "cost": {"wood": 4, "fiber": 3}, "desc": "Early blunt knockout club — deals 28 Torpor per hit to snare-knock Raptors!"},
	{"id": "spear", "tier": 1, "level": 1, "ep": 3, "yield": 1, "xp": 20.0, "group": "Tools", "cost": {"wood": 4, "fiber": 3, "flint": 2}, "desc": "Long-reach flint hunting spear (30 dmg)."},
	{"id": "spyglass", "tier": 1, "level": 1, "ep": 3, "yield": 1, "xp": 25.0, "group": "Tools", "cost": {"wood": 2, "hide": 2, "crystal": 1}, "desc": "Hold [RMB] to scope in (Scroll ± Zoom) & scan dinosaur Level, Sex, Stats & Mutations up to 140m."},

	{"id": "bola", "tier": 1, "level": 2, "ep": 3, "yield": 2, "xp": 22.0, "group": "Ammo", "cost": {"fiber": 8, "stone": 3, "hide": 2}, "desc": "Throw to snare Raptors & medium creatures for 14s (2× bundle)."},
	{"id": "narcotic", "tier": 1, "level": 2, "ep": 3, "yield": 2, "xp": 16.0, "group": "Ammo", "cost": {"narcoberries": 4, "raw_meat": 1}, "desc": "Sedative paste used for Tranq Arrows, Tranq Darts & taming."},
	{"id": "bow", "tier": 1, "level": 2, "ep": 4, "yield": 1, "xp": 35.0, "group": "Tools", "cost": {"wood": 8, "fiber": 12}, "desc": "Fires Stone Arrows or Tranq Arrows (Press [R] to swap ammo)."},
	{"id": "stone_arrow", "tier": 1, "level": 2, "ep": 2, "yield": 5, "xp": 12.0, "group": "Ammo", "cost": {"wood": 2, "flint": 2, "fiber": 3}, "desc": "Lethal flint hunting arrows (5× bundle)."},
	{"id": "tranq_arrow", "tier": 1, "level": 2, "ep": 4, "yield": 4, "xp": 24.0, "group": "Ammo", "cost": {"stone_arrow": 4, "narcotic": 1}, "desc": "Knocks dinosaurs unconscious alive for taming (4× bundle)."},
	{"id": "hide_armor", "tier": 1, "level": 2, "ep": 4, "yield": 1, "xp": 32.0, "group": "Gear", "cost": {"hide": 14, "fiber": 8}, "desc": "Passive stitched leather protection (-35% incoming damage)."},

	{"id": "foundation", "tier": 1, "level": 2, "ep": 3, "yield": 2, "xp": 24.0, "group": "Structures", "cost": {"wood": 8, "thatch": 6, "fiber": 4}, "desc": "Snap-grid 4×4m timber cabin floor foundation (2×)."},
	{"id": "wall", "tier": 1, "level": 2, "ep": 2, "yield": 2, "xp": 20.0, "group": "Structures", "cost": {"wood": 6, "thatch": 4}, "desc": "Snap-grid 4m solid timber cabin wall (2×)."},
	{"id": "doorway", "tier": 1, "level": 2, "ep": 2, "yield": 1, "xp": 20.0, "group": "Structures", "cost": {"wood": 5, "thatch": 3}, "desc": "Snap-grid 4m timber cabin wall with walk-through doorway."},
	{"id": "door", "tier": 1, "level": 2, "ep": 2, "yield": 1, "xp": 18.0, "group": "Structures", "cost": {"wood": 4, "thatch": 2, "fiber": 2}, "desc": "Hinged cabin door that snaps into a placed Doorway (Press [E] to open/close)."},
	{"id": "window_wall", "tier": 1, "level": 2, "ep": 2, "yield": 2, "xp": 20.0, "group": "Structures", "cost": {"wood": 5, "thatch": 3}, "desc": "Snap-grid 4m cabin wall with framed lookout window & shutters (2×)."},
	{"id": "ramp", "tier": 1, "level": 2, "ep": 2, "yield": 2, "xp": 22.0, "group": "Structures", "cost": {"wood": 6, "thatch": 4}, "desc": "Snap-grid 4×4m sloped timber stair-ramp up to foundations or 2nd-story roofs (2×)."},
	{"id": "roof", "tier": 1, "level": 2, "ep": 3, "yield": 2, "xp": 22.0, "group": "Structures", "cost": {"wood": 8, "thatch": 6, "fiber": 4}, "desc": "Snap-grid 4×4m overhead roof/ceiling panel above foundations (2×)."},
	{"id": "fence", "tier": 1, "level": 2, "ep": 2, "yield": 3, "xp": 20.0, "group": "Structures", "cost": {"wood": 6, "fiber": 3}, "desc": "Snap-grid dinosaur paddock railing (3×)."},
	{"id": "cabin_bed", "tier": 1, "level": 2, "ep": 3, "yield": 1, "xp": 30.0, "group": "Structures", "cost": {"wood": 12, "thatch": 8, "hide": 6, "fiber": 8}, "desc": "Bind your Homestead Respawn Point & sleep through night to morning dawn [E]!"},
	{"id": "storage_box", "tier": 1, "level": 2, "ep": 3, "yield": 1, "xp": 24.0, "group": "Structures", "cost": {"wood": 10, "thatch": 4, "fiber": 4}, "desc": "24-slot homestead storage chest — press [E] to deposit & store items!"},

	{"id": "dino_gateframe", "tier": 1, "level": 3, "ep": 4, "yield": 1, "xp": 38.0, "group": "Structures", "cost": {"wood": 16, "stone": 8, "fiber": 8}, "desc": "Wide braced timber paddock archway for riding tamed mounts in and out of your compound."},
	{"id": "dino_gate", "tier": 1, "level": 3, "ep": 3, "yield": 1, "xp": 32.0, "group": "Structures", "cost": {"wood": 12, "thatch": 6, "fiber": 6}, "desc": "Hinged double paddock gates — snap into a Dino Gateframe & toggle [E] even while mounted!"},
	{"id": "feeding_trough", "tier": 1, "level": 3, "ep": 4, "yield": 1, "xp": 36.0, "group": "Structures", "cost": {"wood": 14, "thatch": 6, "fiber": 8, "stone": 4}, "desc": "Stock with Berries/Meat [E] to passively heal tamed dinos within 34m & speed baby growth!"},

	{"id": "raptor_saddle", "tier": 1, "level": 3, "ep": 5, "yield": 1, "xp": 50.0, "group": "Gear", "cost": {"hide": 12, "fiber": 10, "wood": 5}, "desc": "Equip on a tamed Utahraptor to ride in 1st/3rd-person [V]!"},
	{"id": "ptera_saddle", "tier": 1, "level": 3, "ep": 6, "yield": 1, "xp": 55.0, "group": "Gear", "cost": {"hide": 16, "fiber": 12, "keratin": 3}, "desc": "Soar across the island on a tamed Pteranodon ([Space] Take Off/Climb, [Ctrl] Land)!"},
	{"id": "hatchery_nest", "tier": 1, "level": 3, "ep": 5, "yield": 1, "xp": 45.0, "group": "Structures", "cost": {"thatch": 14, "fiber": 14, "wood": 8}, "desc": "Breeds nearby tamed pairs naturally (16% spontaneous mutation)."},

	# --- TIER 2: REFINING FORGE, METAL TOOLS/WEAPONS, ARMOR & SADDLES (Lv 4–5) ---
	{"id": "forge", "tier": 2, "level": 4, "ep": 6, "yield": 1, "xp": 65.0, "group": "Structures", "cost": {"stone": 20, "flint": 8, "hide": 6, "wood": 10}, "desc": "Smelts Raw Metal Ore + Wood into Refined Metal Ingots [E]!"},
	{"id": "metal_pick", "tier": 2, "level": 4, "ep": 5, "yield": 1, "xp": 60.0, "group": "Tools", "cost": {"metal_ingot": 4, "wood": 4, "hide": 4}, "desc": "3.0x Metal Ore, Flint, Crystal, Meat & Mutagen harvesting yield!"},
	{"id": "metal_hatchet", "tier": 2, "level": 4, "ep": 5, "yield": 1, "xp": 60.0, "group": "Tools", "cost": {"metal_ingot": 4, "wood": 4, "hide": 4}, "desc": "3.2x Wood, Stone, Hide & Keratin harvesting yield + 34 melee dmg!"},
	{"id": "metal_spear", "tier": 2, "level": 4, "ep": 6, "yield": 1, "xp": 65.0, "group": "Tools", "cost": {"metal_ingot": 5, "wood": 6, "hide": 4}, "desc": "Forged Iron Pike — 4.8m reach & 62 armor-piercing melee damage!"},
	{"id": "ceratops_saddle", "tier": 2, "level": 4, "ep": 6, "yield": 1, "xp": 60.0, "group": "Gear", "cost": {"hide": 18, "fiber": 14, "wood": 8}, "desc": "Equip on a tamed Pachyrhinos to ride & harvest berries/trees at scale!"},
	{"id": "stego_saddle", "tier": 2, "level": 4, "ep": 6, "yield": 1, "xp": 62.0, "group": "Gear", "cost": {"hide": 20, "fiber": 14, "wood": 10}, "desc": "Equip on a tamed Stegosaurus to sweep-harvest massive Berries, Thatch & Wood!"},
	{"id": "ankylo_saddle", "tier": 2, "level": 4, "ep": 7, "yield": 1, "xp": 68.0, "group": "Gear", "cost": {"hide": 22, "fiber": 14, "metal_ingot": 4}, "desc": "Equip on a tamed Ankylosaurus to shatter Metal Ore, Crystal & Flint veins!"},

	{"id": "scale_armor", "tier": 2, "level": 5, "ep": 7, "yield": 1, "xp": 75.0, "group": "Gear", "cost": {"metal_ingot": 8, "keratin": 8, "hide": 16}, "desc": "Keratin-Iron Scale Cuirass (-60% incoming player damage)!"},
	{"id": "crossbow", "tier": 2, "level": 5, "ep": 7, "yield": 1, "xp": 80.0, "group": "Tools", "cost": {"metal_ingot": 6, "wood": 10, "fiber": 12}, "desc": "High-velocity iron crossbow — 2.2x Torpor (136) with Tranq Arrows!"},
	{"id": "rhino_saddle", "tier": 2, "level": 5, "ep": 7, "yield": 1, "xp": 78.0, "group": "Gear", "cost": {"hide": 24, "fiber": 16, "metal_ingot": 5}, "desc": "Equip on a tamed Woolly Rhino for unstoppable momentum horn-charges!"},
	{"id": "spino_saddle", "tier": 2, "level": 5, "ep": 9, "yield": 1, "xp": 95.0, "group": "Gear", "cost": {"hide": 32, "fiber": 22, "metal_ingot": 8}, "desc": "Equip on a tamed Spinosaurus for rapid swimming & aquatic apex combat!"},
	{"id": "rex_saddle", "tier": 2, "level": 5, "ep": 9, "yield": 1, "xp": 95.0, "group": "Gear", "cost": {"hide": 32, "fiber": 20, "metal_ingot": 8}, "desc": "Heavy war-saddle allowing you to ride a tamed Tyrannus Rex!"},
	{"id": "brachio_saddle", "tier": 2, "level": 5, "ep": 10, "yield": 1, "xp": 105.0, "group": "Gear", "cost": {"hide": 38, "fiber": 26, "wood": 18, "metal_ingot": 8}, "desc": "High-withers sauropod saddle — harvest upper tree canopies & unleash Seismic Forelimb Stomps [RMB]!"},

	# --- TIER 3: BIO-TECH DIRECTED EVOLUTION & APEX TRANQ RIFLE (Lv 6+) ---
	{"id": "longneck_rifle", "tier": 3, "level": 6, "ep": 9, "yield": 1, "xp": 110.0, "group": "Tools", "cost": {"metal_ingot": 12, "wood": 8, "crystal": 4}, "desc": "Precision longarm that fires Bio-Tranq Darts (245 Torpor per shot!)."},
	{"id": "tranq_dart", "tier": 3, "level": 6, "ep": 5, "yield": 3, "xp": 35.0, "group": "Ammo", "cost": {"metal_ingot": 2, "narcotic": 2, "crystal": 1}, "desc": "High-potency Bio-Tranq Darts for Longneck Rifle (3× bundle)."},
	{"id": "gene_crucible", "tier": 3, "level": 6, "ep": 12, "yield": 1, "xp": 150.0, "group": "Structures", "cost": {"metal_ingot": 10, "crystal": 6, "hide": 12, "stone": 16}, "desc": "Tier-3 Bio-Tech Lab! Lock parent genes & inject Mutagen Catalysts to evolve physical 3D organs, abilities & mythic coats!"},
]

var player_level := 1
var player_xp := 0.0
var engram_points := BASE_LV1_EP
var player_stat_points := 0
var player_stats: Dictionary = {"health": 0, "stamina": 0, "weight": 0, "speed": 0}
var _cached_carry_weight := 0.0
var _weight_cache_dirty := true
var unlocked_engrams: Dictionary = {}
var inventory: Dictionary = {}
var stolen_egg_queue: Array[Dictionary] = []
var death_keep_inventory := true
var user_settings: Dictionary = {
	"mouse_sens": 1.0,
	"invert_y": false,
	"base_fov": 75.0,
	"fullscreen": false,
	"master_vol": 1.0,
	"sfx_vol": 1.0,
	"ambience_vol": 1.0,
	"dev_hotkey_f9": true,
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_user_settings()
	reset_new_game()

func load_user_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(active_settings_cfg_path) == OK:
		user_settings["mouse_sens"] = clampf(float(cfg.get_value("controls", "mouse_sens", 1.0)), 0.30, 2.50)
		user_settings["invert_y"] = bool(cfg.get_value("controls", "invert_y", false))
		user_settings["base_fov"] = clampf(float(cfg.get_value("video", "base_fov", 75.0)), 60.0, 105.0)
		user_settings["fullscreen"] = bool(cfg.get_value("video", "fullscreen", false))
		user_settings["master_vol"] = clampf(float(cfg.get_value("audio", "master_vol", 1.0)), 0.0, 1.5)
		user_settings["sfx_vol"] = clampf(float(cfg.get_value("audio", "sfx_vol", 1.0)), 0.0, 1.5)
		user_settings["ambience_vol"] = clampf(float(cfg.get_value("audio", "ambience_vol", 1.0)), 0.0, 1.5)
		user_settings["dev_hotkey_f9"] = bool(cfg.get_value("gameplay", "dev_hotkey_f9", true))
	apply_user_settings()

func save_user_settings() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "mouse_sens", float(user_settings["mouse_sens"]))
	cfg.set_value("controls", "invert_y", bool(user_settings["invert_y"]))
	cfg.set_value("video", "base_fov", float(user_settings["base_fov"]))
	cfg.set_value("video", "fullscreen", bool(user_settings["fullscreen"]))
	cfg.set_value("audio", "master_vol", float(user_settings["master_vol"]))
	cfg.set_value("audio", "sfx_vol", float(user_settings["sfx_vol"]))
	cfg.set_value("audio", "ambience_vol", float(user_settings["ambience_vol"]))
	cfg.set_value("gameplay", "dev_hotkey_f9", bool(user_settings["dev_hotkey_f9"]))
	apply_user_settings()
	return cfg.save(active_settings_cfg_path) == OK

func apply_user_settings() -> void:
	if SoundFX and SoundFX.has_method("set_volumes"):
		SoundFX.set_volumes(
			float(user_settings.get("master_vol", 1.0)),
			float(user_settings.get("sfx_vol", 1.0)),
			float(user_settings.get("ambience_vol", 1.0))
		)
	if DisplayServer.get_name() != "headless":
		var want_fs := bool(user_settings.get("fullscreen", false))
		var cur_mode := DisplayServer.window_get_mode()
		if want_fs and cur_mode != DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif not want_fs and cur_mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func start_fresh_expedition(world: Node3D, survivor: Node3D, keep_inv_mode := true) -> void:
	if is_instance_valid(survivor) and survivor.has_method("dismount") and survivor.get("mounted_dino") != null:
		survivor.call("dismount")
	reset_new_game()
	death_keep_inventory = keep_inv_mode
	if is_instance_valid(world):
		if world.has_method("reset_all_depleted_resources"):
			world.call("reset_all_depleted_resources")
		world.set("time_of_day", 0.28)
		world.set("active_bed_node", null)
		world.set("discovered_relics", {})
		world.set("has_custom_waypoint", false)
		if "fog_explored" in world:
			(world.get("fog_explored") as PackedByteArray).fill(0)
			world.set("map_fog_dirty", true)
		for st in world.get_tree().get_nodes_in_group("structures"):
			if st is Node3D and str(st.get_meta("struct_id", "")) != "explorer_chest":
				(st.get_parent() as Node).remove_child(st)
				st.queue_free()
		for dp in world.get_tree().get_nodes_in_group("death_packs"):
			if dp is Node3D:
				(dp.get_parent() as Node).remove_child(dp)
				dp.queue_free()
		for eg in world.get_tree().get_nodes_in_group("eggs"):
			if eg is Node3D:
				(eg.get_parent() as Node).remove_child(eg)
				eg.queue_free()
		for cr in world.get_tree().get_nodes_in_group("creatures"):
			if cr is Node3D:
				(cr.get_parent() as Node).remove_child(cr)
				cr.queue_free()
		for chest in world.get_tree().get_nodes_in_group("explorer_caches"):
			chest.set_meta("opened", false)
			var sign_lbl := chest.get_node_or_null("StationSign") as Label3D
			if sign_lbl:
				sign_lbl.text = "📜 Ancient Explorer Relic\n[E] Inspect & Claim"
				sign_lbl.modulate = Color("#ffe38f")
		if world.has_method("spawn_initial_wildlife"):
			world.call("spawn_initial_wildlife")
		if world.has_method("reveal_fog_around"):
			world.call("reveal_fog_around", Vector3(0.0, 3.2, 26.0), 72.0)
	if is_instance_valid(survivor):
		if survivor.has_method("_sync_player_stats_from_gamestate"):
			survivor.call("_sync_player_stats_from_gamestate")
		var sy := float(world.call("elevation", 0.0, 26.0)) + 0.30 if (is_instance_valid(world) and world.has_method("elevation")) else 3.4
		survivor.global_position = Vector3(0.0, sy, 26.0)
		survivor.velocity = Vector3.ZERO
		survivor.set("yaw", 0.0)
		survivor.set("pitch", -0.06)
		survivor.set("health", float(survivor.get("max_health")))
		survivor.set("stamina", float(survivor.get("max_stamina")))
		survivor.set("hunger", 100.0)
		var starter_hb: Array[String] = ["", "", "", "", "", "", "", "cooked_meat"]
		survivor.set("hotbar", starter_hb)
		if survivor.has_method("select_hotbar_slot"):
			survivor.call("select_hotbar_slot", 0)

func reset_new_game() -> void:
	player_level = 1
	player_xp = 0.0
	engram_points = BASE_LV1_EP
	player_stat_points = 0
	player_stats = {"health": 0, "stamina": 0, "weight": 0, "speed": 0}
	_weight_cache_dirty = true
	unlocked_engrams.clear()
	stolen_egg_queue.clear()
	for free_id: String in STARTER_FREE_ENGRAMS:
		unlocked_engrams[free_id] = true
	inventory = {
		"cooked_meat": 3,
	}
	engrams_changed.emit()
	player_stats_changed.emit()
	inventory_changed.emit()

func total_earned_ep() -> int:
	return BASE_LV1_EP + (player_level - 1) * EP_PER_LEVEL

func xp_for_next_level() -> float:
	return 70.0 + float(player_level - 1) * 55.0

func grant_xp(amount: float) -> void:
	if amount <= 0.0:
		return
	player_xp += amount
	survivor_xp_earned.emit(amount)
	while player_xp >= xp_for_next_level():
		player_xp -= xp_for_next_level()
		player_level += 1
		engram_points += EP_PER_LEVEL
		player_stat_points += 1
		level_up.emit(player_level)
		engrams_changed.emit()
		player_stats_changed.emit()
		toast_requested.emit("LEVEL UP! Lv %d  (+1 Stat Point & +%d Engram Points — Open [Tab] to upgrade Stats & Unlocks!)" % [player_level, EP_PER_LEVEL])

func get_recipe(recipe_id: String) -> Dictionary:
	for r: Dictionary in RECIPES:
		if str(r["id"]) == recipe_id:
			return r
	return {}

func is_engram_unlocked(recipe_id: String) -> bool:
	return bool(unlocked_engrams.get(recipe_id, false))

func can_unlock_engram(recipe_id: String) -> bool:
	if is_engram_unlocked(recipe_id):
		return false
	var r := get_recipe(recipe_id)
	if r.is_empty():
		return false
	if player_level < int(r["level"]):
		return false
	return engram_points >= int(r.get("ep", 0))

func unlock_engram(recipe_id: String, silent := false) -> bool:
	if is_engram_unlocked(recipe_id):
		return true
	var r := get_recipe(recipe_id)
	if r.is_empty() or player_level < int(r["level"]):
		return false
	var ep_cost := int(r.get("ep", 0))
	if engram_points < ep_cost:
		if not silent:
			toast_requested.emit("Need %d Engram Points (Have %d EP) — Level up to earn more!" % [ep_cost, engram_points])
		return false
	engram_points -= ep_cost
	unlocked_engrams[recipe_id] = true
	engrams_changed.emit()
	if not silent and ITEM_INFO.has(recipe_id):
		toast_requested.emit("Unlocked Engram: %s!" % str(ITEM_INFO[recipe_id]["name"]))
	return true

func unlock_all_available_engrams() -> void:
	for r: Dictionary in RECIPES:
		var rid := str(r["id"])
		if player_level >= int(r["level"]):
			unlocked_engrams[rid] = true
	engrams_changed.emit()

func respec_engrams() -> void:
	unlocked_engrams.clear()
	for free_id: String in STARTER_FREE_ENGRAMS:
		unlocked_engrams[free_id] = true
	engram_points = total_earned_ep()
	player_stats = {"health": 0, "stamina": 0, "weight": 0, "speed": 0}
	player_stat_points = maxi(0, player_level - 1)
	engrams_changed.emit()
	player_stats_changed.emit()
	toast_requested.emit("Mindwipe Respec Complete! Refunded %d Stat Points & %d Engram Points." % [player_stat_points, engram_points])

func get_player_max_health() -> float:
	return BASE_PLAYER_HP + float(int(player_stats.get("health", 0))) * HP_PER_STAT_POINT

func get_player_max_stamina() -> float:
	return BASE_PLAYER_STAM + float(int(player_stats.get("stamina", 0))) * STAM_PER_STAT_POINT

func get_player_max_weight() -> float:
	return BASE_PLAYER_WEIGHT + float(int(player_stats.get("weight", 0))) * WEIGHT_PER_STAT_POINT

func get_player_speed_multiplier() -> float:
	return 1.0 + float(int(player_stats.get("speed", 0))) * SPEED_PER_STAT_POINT

func get_item_weight(item_id: String) -> float:
	if ITEM_WEIGHTS.has(item_id):
		return float(ITEM_WEIGHTS[item_id])
	var cat := str(ITEM_INFO.get(item_id, {}).get("cat", "Resource"))
	if cat == "Structure":
		return 2.5
	elif cat in ["Tool", "Saddle", "Armor"]:
		return 2.0
	return 0.20

func get_current_carry_weight() -> float:
	if _weight_cache_dirty:
		var tot := 0.0
		for k: String in inventory.keys():
			var cnt := int(inventory[k])
			if cnt > 0:
				tot += float(cnt) * get_item_weight(k)
		_cached_carry_weight = tot
		_weight_cache_dirty = false
	return _cached_carry_weight

func is_overencumbered() -> bool:
	return get_current_carry_weight() > get_player_max_weight() + 0.01

func get_encumbrance_speed_factor() -> float:
	var max_w := maxf(1.0, get_player_max_weight())
	var cur_w := get_current_carry_weight()
	if cur_w <= max_w + 0.01:
		return 1.0
	var over_ratio := (cur_w - max_w) / max_w
	return clampf(lerpf(0.76, 0.25, over_ratio / 0.60), 0.25, 0.76)

func spend_player_stat_point(stat_key: String) -> bool:
	if player_stat_points <= 0 or not (stat_key in ["health", "stamina", "weight", "speed"]):
		return false
	player_stat_points -= 1
	player_stats[stat_key] = int(player_stats.get(stat_key, 0)) + 1
	SoundFX.play_2d("ui_click", -3.0, 1.25)
	player_stats_changed.emit()
	return true

func get_armor_damage_multiplier() -> float:
	if count_item("scale_armor") > 0:
		return 0.40 # 60% damage reduction!
	if count_item("hide_armor") > 0:
		return 0.65 # 35% damage reduction!
	return 1.0

func count_item(item_id: String) -> int:
	return int(inventory.get(item_id, 0))

func add_item(item_id: String, amount: int, silent := false) -> void:
	if amount <= 0: return
	var new_tot := count_item(item_id) + amount
	inventory[item_id] = new_tot
	_weight_cache_dirty = true
	inventory_changed.emit()
	if not silent and ITEM_INFO.has(item_id):
		item_collected.emit(item_id, amount, new_tot)

func remove_item(item_id: String, amount: int) -> bool:
	var cur := count_item(item_id)
	if cur < amount: return false
	var left := cur - amount
	if left <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = left
	_weight_cache_dirty = true
	inventory_changed.emit()
	return true

func push_stolen_egg(egg_dna: Dictionary, silent := false) -> void:
	stolen_egg_queue.append(egg_dna.duplicate(true))
	add_item("wild_chimera_egg", 1, silent)

func pop_stolen_egg() -> Dictionary:
	if stolen_egg_queue.size() > 0:
		var out: Dictionary = stolen_egg_queue[0]
		stolen_egg_queue.remove_at(0)
		return out
	# Fallback if wild_chimera_egg was granted directly via Researcher Kit [F9]
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var fallback := Genome.create_wild("raptor", 12, rng)
	var mut_pool := Genome.MUTATION_CATALOG.keys()
	if mut_pool.size() > 0:
		var mk := str(mut_pool[rng.randi() % mut_pool.size()])
		var muts: Array[String] = [mk]
		fallback["mutations"] = muts
		fallback["mutation_count"] = 1
	return fallback

func max_craftable_batches(recipe: Dictionary) -> int:
	if not is_engram_unlocked(str(recipe["id"])):
		return 0
	if player_level < int(recipe["level"]):
		return 0
	var cost: Dictionary = recipe["cost"]
	var best := 9999
	for req_id: String in cost.keys():
		var need := maxi(1, int(cost[req_id]))
		best = mini(best, count_item(req_id) / need)
	return 0 if best == 9999 else best

func can_craft(recipe: Dictionary) -> bool:
	return max_craftable_batches(recipe) >= 1

func craft_recipe(recipe_id: String, batches := 1) -> bool:
	var r := get_recipe(recipe_id)
	if r.is_empty():
		return false
	# Auto-unlock if it costs 0 EP, otherwise require unlocked engram
	if not is_engram_unlocked(recipe_id):
		if int(r.get("ep", 0)) == 0 and player_level >= int(r["level"]):
			unlocked_engrams[recipe_id] = true
		else:
			return false
	var avail := max_craftable_batches(r)
	var actual := mini(batches, avail)
	if actual <= 0:
		return false
	var cost: Dictionary = r["cost"]
	for req_id: String in cost.keys():
		remove_item(req_id, int(cost[req_id]) * actual)
	add_item(recipe_id, int(r["yield"]) * actual)
	grant_xp(float(r["xp"]) * float(actual))
	return true

func get_structure_refund(struct_id: String) -> Dictionary:
	var rec := get_recipe(struct_id)
	if rec.is_empty():
		return {}
	var yld := maxi(1, int(rec.get("yield", 1)))
	var cost: Dictionary = rec.get("cost", {})
	var refund := {}
	for req_id: String in cost.keys():
		var per_unit := maxi(1, int(round(float(cost[req_id]) / float(yld))))
		refund[req_id] = per_unit
	return refund

# ==============================================================================
# FULL WORLD SAVE & LOAD SYSTEM (3 SAVE SLOTS IN user://)
# ==============================================================================
func save_path_for_slot(slot_idx: int) -> String:
	if slot_idx == 0:
		return "%s_autosave.json" % active_save_prefix
	return "%s_slot_%d.json" % [active_save_prefix, clampi(slot_idx, 1, 3)]

func find_most_recent_save_slot() -> int:
	var best_slot := -1
	var best_unix := -1
	var best_ts := ""
	for s_i in range(0, 4):
		var sum := get_save_slot_summary(s_i)
		if not bool(sum.get("exists", false)):
			continue
		var u_t := int(sum.get("unix_time", 0))
		var ts := str(sum.get("timestamp", ""))
		if best_slot == -1 or u_t > best_unix or (u_t == best_unix and ts > best_ts):
			best_slot = s_i
			best_unix = u_t
			best_ts = ts
	return best_slot

func serialize_dna(dna: Dictionary) -> Dictionary:
	var out := dna.duplicate(true)
	if out.has("coat") and out["coat"] is Dictionary:
		var coat: Dictionary = (out["coat"] as Dictionary).duplicate()
		for ck: String in ["primary", "underbelly", "pattern_col", "biolum_col"]:
			if coat.has(ck) and coat[ck] is Color:
				coat[ck] = "#" + (coat[ck] as Color).to_html(false)
		out["coat"] = coat
	return out

func deserialize_dna(raw: Dictionary) -> Dictionary:
	var out := raw.duplicate(true)
	if out.has("coat") and out["coat"] is Dictionary:
		var coat: Dictionary = (out["coat"] as Dictionary).duplicate()
		for ck: String in ["primary", "underbelly", "pattern_col", "biolum_col"]:
			if coat.has(ck) and coat[ck] is String:
				coat[ck] = Color(str(coat[ck]))
		out["coat"] = coat
	var typed_muts: Array[String] = []
	for m in out.get("mutations", []):
		typed_muts.append(str(m))
	out["mutations"] = typed_muts
	if out.has("dino_xp"):
		out["dino_xp"] = float(out["dino_xp"])
	if out.has("unspent_points"):
		out["unspent_points"] = int(out["unspent_points"])
	if out.has("tamed_levels"):
		out["tamed_levels"] = int(out["tamed_levels"])
	return out

func get_save_slot_summary(slot_idx: int) -> Dictionary:
	var path := save_path_for_slot(slot_idx)
	if not FileAccess.file_exists(path):
		return {"exists": false, "slot": slot_idx}
	var f := FileAccess.open(path, FileAccess.READ)
	if not f:
		return {"exists": false, "slot": slot_idx}
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary) or not (parsed as Dictionary).has("meta"):
		return {"exists": false, "slot": slot_idx}
	var meta: Dictionary = (parsed as Dictionary)["meta"]
	meta["exists"] = true
	meta["slot"] = slot_idx
	return meta

func save_game_to_slot(slot_idx: int, world: Node3D, survivor: Node3D, is_autosave := false) -> bool:
	if not is_instance_valid(world) or not is_instance_valid(survivor):
		return false

	# Collect player-placed structures (including per-chest stored items & hinged door states!)
	var saved_structs := []
	if "active_bed_node" in world:
		world.set("active_bed_node", null)
	for st in world.get_tree().get_nodes_in_group("structures"):
		if not (st is Node3D): continue
		var sid := str(st.get_meta("struct_id", ""))
		if sid.is_empty() or sid == "explorer_chest": continue
		var n3 := st as Node3D
		var s_pos_v := n3.global_position
		var s_rot_v := n3.rotation
		if sid == "door" and n3.has_meta("frame_pos"):
			s_pos_v = n3.get_meta("frame_pos")
			s_rot_v = Vector3(0.0, float(n3.get_meta("frame_yaw", n3.rotation.y)), 0.0)
		elif sid == "dino_gate" and n3.has_meta("frame_pos"):
			s_pos_v = n3.get_meta("frame_pos")
			s_rot_v = Vector3(0.0, float(n3.get_meta("frame_yaw", n3.rotation.y)), 0.0)
		var entry := {
			"id": sid,
			"pos": [s_pos_v.x, s_pos_v.y, s_pos_v.z],
			"rot": [s_rot_v.x, s_rot_v.y, s_rot_v.z],
		}
		if sid == "storage_box":
			entry["chest_inv"] = (n3.get_meta("chest_inv", {}) as Dictionary).duplicate()
		elif sid == "door":
			entry["door_open"] = bool(n3.get_meta("door_open", false))
		elif sid == "dino_gate":
			entry["gate_open"] = bool(n3.get_meta("gate_open", false))
		elif sid == "cabin_bed":
			entry["is_active_bed"] = bool(n3.get_meta("is_active_bed", false))
		elif sid == "feeding_trough":
			entry["trough_food"] = int(n3.get_meta("trough_food", 0))
		elif sid == "standing_torch":
			entry["torch_lit"] = bool(n3.get_meta("torch_lit", true))
		saved_structs.append(entry)

	# Collect Lost Expedition Death-Packs (Survival Mode)
	var saved_death_packs := []
	for dp in world.get_tree().get_nodes_in_group("death_packs"):
		if not (dp is Node3D): continue
		var d3 := dp as Node3D
		saved_death_packs.append({
			"pos": [d3.global_position.x, d3.global_position.y, d3.global_position.z],
			"pack_inv": (d3.get_meta("pack_inv", {}) as Dictionary).duplicate(),
		})

	# Collect incubating eggs
	var saved_eggs := []
	for eg in world.get_tree().get_nodes_in_group("eggs"):
		if not (eg is Node3D): continue
		var e3 := eg as Node3D
		saved_eggs.append({
			"dna": serialize_dna(e3.get_meta("dna", {})),
			"timer": float(e3.get_meta("timer", 10.0)),
			"pos": [e3.global_position.x, e3.global_position.y, e3.global_position.z],
		})

	# Collect all living creatures (both Tamed & Wild!) and track mounted index
	var saved_creatures := []
	var mounted_idx := -1
	var tamed_total := 0
	for c in world.get_tree().get_nodes_in_group("creatures"):
		if not (c is CreatureActor): continue
		var ca := c as CreatureActor
		if ca.is_dead: continue
		if survivor.get("mounted_dino") == ca:
			mounted_idx = saved_creatures.size()
		if ca.is_tamed:
			tamed_total += 1
		saved_creatures.append({
			"dna": serialize_dna(ca.dna),
			"pos": [ca.global_position.x, ca.global_position.y, ca.global_position.z],
			"rot_y": ca.rotation.y,
			"is_tamed": ca.is_tamed,
			"is_saddled": ca.is_saddled,
			"is_unconscious": ca.is_unconscious,
			"is_juvenile": ca.is_juvenile,
			"growth_progress": ca.growth_progress,
			"health": ca.health,
			"stamina": ca.stamina,
			"torpor": ca.torpor,
			"taming_progress": ca.taming_progress,
			"stance": ca.stance,
			"forage_bag": ca.forage_bag.duplicate(),
			"home_pos": [ca.home_pos.x, ca.home_pos.y, ca.home_pos.z],
		})

	var b_name := "Primeval Valley"
	if world.has_method("get_biome_at"):
		b_name = str(world.get_biome_at(survivor.global_position).get("name", b_name))

	var relics_arr := []
	if "discovered_relics" in world:
		for rk in (world.discovered_relics as Dictionary).keys():
			relics_arr.append(str(rk))

	var s_pos := survivor.global_position
	if mounted_idx >= 0 and survivor.get("mounted_dino") != null:
		s_pos = (survivor.get("mounted_dino") as Node3D).global_position

	var payload := {
		"meta": {
			"timestamp": Time.get_datetime_string_from_system(false, true),
			"unix_time": int(Time.get_unix_time_from_system()),
			"level": player_level,
			"biome": b_name,
			"tames": tamed_total,
			"structures": saved_structs.size(),
			"relics": relics_arr.size(),
			"mode": "Explorer" if death_keep_inventory else "Survival",
		},
		"game_state": {
			"player_level": player_level,
			"player_xp": player_xp,
			"engram_points": engram_points,
			"player_stat_points": player_stat_points,
			"player_stats": player_stats.duplicate(),
			"death_keep_inventory": death_keep_inventory,
			"unlocked_engrams": unlocked_engrams,
			"inventory": inventory,
			"stolen_egg_queue": stolen_egg_queue.map(func(ed: Dictionary) -> Dictionary: return serialize_dna(ed)),
		},
		"survivor": {
			"pos": [s_pos.x, s_pos.y, s_pos.z],
			"yaw": float(survivor.get("yaw")),
			"pitch": float(survivor.get("pitch")),
			"health": float(survivor.get("health")),
			"stamina": float(survivor.get("stamina")),
			"hunger": float(survivor.get("hunger")),
			"hotbar": survivor.get("hotbar"),
			"active_slot": int(survivor.get("active_slot")),
			"active_arrow_type": str(survivor.get("active_arrow_type")),
			"third_person_mount": bool(survivor.get("third_person_mount")),
			"mounted_idx": mounted_idx,
		},
		"world": {
			"time_of_day": float(world.get("time_of_day")),
			"discovered_relics": relics_arr,
			"fog_b64": Marshalls.raw_to_base64(world.get("fog_explored") as PackedByteArray) if ("fog_explored" in world) else "",
			"has_waypoint": bool(world.get("has_custom_waypoint")) if ("has_custom_waypoint" in world) else false,
			"waypoint": [(world.get("custom_waypoint") as Vector2).x, (world.get("custom_waypoint") as Vector2).y] if ("custom_waypoint" in world) else [0.0, 0.0],
			"structures": saved_structs,
			"death_packs": saved_death_packs,
			"eggs": saved_eggs,
			"creatures": saved_creatures,
		}
	}

	var f := FileAccess.open(save_path_for_slot(slot_idx), FileAccess.WRITE)
	if not f:
		toast_requested.emit("Failed to write save file!")
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	if is_autosave or slot_idx == 0:
		toast_requested.emit("💾 Expedition Autosaved (%s • Lv %d • %d Tames)" % [b_name, player_level, tamed_total])
	else:
		toast_requested.emit("Game Saved to Slot %d (%s • Lv %d • %d Tames)!" % [slot_idx, b_name, player_level, tamed_total])
	return true

func load_game_from_slot(slot_idx: int, world: Node3D, survivor: Node3D) -> bool:
	var path := save_path_for_slot(slot_idx)
	if not FileAccess.file_exists(path) or not is_instance_valid(world) or not is_instance_valid(survivor):
		toast_requested.emit("Save Slot %d is empty!" % slot_idx)
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if not f:
		return false
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed

	# Dismount cleanly before rebuilding world entities
	if survivor.has_method("dismount") and survivor.get("mounted_dino") != null:
		survivor.dismount()

	# 1. Restore GameState
	var gs: Dictionary = data.get("game_state", {})
	player_level = int(gs.get("player_level", 1))
	player_xp = float(gs.get("player_xp", 0.0))
	engram_points = int(gs.get("engram_points", BASE_LV1_EP))
	death_keep_inventory = bool(gs.get("death_keep_inventory", true))
	player_stats = {"health": 0, "stamina": 0, "weight": 0, "speed": 0}
	if gs.has("player_stats") and gs["player_stats"] is Dictionary:
		var raw_ps: Dictionary = gs["player_stats"]
		for sk: String in ["health", "stamina", "weight", "speed"]:
			player_stats[sk] = maxi(0, int(raw_ps.get(sk, 0)))
		player_stat_points = maxi(0, int(gs.get("player_stat_points", 0)))
	else:
		player_stat_points = maxi(0, player_level - 1)
	unlocked_engrams.clear()
	var saved_eng: Dictionary = gs.get("unlocked_engrams", {})
	for ek in saved_eng.keys():
		if bool(saved_eng[ek]):
			unlocked_engrams[str(ek)] = true
	for free_id: String in STARTER_FREE_ENGRAMS:
		unlocked_engrams[free_id] = true

	inventory.clear()
	var saved_inv: Dictionary = gs.get("inventory", {})
	for ik in saved_inv.keys():
		var cnt := int(saved_inv[ik])
		if cnt > 0:
			inventory[str(ik)] = cnt
	_weight_cache_dirty = true

	stolen_egg_queue.clear()
	for raw_ed in gs.get("stolen_egg_queue", []):
		if raw_ed is Dictionary:
			stolen_egg_queue.append(deserialize_dna(raw_ed))

	# 2. Clear & Restore World Structures, Eggs, Explorer Relics, Map Fog & Creatures
	var w_data: Dictionary = data.get("world", {})
	world.set("time_of_day", float(w_data.get("time_of_day", 0.28)))
	if "fog_explored" in world and str(w_data.get("fog_b64", "")) != "":
		var raw_fog := Marshalls.base64_to_raw(str(w_data["fog_b64"]))
		if raw_fog.size() == (world.get("fog_explored") as PackedByteArray).size():
			world.set("fog_explored", raw_fog)
			world.set("map_fog_dirty", true)
	if "has_custom_waypoint" in world:
		world.set("has_custom_waypoint", bool(w_data.get("has_waypoint", false)))
		var wp_arr: Array = w_data.get("waypoint", [0.0, 0.0])
		if wp_arr.size() >= 2:
			world.set("custom_waypoint", Vector2(float(wp_arr[0]), float(wp_arr[1])))

	if world.has_method("reset_all_depleted_resources"):
		world.call("reset_all_depleted_resources")
	if "active_bed_node" in world:
		world.set("active_bed_node", null)
	for st in world.get_tree().get_nodes_in_group("structures"):
		if not (st is Node3D): continue
		if str(st.get_meta("struct_id", "")) != "explorer_chest":
			(st.get_parent() as Node).remove_child(st)
			st.queue_free()

	for dp in world.get_tree().get_nodes_in_group("death_packs"):
		if dp is Node3D:
			(dp.get_parent() as Node).remove_child(dp)
			dp.queue_free()

	for eg in world.get_tree().get_nodes_in_group("eggs"):
		if eg is Node3D:
			(eg.get_parent() as Node).remove_child(eg)
			eg.queue_free()

	for cr in world.get_tree().get_nodes_in_group("creatures"):
		if cr is Node3D:
			(cr.get_parent() as Node).remove_child(cr)
			cr.queue_free()

	# Restore Explorer Relic Coffer discovered states
	var relic_map := {}
	for rid in w_data.get("discovered_relics", []):
		relic_map[str(rid)] = true
	world.set("discovered_relics", relic_map)
	for chest in world.get_tree().get_nodes_in_group("explorer_caches"):
		var cid := str(chest.get_meta("relic_id", ""))
		var was_open := relic_map.has(cid)
		chest.set_meta("opened", was_open)
		var sign_lbl := chest.get_node_or_null("StationSign") as Label3D
		if sign_lbl:
			var ctitle := str(chest.get_meta("relic_title", "Explorer Relic"))
			sign_lbl.text = ("✓ %s\n[E] Re-read Note" % ctitle) if was_open else "📜 Ancient Explorer Relic\n[E] Inspect & Claim"
			sign_lbl.modulate = Color("#98f5b8") if was_open else Color("#ffe38f")

	for s_entry: Dictionary in w_data.get("structures", []):
		var p_arr: Array = s_entry["pos"]
		var r_arr: Array = s_entry["rot"]
		var xf := Transform3D(Basis.from_euler(Vector3(float(r_arr[0]), float(r_arr[1]), float(r_arr[2]))),
			Vector3(float(p_arr[0]), float(p_arr[1]), float(p_arr[2])))
		var sid_l := str(s_entry["id"])
		var placed: Node3D = world.call("place_structure", sid_l, xf)
		if is_instance_valid(placed):
			if sid_l == "storage_box" and s_entry.has("chest_inv"):
				var restored_cinv := {}
				var raw_cinv: Dictionary = s_entry["chest_inv"]
				for ck in raw_cinv.keys():
					var c_cnt := int(raw_cinv[ck])
					if c_cnt > 0:
						restored_cinv[str(ck)] = c_cnt
				placed.set_meta("chest_inv", restored_cinv)
				if world.has_method("update_storage_box_sign"):
					world.call("update_storage_box_sign", placed)
			elif sid_l == "door" and bool(s_entry.get("door_open", false)) and world.has_method("toggle_door"):
				world.call("toggle_door", placed, true)
			elif sid_l == "dino_gate" and bool(s_entry.get("gate_open", false)) and world.has_method("toggle_dino_gate"):
				world.call("toggle_dino_gate", placed, true)
			elif sid_l == "cabin_bed" and bool(s_entry.get("is_active_bed", false)) and world.has_method("set_active_cabin_bed"):
				world.call("set_active_cabin_bed", placed, true)
			elif sid_l == "feeding_trough":
				placed.set_meta("trough_food", int(s_entry.get("trough_food", 0)))
				if world.has_method("update_feeding_trough_sign"):
					world.call("update_feeding_trough_sign", placed)
			elif sid_l == "standing_torch" and not bool(s_entry.get("torch_lit", true)) and world.has_method("set_standing_torch_lit"):
				world.call("set_standing_torch_lit", placed, false)

	for dp_entry: Dictionary in w_data.get("death_packs", []):
		var dp_arr: Array = dp_entry.get("pos", [0.0, 3.0, 0.0])
		var dp_inv: Dictionary = dp_entry.get("pack_inv", {})
		if world.has_method("spawn_death_pack"):
			world.call("spawn_death_pack", Vector3(float(dp_arr[0]), float(dp_arr[1]), float(dp_arr[2])), dp_inv)

	for e_entry: Dictionary in w_data.get("eggs", []):
		var ep_arr: Array = e_entry["pos"]
		world.call("spawn_incubating_egg", deserialize_dna(e_entry["dna"]),
			Vector3(float(ep_arr[0]), float(ep_arr[1]), float(ep_arr[2])), float(e_entry["timer"]))

	var spawned_dinos: Array[CreatureActor] = []
	for c_entry: Dictionary in w_data.get("creatures", []):
		var cp: Array = c_entry["pos"]
		var dino: CreatureActor = world.call("spawn_creature",
			deserialize_dna(c_entry["dna"]),
			Vector3(float(cp[0]), float(cp[1]), float(cp[2])),
			bool(c_entry["is_tamed"]),
			bool(c_entry["is_juvenile"])
		)
		dino.rotation.y = float(c_entry.get("rot_y", 0.0))
		dino.is_saddled = bool(c_entry.get("is_saddled", false))
		dino.is_unconscious = bool(c_entry.get("is_unconscious", false))
		dino.growth_progress = float(c_entry.get("growth_progress", 1.0))
		dino.stance = str(c_entry.get("stance", "follow" if dino.is_tamed else "wild"))
		dino.refresh_visual_dna()
		dino.health = clampf(float(c_entry.get("health", dino.max_hp)), 1.0, dino.max_hp)
		dino.stamina = clampf(float(c_entry.get("stamina", dino.max_stam)), 0.0, dino.max_stam)
		dino.torpor = clampf(float(c_entry.get("torpor", 0.0)), 0.0, dino.max_torp)
		dino.taming_progress = float(c_entry.get("taming_progress", 0.0))
		dino.forage_bag.clear()
		var raw_fbag: Dictionary = c_entry.get("forage_bag", {})
		for fk in raw_fbag.keys():
			var fcnt := int(raw_fbag[fk])
			if fcnt > 0:
				dino.forage_bag[str(fk)] = fcnt
		var hp_arr: Array = c_entry.get("home_pos", [])
		if hp_arr.size() >= 3:
			dino.home_pos = Vector3(float(hp_arr[0]), float(hp_arr[1]), float(hp_arr[2]))
		dino.update_nameplate_text()
		spawned_dinos.append(dino)

	# 3. Restore Survivor State & Mounted Creature
	if survivor.has_method("_sync_player_stats_from_gamestate"):
		survivor.call("_sync_player_stats_from_gamestate")
	var sv: Dictionary = data.get("survivor", {})
	var sp_arr: Array = sv.get("pos", [0.0, 3.5, 26.0])
	survivor.global_position = Vector3(float(sp_arr[0]), float(sp_arr[1]), float(sp_arr[2]))
	survivor.velocity = Vector3.ZERO
	survivor.set("yaw", float(sv.get("yaw", 0.0)))
	survivor.set("pitch", float(sv.get("pitch", -0.06)))
	survivor.set("health", float(sv.get("health", 100.0)))
	survivor.set("stamina", float(sv.get("stamina", 100.0)))
	survivor.set("hunger", float(sv.get("hunger", 100.0)))
	survivor.set("active_arrow_type", str(sv.get("active_arrow_type", "tranq_arrow")))
	survivor.set("third_person_mount", bool(sv.get("third_person_mount", true)))

	var hb_typed: Array[String] = ["", "", "", "", "", "", "", ""]
	var raw_hb: Array = sv.get("hotbar", [])
	for i in range(mini(8, raw_hb.size())):
		hb_typed[i] = str(raw_hb[i])
	survivor.set("hotbar", hb_typed)
	if survivor.has_method("select_hotbar_slot"):
		survivor.call("select_hotbar_slot", int(sv.get("active_slot", 0)))

	var m_idx := int(sv.get("mounted_idx", -1))
	if m_idx >= 0 and m_idx < spawned_dinos.size():
		var target_mount := spawned_dinos[m_idx]
		if target_mount.is_tamed and target_mount.is_saddled and survivor.has_method("mount_creature"):
			survivor.call("mount_creature", target_mount)
			survivor.set("third_person_mount", bool(sv.get("third_person_mount", true)))

	engrams_changed.emit()
	player_stats_changed.emit()
	inventory_changed.emit()
	var slot_lbl := "Autosave" if slot_idx == 0 else "Save Slot %d" % slot_idx
	toast_requested.emit("Loaded %s (Lv %d • %d Dinosaurs Restored)!" % [slot_lbl, player_level, spawned_dinos.size()])
	return true
