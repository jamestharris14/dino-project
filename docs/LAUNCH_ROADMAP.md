# Chimera Wild — AAA Launch-Readiness Roadmap & Bookmarked Backlog

## Completed — Milestone 1: Front-Door Shell, Living Ecosystem & 3D Homestead Art
- [x] **1.1 3D Scenic Main Menu, Tabbed PC Settings, Staged Loading Screen & Rolling Autosave**
  - Scenic orbiting 3D title camera overlooking Crystal Falls & wandering megafauna, bespoke obsidian-slate & burnished-gold architectural navigation blades, custom anti-aliased vector iconography, and slide-out **New Expedition** (Explorer vs. Survival Death-Pack ruleset) & **Load Expedition** drawers.
  - Staged loading screen progress overlay, rolling 4-minute Autosave (`chimera_wild_autosave.json`), two-column `[Esc]` Pause Archive menu, and 4-tab PC Settings (`user://chimera_settings.cfg`: Controls, Display & Graphics, Audio, and Gameplay).
- [x] **1.2 Foundation-Suppressed Resource Regeneration & Wildlife Respawn Director**
  - Depleted trees, boulders, metal/sulfur veins, crystal outcrops, berry shrubs, reeds, and giant ferns regenerate on natural timers—automatically suppressed within `22 m` of player structures so flora/rocks never sprout inside cabins or paddocks.
  - Regional biome wildlife spawner budgets maintain living herbivore/carnivore populations off-camera (`>= 75 m` from player, `>= 38 m` from bases) and respawn slain Regional Alpha Champions on cooldown.
- [x] **1.3 Sculpted Blender 3D Homestead & Workstation Asset Kit (`art/homestead_structures.glb`)**
  - Custom sculpted 3D meshes replacing primitive placeholders for all 18 building pieces and workstations (`Foundation`, `Wall`, `WindowWall`, `Doorway`, `Door`, `Roof`, `Ramp`, `Fence`, `DinoGateframe`, `DinoGateLeft`, `DinoGateRight`, `Campfire`, `StandingTorch`, `CabinBed`, `FeedingTrough`, `HatcheryNest`, `Forge`, and `GeneCrucible`).

---

## Bookmarked for Future Implementation

### Milestone 2 — Combat "Game Feel" (Juice), Hold-to-Draw Ranged & Tactical Creature AI
1. **Hold-to-Draw Bow & Weapon Reload Cycles**
   - Hold `[LMB]` to draw bowstring tension (scaling arrow speed, damage, and torpor, with visible string pull & subtle zoom); dedicated mechanical reload animations for Iron Crossbow and Precision Longneck Rifle.
2. **Impact Particle VFX, Hit-Stop & Camera Micro-Shake**
   - `GPUParticles3D` bursts for wood splinters, stone/flint sparks, crystal shards, blood/venom splashes, heavy pike/club hit-stop frames, and subtle camera tremor on nearby Rex footsteps or Brachiosaurus seismic stomps.
3. **Local Obstacle Avoidance & High-Torpor Flee Behavior**
   - Multi-ray steering so wild predators flank around boulders, cliffs, and cabin corners rather than snagging.
   - **Torpor-Flee AI:** Wild creatures reaching `~75%` Torpor attempt to break off and flee before passing out—making Bolas, terrain corralling, and mounted pursuit tactical.
4. **Rebindable Keymap Editor**
   - Interactive key-remapping tab inside Settings for keyboard & mouse buttons.

### Milestone 3 — Environmental Survival: Temperature, Dynamic Weather, Shelter & Durability
1. **Biome Temperature & Indoor Shelter Buff (`Sheltered`)**
   - Cold exposure on Frostpeak Glacial Massif (offset by torches, campfires, Hide/Thermal armor, indoor roofed cabins, or riding an insulating **Woolly Rhino**) and volcanic heat drain near Mount Ignis magma channels.
2. **Dynamic Weather System**
   - Smooth transitions between Clear Skies, Tropical Rainstorms, Dense Spore-Mist, Ashfall, and Alpine Blizzards affecting fog, ambient audio, and temperature.
3. **Time-Respecting Gear Durability & One-Click Repair**
   - Generous tool/weapon/armor wear bars with inexpensive (`25%` cost) one-click repairs in `[Tab]` so mid-tier materials stay rewarding throughout long campaigns.

### Milestone 4 — Audio Identity, Endgame Capstone & Codebase Modularization
1. **Adaptive Exploration/Combat Music & Species Vocalizations**
   - Layered ambient dawn/biome exploration motifs, dynamic Alpha combat percussion stingers, and distinct species calls (e.g., valley-echoing Brachiosaurus bellows, Raptor pack chirps, Spinosaurus roars).
2. **`[J]` Explorer Codex, Mutation Bestiary & Apex Chimera Boss Trial**
   - Persistent journal for re-reading all 8 discovered Explorer Field Notes, tracking tamed species & all 10 engineered 3D mutations, plus an endgame **Apex Sanctuary Altar** where offering trophies from all 3 Regional Alphas summons a multi-phase Mythic Chimera Boss Trial for your bred dinosaur squad.
3. **HUD Vector Icon Pass & Script Modularization**
   - Extend `MenuUIKit` custom vector icons across all in-game HUD overlays and split `valley_world.gd` / `hud_and_menus.gd` into focused subsystem scripts (`terrain_generator.gd`, `structure_system.gd`, `wildlife_director.gd`, `hud_overlay.gd`, `terminal_ui.gd`).
