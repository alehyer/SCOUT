# SCOUT

A 2D spaceship shooter game built with the **Godot Engine** for **Brackeys Game Jam 2025.2**. Pilot your scout ship through sectors to salvage resources, fight alien enemies, and repair the crippled mothership, **The Monarch**.

Play the browser build on itch.io: [hyqk.itch.io/scout](https://hyqk.itch.io/scout)

---

## Gameplay

- **Risk-Reward Sector Runs:** Venture out from **The Monarch** to explore sectors, collect metal scrap and reactor core parts from shipwrecks and asteroids, and return before running out of fuel or hull integrity.
- **Combat & Enemies:** Fight off waves of alien ships and turrets while managing your ship's health, shields, and fuel.
- **Docking & Upgrades:** Dock at The Monarch to repair, refuel, install collected reactor core parts, and equip weapons and defenses.
- **Ranking System:** Earn run ranks from **C** up to **SSS** based on your performance.

---

## Project Structure

```text
SCOUT/
├── Assets/              # Sprites, UI elements, fonts, audio, and warp animations
│   └── warp/            # Warp animation frames
├── Scenes/              # Godot scene files (.tscn) for gameplay, menus, and entities
│   └── Scripts/         # GDScript files (.gd)
├── builds/              # HTML5 / WebAssembly export files
├── project.godot        # Main Godot project configuration
└── export_presets.cfg   # Export configuration presets
```

---

## Getting Started

### Prerequisites
- [Godot Engine 4.x](https://godotengine.org/)

### Running Locally
1. Clone this repository:
   ```bash
   git clone [https://github.com/alehyer/SCOUT.git](https://github.com/alehyer/SCOUT.git)
   ```
2. Open the **Godot Engine** Project Manager.
3. Click **Import**, navigate to the `SCOUT/` folder, and select `project.godot`.
4. Click **Import & Edit**, then press `F5` to run the game.

---

## Built With
- **Engine:** Godot Engine (GDScript & Godot Shading Language)
````[cite: 1]
