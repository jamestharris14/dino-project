# Chimera Wild (Godot 4.7+ / 4.8)

A solo-first prehistoric-mythic survival, active dinosaur taming, sculpted homestead building, and Tier-3 selective gene-editing / directed-mutation game built in **Godot 4.7+ / 4.8** (Forward+ / Jolt Physics).

## Cloning & Playing on Any Windows PC

1. **Install Godot 4.8 or 4.7+ (Standard 64-bit Windows):**
   - Download `Godot_v4.8-stable_win64.exe.zip` (or `Godot_v4.7.2-stable_win64.exe`) from https://godotengine.org/download into your `Downloads` or `Desktop` folder (or add `godot` to your `PATH`).
2. **Clone the Repository:**
   ```powershell
   git clone https://github.com/jamestharris14/dino-project.git Chimera-Wild
   cd Chimera-Wild
   ```
3. **Launch:**
   - Double-click **`Play_Chimera_Wild.cmd`** (auto-detects the newest Godot 4.7+ / 4.8 binary, automatically extracts `Godot_v4*win64*.zip` if still zipped, imports all `.glb` 3D dinosaur & homestead meshes on first run, and launches into the 3D Scenic Title Menu), or open `project.godot` in Godot 4.7+ / 4.8 and press **F5**.
4. **Syncing Between PCs:**
   - Before switching machines: `git add -A ; git commit -m "Progress update" ; git push`
   - On the other machine: `git pull`
   - *(Optional)* Local expedition save slots live in `%APPDATA%\Godot\app_userdata\Chimera Wild\`.

## Core Controls
- **WASD / Shift / Space / Ctrl:** Move / Sprint / Jump (Swim or Fly Up) / Crouch (Swim or Fly Down)
- **Mouse Wheel:** Cycle Hotbar `[1–8]`, or Rotate Held Homestead Structure (`90°` snap-grid / `15°` free-angle furniture & stations)
- **Left Mouse (LMB):** Gather resources, melee attack, throw Bola, fire Bow / Crossbow / Longneck Rifle, place structure, or attack/harvest while mounted
- **Right Mouse (RMB):** Aim Bow & Rifle, zoom Optical DNA Monocular, toggle Building Placement Outline off/on without switching hotbar slots, or trigger your mount's **Mutation Ability**
- **E:** Interact (gather bushes & flint cobble beds, craft 1 selected recipe in Inventory, tame unconscious dinosaurs, imprint juveniles, equip saddles, mount/dismount, open doors & double dino gates, sleep/bind Cabin Bed, stock Feeding Trough, use Campfire / Forge / Hatchery / Supply Chest / Tier-3 Gene Crucible, raid wild egg nests, or recover Lost Supply Packs)
- **F:** Open **Tamed Companion Sheet** (allocate Dino Level-Up Points, set custom nickname, switch stances including **Forage**, and collect saddlebag loot)
- **Tab / I:** Open **Survivor Terminal** (Survivor Stat Upgrades, Slot-Grid Backpack & Crafting Workbench)
- **K:** Open **Engram Unlocks Matrix**
- **M:** Open **Interactive Topographic Explorer Map** (Fog-of-War, Custom Waypoints & Live Tame/Unconscious Tracker)
- **V (or C) while mounted:** Toggle **3rd-Person Orbit Camera** <-> **1st-Person Saddle Camera**
- **R:** Swap Bow/Crossbow ammo (`Tranq Arrow` <-> `Stone Arrow`), or rotate structure `90°`
- **T / J / U / G / ; :** Pack Whistles (Target Follow/Stay, All Follow, All Stay, Attack Target, All Passive)
- **Esc:** Pause Menu, Expedition Save/Load Archives & Tabbed PC Settings (`F5` Quick-Save / `F8` Quick-Load / `F10` Cycle Graphics Preset)

## Development Roadmap
See `docs/LAUNCH_ROADMAP.md` for completed milestones and the bookmarked AAA launch-readiness backlog.
