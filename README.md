# Gravity Gardner

A cozy 2D planetary farming game built with **Godot 4.7**, where you tend a pumpkin garden on a continuously spinning mini-planet while braving disorienting gravity storms.

## Overview

In **Gravity Gardner**, you walk around the surface of a rotating planet to plant, water, harvest, and sell pumpkins. As the planet spins—and occasionally surges or reverses during storms—you must manage your crops, expand your farmland, and unlock upgrades to reach the target goal of **$200**.

## Gameplay & Mechanics

### Farming Loop
1. **Buy Seeds (`B`)**: Stand at the market stall to purchase a pack of **5 seeds** for **1 coin**.
2. **Plant (`P`)**: Stand in the garden zone to plant seeds (5 seeds per land plot).
3. **Fetch Water (`F`)**: Pick up the water bucket (`E`) and fill it at the well.
4. **Water Crops (`O`)**: Water planted crops before they wilt. Even if a plant starts wilting, watering it in time can still save it.
5. **Harvest (`H`)**: Pick ripe pumpkins before they spoil:
   - **Ripe Pumpkin**: Sells for **1.0 coin**.
   - **Oversize / Rotten Pumpkin**: If left too long, pumpkins become oversize and sell for **0.2 coins** before rotting away completely.
6. **Sell (`V`)**: Bring harvested pumpkins back to the market stall to sell them.

### Storms & Planet Physics
- **Spinning Planet**: The planet rotates continuously with subtle wobble and periodic speed surges.
- **Gravity Storms**: Every 30–60 seconds, a storm hits after a short warning (`1.5s`). Storms can:
  - **Rotate your movement controls** (by 90°, 180°, or 270°).
  - **Reverse the planet's spin direction**.
  - **Dry out soil** on growing/waving plants, forcing you to re-water them quickly.

### Progression & Diamond Rewards
- **Expand Land (`N`)**: Buy additional garden plots at the market stall for **10 coins** each (up to 180° of the planet's surface).
- **Diamond Milestones**: Every **5 good pumpkins** sold grants **+0.1 Diamonds**, unlocking permanent upgrades:
  - **0.8 Diamonds — Bigger Bucket**: One water fill covers 2 lands at once.
  - **1.2 Diamonds — Strong Arms**: Carry up to 10 pumpkins at once (up from 5).
  - **1.6 Diamonds — Double Planting**: Plant 2 lands (10 plants) with a single `P` press.

## Controls

| Key / Input | Action |
| :--- | :--- |
| `W` `A` `S` `D` | Walk around the planet |
| `E` | Pick up / Drop / Store items |
| `B` | Buy 5 seeds (at market stall) |
| `V` | Sell pumpkins (at market stall) |
| `N` | Buy land (at market stall) |
| `P` | Plant seeds (in garden) |
| `F` | Fill water bucket (at well) |
| `O` | Water a land plot (in garden) |
| `H` | Harvest pumpkins |
| `C` | Toggle camera (Farmer / Whole Planet) |
| `Mouse Wheel` | Zoom camera |

## Running the Project

1. Download and open **Godot Engine 4.7** (Forward Plus renderer).
2. Click **Import** and select `project.godot` in the repository root.
3. Press **F5** (or click **Run Project**) to launch from the loading screen / main menu (`res://scenes/ui/loading_screen.tscn`).

## Project Structure

```text
├── assets/          # Art, fonts, shaders, music, and SFX
├── autoload/        # Global singletons (Events, GameState)
├── data/            # Crop and upgrade data resources
├── scenes/          # Godot scenes (main, farming, world, UI)
│   ├── farming/     # Plant, market stall, well, and button scenes
│   ├── main/        # Main gameplay scene and managers
│   ├── ui/          # Main menu, HUD, pause menu, end screen, popups
│   └── world/       # Planet, gardener, and moon scenes
├── scripts/         # GDScript logic organized by domain
│   ├── audio/       # Audio manager and footstep SFX
│   ├── farming/     # Plant lifecycle, watering, market, and interaction
│   ├── ui/          # HUD, compass, diamond bar, menus, and key guide
│   ├── vfx/         # Storm visual effects
│   └── world/       # Planet rotation, camera, gardener movement, storms
└── project.godot    # Engine configuration and input mappings
```
