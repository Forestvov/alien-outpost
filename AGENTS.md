# Alien Outpost contributor guide

Alien Outpost is the working title of a single-player tower defense, roguelite and incremental game for Steam on PC. The player protects a crashed ship on an unknown planet. The audience is international. Use ShredDead as a reference for progression. Create original characters, mechanics, interfaces and art. Aim for stylized isometric 3D, acid colors, a dark lunar landscape and absurd science fiction humor. Confirm major changes to the concept with the owner. See [design](docs/DESIGN.md) for the playable loop and tuning.

## Current project

- The playable baseline is tagged `v0.2`. The default 0.10.8 incremental expedition inherits the 0.6.4 classic scene. See [CHANGELOG.md](CHANGELOG.md) for completed work and [ROADMAP.md](ROADMAP.md) for the remaining steps.
- Use Godot 4.8 Standard and typed GDScript. The current development machine is a MacBook Pro with M3 Pro and 18 GB RAM. The project uses the compatibility renderer, a 1280 × 720 viewport and `canvas_items` stretching.
- Open `project.godot` and run the project with F5. The entry point is `res://launch.tscn`. Its launcher owns the language, display preferences and three slots. It sets the chosen path before adding `res://expedition.tscn`. Use F6 on `main.tscn` for classic mode. `scripts/main.gd` connects the scenes, schedules spawns and coordinates restart and end-of-frame decisions.
- `world/arena.tscn` owns spawn positions, the crashed ship, defenses and active combat nodes. Keep the enemy and projectile layers at the arena origin. All positions use arena-local coordinates. `world/reactor.gd` retains the reactor name internally and owns hull HP, repairs and damage events.
- `combat/` contains typed enemy, turret and projectile scenes. `Arena.advance()` resolves queued blasts and persistent weapon fields, moves enemies, attempts fire and advances projectiles in that order. Keep a single simulation clock. An enemy death awards one kill, while removal without death awards none. Projectiles hold direct target references and sample damage at impact.
- `combat/synergies.gd` queues elemental reactions on contact and resolves them after projectiles. Track cold separately from generic slow. Keep reaction damage independent of the label budget in `visuals/reaction_fx.gd`. Read the current loadout and run totals only when opening `ui/synergy_guide.gd`. Exercise the `--synergies` load scenario after changing interactions.
- `combat/chain.gd` owns delayed damage. Keep the queue independent of rendering limits. `visuals/combat_fx.gd` draws temporary particles and owns the camera offset. `audio/combat_audio.gd` gates one-shot playback. Preserve the mapping between the defense catalog and weapon cues. Keep WAV sources and Godot import sidecars together.
- `combat/encounters.gd` owns boss casts, interrupts and disabled sockets. `run/transmissions.gd` owns the independent event bag, offers and active modifiers. Start an offer only at a wave boundary. Route hull costs through `Reactor.pay()` and keep damage reactions separate from payments.
- `ui/run_report.gd` reads actual HP and armor loss by slot, reaction totals and remaining damage at defeat. Keep the sum equal to the arena total. Preserve the optional records section when editing profiles.
- `run/run_state.gd` owns the current wave, kills, credits, upgrades and defeat state. Use its `price()` and `purchase()` methods. Resolve defeat and wave advancement after processing all shots for the frame.
- `ui/expedition_hud.gd` arranges the expedition controls, short messages and event banner. The bottom rail owns the only persistent balance display. Keep the four-square shortcut drawer and Esc priority covered by the windowed UI and launcher tests.
- `ui/hud.tscn` displays event-driven stats and emits purchase and restart requests. Connect signals once in `_ready()`. Restart reuses the scenes and clears runtime data.
- Enemy and defense stats are typed resources in `data/`. `run/wave_director.gd` selects core wave members. `run/defenses.gd` owns 12 sockets and upgrade rules. Keep instant attacks in `combat/special_fire.gd` and short-lived visual markers in `combat/feedback.gd`.
- `data/defenses/evolution.gd` maps each defense kind to two forms. Store the choice on the active turret. Projectiles retain their launch form. Keep special impacts in `combat/evolved_impacts.gd` and timed zones in `combat/fields.gd`. The selection cards and battle models share `visuals/evolution_models.gd`.
- `run/modules.gd` owns temporary choices. Keep research programs separate from the arena's combined skill list. `progression/fauna.gd` owns lifetime samples and mutations. Apply mutations on spawn. Preserve the numeric species IDs used by the profile.
- `visuals/stage.gd` maps arena coordinates to procedural meshes under an orthographic camera. The 3D layer is skipped in headless mode. Combat still uses pixel distances. Preserve this mapping when editing visuals.
- See [art direction and sources](docs/ART.md) for the illustration, procedural models and screen-space ink pass. Keep the ship mount and barrel constants in `visuals/models.gd` aligned with the visual muzzle in the arena. Use the windowed art checks in the README for camera, pad and animation changes.
- `progression/research.gd` stores the local profile. Keep persistent IDs stable. Never use the player's profile for automated tests. Set the profile path before adding a game instance to the tree, or use the disposable launch flag below.

## Expedition rules

- Read [the campaign guide](docs/EXPEDITION.md). The user approved voluntary trials, continuous farming, population controls, material tiers and five prestiges. `scripts/expedition.gd` coordinates these systems through the inherited arena. Classic quota rules only apply in `scripts/main.gd`.
- Configure material IDs and drop tables in `data/expedition/materials.gd`, research in `blueprints.gd` and trial rosters in `assaults.gd`. Use the enemy resource drop key. Route every mixed payment through `Wallet.pay()`. The existing credits property is a view of the salvage balance. Never award loot for emergency cleanup.
- Keep chart parents and coordinates in `data/expedition/routes.gd` and economic requirements in `blueprints.gd`. `Growth` owns discovery and purchase checks. Draw only discovered IDs. In the expedition, B selects the crawler on the T chart. Keep lure controls and species shortcuts in `ui/population.gd`. Only classic mode constructs a laboratory.
- Keep the species order in `blueprints.gd` aligned with `Fauna.SPECIES`. Snapshot vitality and trophy ranks on farm and lure spawns. Rare variants use a separate resource and drop table for the same combat kind. Check the density and material comparisons in `tests/pacing.gd` after changing the economy.
- Placeable weapons branch at III. The classic cap is III and the expedition cap is V. Use `Turret.can_upgrade()` for manual and automatic eligibility. A pending form stops both paths. Preserve the checkpoint tuple and keep previews and arena geometry on the same model builder.
- `expedition/prestige.gd` owns eligibility and the transfer preview. Revalidate it at confirmation. Keep ordinary technology and weapon selections separate from permanent core purchases. Preserve optional history keys for version 2 checkpoints. Test preview cancellation, resuming after transfer and the final rank cap.
- Expedition research is irreversible during the cycle. Ignore lower settings on legacy saves. Use `Growth.quote()` for cumulative prices. Recheck mixed costs before bulk purchases. Keep group spacing, species shares, escorts and capacity in `expedition/population.gd`. Only passive packs get escorts.
- `expedition/protocols.gd` owns exchange, weapon modifier choices, paid construction and hybrid options. Keep protocol actions on K. Place the first gun manually. Persist protocol choices and the generation counter. Use the same simulation steps at every speed and stop on a mode change or overload.
- Gate targeted lures and trophy hunting on trial clears. Keep the saved target separate from passive weights. A captain replaces one lure spawn within the cap. Only post-boss farm captains pay triple loot. Consume `Defenses.free_upgrade` on a successful manual grade increase. Keep the factory and initial build independent.
- `expedition/migration.gd` sets passive pack formations and runs the separate six-event farm bag. Stop effects on cleanup, trial entry and prestige. Keep the pack index and next event clock in the v2 checkpoint. Lure captains use the victory bonus independently of farm bounties.
- Preserve the original eight turret IDs and 16 forms. The expedition adds kinds 8–13 and forms 17–28. `combat/advanced_fire.gd` handles the six new families, flight lifetimes and infection chains. Keep persistent effects in `combat/fields.gd` and account for damage by slot. Both preview and gameplay call `Models.gun()`.
- Keep English expedition messages in `ui/english.gd`. Translate display values, keeping IDs and stored names language-independent. The launcher retains the original expedition file as slot one. Only the first slot imports classic discoveries.
- Keep save validation and the checkpoint schema synchronized. Use an empty checkpoint path or a unique disposable path before adding a test scene. Run the expedition, pacing, campaign and windowed control suites after changes. Keep the v1 profile intact.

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
"$GODOT" --headless --path . --script res://tests/demo.gd
"$GODOT" --headless --path . --script res://tests/demo.gd -- --no-profile
"$GODOT" --windowed --resolution 1280x720 --path . --script res://tests/demo.gd -- --no-profile
"$GODOT" --windowed --resolution 960x540 --path . --script res://tests/demo.gd -- --no-profile
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd -- --advanced --expedition
"$GODOT" --headless --path . --script res://tests/expedition.gd
"$GODOT" --headless --path . --script res://tests/campaign.gd
"$GODOT" --headless --path . --script res://tests/pacing.gd
"$GODOT" --windowed --resolution 1280x720 --path . --script res://tests/expedition_ui.gd
"$GODOT" --windowed --resolution 960x540 --path . --script res://tests/expedition_ui.gd
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd -- --synergies --expedition
"$GODOT" --headless --path . --script res://tests/gameplay.gd
"$GODOT" --headless --path . --script res://tests/progression.gd
"$GODOT" --headless --path . --script res://tests/arsenal.gd
"$GODOT" --headless --path . --script res://tests/combat_feedback.gd
"$GODOT" --headless --path . --script res://tests/evolutions.gd
"$GODOT" --headless --path . --script res://tests/synergies.gd
"$GODOT" --headless --path . --script res://tests/delivery.gd
"$GODOT" --headless --path . --script res://tests/encounters.gd
"$GODOT" --headless --path . --script res://tests/transmissions.gd
"$GODOT" --headless --path . --script res://tests/presentation.gd
"$GODOT" --headless --path . --script res://tests/art.gd
"$GODOT" --headless --path . --fixed-fps 60 --quit-after 600 -- --no-profile --play
```

Check the gameplay summary and inspect the output for script and resource errors. The last command checks startup only. For gameplay changes, exercise the relevant [regression cases](ROADMAP.md#classic-regression-checklist). For combat performance work, follow the [load test procedure](README.md#measure-combat-load). For evolution changes, include the `--evolved` load scenario. For visual changes, run with a window and inspect layering, readability, input and resizing. Report the engine version, checks run and anything left unverified.
