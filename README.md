 🌱 Gravity Gardener

> *"Tend a garden that won't stand still."*

**Gravity Gardener** is a cozy, fast-paced 2D farming management game built in **Godot 4** for a 48-hour game jam (Theme: **Out of Control**). You play as a tiny gardener walking around the perimeter of a spinning pocket planet—planting, watering, harvesting, and upgrading while the world keeps turning beneath your feet and your movement axes constantly shift.

---

 ✨ Core Gameplay & "Out of Control" Mechanics

- **Shifting Control Axes:** A fixed, non-rotating camera watches a circular planet. As you walk around the perimeter, your orientation flips—pressing **Right** at the top walks clockwise, pressing **Right** at the bottom walks counter-clockwise, and on the sides **Up/Down** move you along the horizon. Follow the floating **Compass Arrow** above the gardener's head to keep your bearings.
- **Spinning World & Sun/Shadow Zones:** The planet rotates continuously, carrying your crops, well, and market stall in and out of the warm sunlit half where standard crops grow.
- **Self-Growing & Overgrowth:** Crops grow automatically across 4 stages (*Seed → Sprout → Ripe → Overgrown*). Leave them too long and they wilt or spread across your path.
- **Unpredictable Storms:** Periodic storms shake the camera, darken the sky, whip up wind particles, and temporarily surge or reverse the planet's spin.

---

 🥕 Crops & Upgrades

 Crops
| Crop | Growth Speed | Value | Special Behavior |
| :--- | :--- | :--- | :--- |
| **Radish** | Fast (~10s) | Low | Reliable quick harvest in sunlight |
| **Pumpkin** | Slow (~18s) | High | Spreads to neighboring spots if left overgrown |
| **Glow Bloom** | Medium (~14s) | Medium | Grows in the shadow half, but has a short ripe window |

 Market Upgrades
- **Faster Boots:** Increase movement speed around the planet.
- **Big Watering Can:** Carry more water between trips to the Well.
- **Heavy Anchor:** Slow down the planet's base rotation speed.
- **Bigger Planet:** Unlock larger, faster-spinning stages with higher target earnings.

---

 🎮 Controls

| Action | Keys |
| :--- | :--- |
| **Walk Around Planet** | `W A S D` or `Arrow Keys` (projected onto the planet's tangent) |
| **Plant / Water / Harvest / Interact** | `Space` / `E` / `Left Click` (context-sensitive) |
| **Pause / Menu** | `Esc` or top-right **Pause** button |

---

 🛠️ Tech Stack & Project Structure

- **Engine:** Godot 4.x (GDScript)
- **Visual Style:** Stylized 2D with a custom spherical globe illusion shader, blended day/night sky backdrop, contact shadows, and particle effects.

```text
gravity-gardner/
├── assets/
│   ├── art/           # Planet, gardener, crops (4 stages), buildings, and UI icons
│   ├── audio/         # Looping ambient music & gameplay SFX (.mp3)
│   └── shaders/       # 2D circular globe & day/night lighting shaders
├── autoload/          # Global Events bus & GameState
├── scenes/
│   ├── farming/       # Plant, Well, and Market Stall scenes
│   ├── main/          # Main gameplay scene, Storm VFX, and AudioManager
│   ├── ui/            # Loading screen, Main Menu, HUD, Upgrade Menu, End Screen
│   └── world/         # Spinning Planet & Gardener scenes
└── scripts/           # Gameplay, UI, VFX, and audio controllers
