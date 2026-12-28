# Alien Outpost roadmap

**Status** — Steps 1–4 are complete. Step 5 covers data-driven variants, waves and upgrades. Art direction and setting decisions are deferred. The week ranges, content counts and performance scenarios below are planning estimates.

**Vertical slice goal** — Within 4–6 weeks, a first-time player should be able to read an attack, choose a defense, see how that choice affects survival and want to try a different build. Focus on one polished arena and a short, complete run.

## Baseline at `v0.2`

| File | Role and implications |
| --- | --- |
| `project.godot` | Godot 4.8, compatibility renderer, 1280 × 720, entry scene `main.tscn`. |
| `main.tscn` | One scripted `Node2D`. No saved child scenes. |
| `scripts/main.gd` | 304 lines covering the HUD, run state, simulation, upgrades, reset and procedural rendering. |
| `scripts/main.gd.uid` | Script identity. Preserve it when extracting features. |
| `README.md` | Russian launch notes and a 0.1 label. Reconcile the version and setup notes during the approved migration. |
| `.godot/` | Generated editor metadata and caches. Exclude from version control. |

The small loop is useful as a reference. There are no separate art assets, saved gameplay definitions, automated tests or export presets in this snapshot. No Git working tree was detected.

### Risks worth addressing first

1. **Run lifecycle.** In `_process`, wave advancement can run after defeat. Button callbacks can still spend credits after the simulation stops. Make defeat terminal until restart. Keep one source for prices shared by purchases and the HUD.
2. **Target lifetime and cost.** Each shot scans the enemy array for a random ID every frame. With E enemies and P shots, lookup work can reach O(E × P) per frame. Use a typed target reference, check validity and living state, and award the kill once. Keep the simple nearest-enemy scan on firing attempts until profiling justifies more.
3. **Hit detection.** Current shots move a full step and test only the endpoint. Clamp travel to the target with `move_toward` and retain the existing hit radius. Test a large frame step.
4. **Rendering.** Every active frame rebuilds all 144 ground diamonds, redraws all enemies and rewrites HUD strings. Give static ground its own draw pass and refresh HUD values only on changes.
5. **Coordinates.** Only the ground uses a diamond projection. Preserve current combat distances, spawn coordinates and reactor position in 0.3. Separate the gameplay origin, weapon pivot and muzzle. Center the range preview on the gameplay origin. Revisit grid-space distances before adding placement.

## Proposed 0.3 structure

Keep the current entry paths. Create each folder when its first feature lands. The tree shows representative files.

```text
res://
  project.godot
  main.tscn
  scripts/main.gd                  # Wire scenes and coordinate run lifecycle
  run/
    run_state.gd                   # Credits, upgrade levels and run phase
    wave_director.gd               # Spawn cadence, composition and kill quota
    upgrades.gd                    # Price, affordability and purchase rules
  world/
    arena.tscn + arena.gd          # Static ground, spawn points and actor layer
    reactor.tscn + reactor.gd      # HP, damage events and base appearance
  combat/
    enemy.tscn + enemy.gd
    turret.tscn + turret.gd
    projectile.tscn + projectile.gd
  ui/
    hud.tscn + hud.gd
  data/
    enemies/                       # EnemyDefinition script and .tres variants
    turrets/                       # TurretDefinition and variants
    waves/                         # WaveDefinition and progression rules
    upgrades/                      # UpgradeDefinition and price progression
  art/                             # Terrain, base, enemies and weapons
  effects/                         # Muzzle flash and hit scenes
  tests/                           # Headless behavior and load scenarios
```

Use the main scene to connect the HUD, run state and arena. The wave director requests spawns. The arena tracks living enemies. A turret selects a target and launches a projectile. The enemy emits one death event. Main forwards it to the economy and wave director. HUD buttons request purchases, and the HUD observes the result. Effects consume shot and impact events without changing damage.

## Migration to 0.3 — weeks 1–2

The local `v0.2` tag preserves the original gameplay. The same 49 assertions produced six failures before step 2 and zero afterwards on Godot 4.8 stable.

Step 3 moved the HUD away from the left spawn path. The expanded suite passed 81 checks. A separate comparison with commit `7305f09` matched run stats, timers and enemy and shot array hashes across 35,195 simulation steps in three seeded scenarios, including upgrades and low frame rates. Windowed checks covered the 1280 × 720 layout and simulated clicks at 960 × 540. During a 120-frame sample, Godot invoked the arena and reactor draw callbacks once each.

| Step | Work | Acceptance check |
| --- | --- | --- |
| 1. Capture the baseline | Preserve a recoverable 0.2 snapshot. Add a repeatable headless scenario and record the current visuals. Document the failing cases separately. | Reproduce the baseline and known failures before changing logic. |
| 2. Fix isolated defects | Guard purchases after defeat, prioritize defeat over wave advancement, remove the unused timer, clamp projectile travel and align the range preview. | Each fix has a focused check. No changes to prices, fire rate or wave progression. |
| 3. Extract presentation and state | Move the HUD, terrain and reactor into scenes. Centralize reset and upgrade prices. Keep the procedural visuals as a fallback. | Restart twice without duplicate signals, stale actors, retained upgrades or orphaned effects. |
| 4. Extract combat | Move enemy, turret and projectile behavior into typed scenes. Keep attack timing and shot resolution order explicit. Replace random ID lookups. | A lost target cancels its shots. Two lethal hits yield one reward. Compare equal-load frame times before and after. |
| 5. Separate content from behavior | Move base stats, wave scaling and upgrade rules into typed Resources. Supply baseline presets plus one fast alien and one slower, heavier turret for a test encounter. | Swap variants by reference without editing the main loop. The original preset still passes baseline checks. |
| 6. Prove the art pipeline | Build one original terrain sample, a layered reactor and a turret with a fixed mount, rotating weapon and muzzle marker. Trigger short muzzle flashes and impact effects. | Aim from all sides, fire from the visible muzzle and show impact at the hit point. No change to damage timing. |

For the first art pass, use the existing 72 × 36 tile footprint, consistent lighting, ground-level sprite anchors and depth sorting by the foot point. Check enemies passing in front of and behind the reactor. Keep the reactor core, weapon direction and hit feedback legible at 1280 × 720. Review the sample before generating a full asset set.

**0.3 exit criteria** — All six checks pass in Godot 4.8. The baseline run remains playable, alternate definitions work in a test encounter, and performance measurements and remaining issues are recorded. Free placement, persistent progression and Steam integration are outside this milestone.

### Step 4 measurements

All 93 gameplay checks passed on Godot 4.8 stable. A separate comparison with `f884cb1` matched run stats, timers and combat state hashes for 34,695 steps at 60 and 15 Hz. The comparison seeded each spawn independently because removing random IDs changed how many random numbers each spawn consumes.

The [load test](README.md#measure-combat-load) ran sequentially on an M3 Pro using the compatibility renderer at 1280 × 720. The baseline used the same scenario with its original dictionary interface. Each pair below gives the baseline followed by step 4. The normal scenario peaked at one shot and the burst scenario at 25. Node counts returned to their starting levels after restart, 22 before and 25 after adding the turret and two actor layers.

| Enemies | Extra shots per burst | Mean simulation step, µs | Mean windowed frame, ms | Windowed p95, ms |
| ---: | ---: | ---: | ---: | ---: |
| 50 | 0 | 17.9 → 18.3 | 7.06 → 3.43 | 8.32 → 4.93 |
| 100 | 0 | 34.6 → 36.0 | 10.95 → 3.59 | 13.99 → 4.65 |
| 200 | 0 | 68.4 → 70.8 | 6.95 → 6.27 | 7.19 → 7.66 |
| 50 | 24 | 36.9 → 26.4 | 6.96 → 3.14 | 7.91 → 4.44 |
| 100 | 24 | 68.7 → 43.6 | 8.73 → 3.86 | 13.80 → 5.99 |
| 200 | 24 | 132.0 → 78.2 | 8.47 → 6.71 | 20.88 → 7.87 |

Simulation time fell under bursts and rose slightly with one turret. Windowed measurements varied across runs. For example, an earlier 200-enemy normal trial measured 16.80 → 6.75 ms. A separate cleanup check paired 4,000 lethal shots against 2,000 enemies across ten restarts. Each enemy awarded one kill and each reset returned to 25 nodes with zero orphan nodes. Treat these short samples as local observations. Recheck sustained play and target PC builds before setting frame budgets.

## Regression checklist

- Start with 100 HP, 0 credits, wave 1, damage 1 and range 310. The first spawn is due after one second. Enemies approach from four sides.
- Select the closest enemy strictly inside range. Attempt fire every 0.55 seconds. Preserve shot speed 620 px/s and hit distance below 16 px. The baseline uses the current damage upgrade at impact.
- Check a shot starting 20 px from a stationary target at simulation steps of 1/60 s and 1/15 s. Both should hit once. Verify cleanup if another shot kills the target first.
- Award 5 credits per kill. Advance after 8 kills and then 16 more. Reset the per-wave count. Keep surviving enemies and continuous spawning across transitions.
- Reject unaffordable purchases. With 60 credits, buy damage for 35 and range for 25. Expect 0 credits, damage 2, range 345 and next prices 50 and 55.
- Destroy the reactor on the same frame as the final kill of a wave. Keep the defeat message and block further purchases and spawns. Restart twice and compare against a fresh run.
- In a window, inspect range alignment, UI at multiple sizes, depth order, aiming and effect cleanup. Profile the same seeded encounter on the same machine at 50, 100 and 200 active enemies. Record frame time, peak live shots and node count after restart. Separate headless logic checks from rendering measurements.

## Vertical slice after 0.3

| Window | Deliverable | Playtest question |
| --- | --- | --- |
| Week 3 | One mixed encounter sequence with readable enemy roles, two selectable weapon options and meaningful mid-run upgrade choices. | Can players explain which threat led them to change their build? |
| Week 4 | Cohesive arena, reactor damage feedback, effects, sound cues, English UI alongside Russian, a clear end state and quick retry. Prepare a standalone PC build. | Can a new player complete or lose a run and restart without coaching? |
| Weeks 5–6 if needed | External playtests, balance, performance tuning, target PC export checks, asset rights review and fixes. | Does a second strategy feel viable, and are frame times stable in the busiest wave? |

After the slice, use playtest results to prioritize placement, persistent progression, new biomes and Steam features. Resolve the working title before public store branding.
