# Alien Outpost contributor guide

Alien Outpost is the working title of a commercial isometric tower defense and survival game with roguelite progression planned for Steam on PC. The audience is international. Use ShredDead as a reference for perspective and readability. Develop an original visual identity. The next milestone is a playable vertical slice in 4–6 weeks.

## Current project

- The playable baseline is tagged `v0.2`. The 0.3 migration is underway. See [CHANGELOG.md](CHANGELOG.md) for completed work and [ROADMAP.md](ROADMAP.md) for the remaining steps.
- Use Godot 4.8 Standard and typed GDScript. The current development machine is a MacBook Pro with M3 Pro and 18 GB RAM. The project uses the compatibility renderer, a 1280 × 720 viewport and `canvas_items` stretching.
- Open `project.godot` and run the project with F5. The entry point is `res://main.tscn`. `scripts/main.gd` connects the scenes, schedules spawns and coordinates restart and end-of-frame decisions.
- `world/arena.tscn` owns the ground, spawn positions, reactor, turret and active combat nodes. Keep the enemy and projectile layers at the arena origin. All positions use arena-local coordinates. `world/reactor.gd` owns reactor HP and damage events.
- `combat/` contains typed enemy, turret and projectile scenes. `Arena.advance()` moves enemies, attempts fire and advances projectiles in that order. Keep a single simulation clock. An enemy death awards one kill, while removal without death awards none. Projectiles hold direct target references and sample damage at impact.
- `run/run_state.gd` owns the current wave, kills, credits, upgrades and defeat state. Use its `price()` and `purchase()` methods. Resolve defeat and wave advancement after processing all shots for the frame.
- `ui/hud.tscn` displays event-driven stats and emits purchase and restart requests. Connect signals once in `_ready()`. Restart reuses the scenes and clears runtime data.
- The arena looks isometric. Movement, range checks and hits currently use 2D pixel coordinates. Changing the distance model changes balance.

## Working agreement

- Discuss work with the owner in Russian. Write code, comments and technical documentation in English. Keep the existing Russian UI usable and prepare new player-facing text for translation.
- The owner approved the 0.3 migration plan. Work in small, independently testable steps. Keep the game playable between steps.
- Keep balance changes, bug fixes and structural changes separate. Call out any intentional change to gameplay.
- Check compatibility with the project's Godot version. Do not silently upgrade the engine, renderer or project format. Obtain approval before adding paid dependencies.
- Update the changelog after meaningful changes, the roadmap when scope or progress changes and the README when setup or controls change. Keep this guide aligned with the actual entry point.

## Implementation conventions

- Use feature folders. Keep a scene and its script together. Use `snake_case` for files, variables and methods, `PascalCase` for named classes and `UPPER_SNAKE_CASE` for constants.
- Type parameters, returns, state and collections. Use `:=` where the inferred type is concrete. Prefer typed objects over dictionaries with string keys for runtime entities.
- Give each system one owner. Use direct calls for commands and signals for events such as reactor damage and purchases. Keep HUD and effects free of gameplay decisions. Introduce shared infrastructure only for a demonstrated need.
- Treat shared `.tres` definitions as read-only. Keep current HP, cooldowns and upgrade levels on the active instance or run. A restart must not mutate future runs.
- Avoid repeated target searches per projectile and rebuilding static terrain every frame. Measure frame time and object counts under load before adopting pooling, spatial indexing or batching.
- Keep Godot UID sidecars with their scripts. Never hand-edit or commit generated `.godot/` caches. Use the editor for moving referenced assets and check scene paths afterwards.
- Use AI to speed up prototyping, asset iteration and testing. Review generated work, record asset origins and check commercial usage rights before shipping.

## Verification

Run from the project root with `GODOT` set to the Godot executable. On this Mac the current path is `$HOME/Downloads/Godot.app/Contents/MacOS/Godot`.

```sh
"$GODOT" --version
"$GODOT" --headless --path . --script res://tests/gameplay.gd
"$GODOT" --headless --path . --fixed-fps 60 --quit-after 600
```

Check the gameplay summary and inspect the output for script and resource errors. The last command checks startup only. For gameplay changes, exercise the relevant [regression cases](ROADMAP.md#regression-checklist). For combat performance work, follow the [load test procedure](README.md#measure-combat-load). For visual changes, run with a window and inspect layering, readability, input and resizing. Report the engine version, checks run and anything left unverified.
