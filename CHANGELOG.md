# Changelog

## 0.7.9

- Validated versioned checkpoints and the read-only classic journal import. Added mouse and keyboard checks, economy regression cases, campaign simulation and expedition profiling.

## 0.7.8

- Measured first purchase and five-minute strategies. Added eight seconds of farm recovery on overload. Exercised all 18 assaults with materials supplied to eligible builds.

## 0.7.7

- Added a discovery-driven material strip, per-pad DPS, rolling rates, a bestiary, achievements, lifetime totals and prestige history.

## 0.7.6

- Implemented five voluntary prestiges with previews, persistent cores, nine permanent upgrades, cumulative mechanics and final free play.

## 0.7.5

- Added three roster-based trials per cycle with optional preview, escalating pressure, interruptible bosses and one-time clearance payouts.

## 0.7.4

- Gated tower families and sockets, connected combat research, added scatter volleys, penetration, drone escorts and renewable barriers.

## 0.7.3

- Added a draggable, zoomable research map with five branches, dependency navigation and level-scaled prices.

## 0.7.2

- Added configurable material and drop tables, a wallet with atomic multi-currency payments, extraction levels and a rolling income display.

## 0.7.1

- Added weighted farm species, reversible intensity controls, mutation ranks, paid unlocks and a population cap.

## 0.7.0

- Added the default expedition scene with continuous farming, manual trials, non-paying emergency evacuation and separate checkpoint saves.

## 0.6.4 — Combat presentation

- Added attack anticipation, impact flashes, species debris, animated blasts and hull ripples. Prioritized boss and hull cues using the existing 14 sounds.
- Separated voluntary hull payments from attack alerts and updated the critical indicator tooltip for shorter volley cycles.

## 0.6.3 — Incoming transmissions

- Added seven optional transmissions with wave modifiers, risky trades and a pausable event panel.

## 0.6.2 — Customs patrol

- Added two new bosses, interruptible attacks, a healing mini-boss and two elite traits.

## 0.6.1 — Special deliveries

- Expanded to 30 modules with weighted tiers, rerolls and boss offers. Added a defeat report with actual damage by pad, synergy totals and persistent bests.

## 0.6.0 — Unlicensed landing

### Added

- Added an illustrated lunar clearing, a parcel courier wreck with drifting exhaust, a crooked parking sign, scattered packages and an original winged parcel emblem.
- Added cel shading, a depth-based outline pass, rounded barrels, eight updated creature designs, a monocled Crater Director and movement tied to the simulation clock.
- Added [art provenance](docs/ART.md), scene captures, procedural mesh checks and windowed projection, mutation, pause and restart checks.

### Changed

- Updated the flight deck, pad buttons, evolution previews, healer icon and defeat message. Moved health markers above the new silhouettes and aligned the muzzle effect with the raised ship cannon.
- Kept tower positions, combat calculations, research IDs, profile format and controls intact. The visual pass takes priority over the previously proposed module update.

## 0.5.2 — Weapon synergies

### Added

- Added Thermal Shock, Conduction, Collapse, Shatter and Napalm Detonation. Each has a distinct flash, combat label, sound cue from the existing bank and per-run damage tally.
- Added burn and chill indicators and a paused guide on C. It identifies tower pairs, checks their reach and stays available after defeat.
- Added 53 synergy checks, two in-engine previews and a 200-enemy stress scenario with all five reactions.

### Changed

- Renamed the burn module to «Дожигатель» to reserve «Термошок» for the reaction. The `smelter` ID, triple burn damage and save format are unchanged.
- In heavy combat, limit ordinary damage numbers in crowded areas while keeping critical and lethal markers. Damage, rewards and counters are independent of these limits.

## 0.5.1 — Tower evolutions

### Added

- Added 16 level-three forms for the eight defenses, each with a distinct weapon model, attack behavior and effect. The choice panel uses the same procedural geometry as the battlefield.
- Added delayed cluster bombs, moving targets for seeker discs, a timed laser, persistent damage zones, gravity, freeze and harpoon pulls.
- Added 53 evolution checks and an evolved 12-tower load test. Added in-engine previews of the choices and combat.

### Changed

- Manual upgrades to level three now open a free choice. Players can postpone with Esc. Gold pad markers identify unclaimed evolutions, including drone upgrades. Calibration stays available after selecting a form.
- Each tower commits independently until restart. Existing prices, level caps, research profiles and the ship gun are unchanged.

## 0.4.0 — Combat feedback

### Added

- Added double direct damage every sixth volley per weapon, a ship charge meter and distinct critical markers. Critical kills trigger up to three blast generations.
- Added independent gun recoil, muzzle flashes, smoke, brass, flying alien fragments, acid splashes, shock waves, camera kick and salvage flying to the ship. Rewards remain immediate.
- Added 14 combat sounds and separate session toggles for sound (S) and shake (V).
- Added 59 combat feedback checks and a repeatable 200-enemy chain stress scenario.

### Changed

- Reduced detail on older effects during mass kills. Visual budgets are separate from damage resolution.
- Kept damage labels clear of the top controls and boss health bar. Existing research profiles remain compatible.

## Earlier prototype — arsenal and xenobiology

### Added

- Added an outer ring of six sockets for 12 total and five new defenses for eight total. Level two unlocks free switching between standard, rapid and long-range fire.
- Added 12 temporary modules. Pick one of up to three after four kills and after each wave.
- Added an illustrated laboratory, lifetime samples, four optional species, three mutation ranks, swarm density controls and a lure.
- Added hit markers and floating numbers for actual damage to armor and health, including lethal hits.
- Added isolated weapon, progression, visual feedback and profile compatibility checks in `tests/arsenal.gd`.

### Changed

- Shortened early spawn intervals. Extra species, mutations and denser waves are opt-in. Larger enemies pay more salvage.
- Added terrain grain, cracks, metal wear, directional shadows, new silhouettes and hit reactions.
- Extended version 1 profiles with optional laboratory settings. Normal window close keeps collected samples without awarding defeat points.

## Crash-site prototype

### Added

- Added six construction pads, three upgradeable defenses, three alien species and the Crater Director boss every fifth wave.
- Added a 24-node research graph with six branches, switchable modes, active and automatic abilities, defeat rewards and local profile persistence.
- Added a procedural 3D crash site, ship, rotating weapons, animated creatures, attack flashes and impact effects. The orthographic presentation shares the existing 2D simulation.
- Added isolated progression tests and a disposable profile flag.

### Changed

- The protected target is now a crashed ship. Its hull uses the existing reactor health component.
- Wave composition, spawn pacing and HP scaling now reflect the extra defenses. Attackers stop at the hull. The ship retains its original damage, range, firing cadence and upgrade prices.
- The HUD now provides construction, a boss health bar, research, a defeat summary and a new-run action. Construction and research pause the simulation.

## 0.3 migration — steps 1–4

### Added

- Tagged the playable baseline as `v0.2` in local Git. Excluded Godot caches, local builds and export credentials.
- Added a seeded headless gameplay suite covering the run loop, targeting, upgrades, low frame rates, defeat and restart.
- Added checks for repeated restarts, health display, signal connections and upgrade costs across multiple purchases.
- Added combat checks for attack timing, target removal, weapon range and cleanup. Added a reproducible load test for 50, 100 and 200 active enemies.

### Changed

- Extracted the arena, reactor and HUD into separate scenes. Static terrain and reactor drawing commands are now cached independently of combat.
- Moved wave counters, credits, upgrades, pricing and defeat state into a per-run `RunState`. Kept combat timing, rewards and price progression unchanged.
- Moved run stats and a reactor health meter to the top bar. Status messages, upgrades and restart now appear along the bottom, leaving the left enemy path visible. The HUD refreshes on gameplay events.
- Extracted enemies, the turret and projectiles into typed scenes. The arena runs their updates in order and reuses drawing commands as actors move.
- Removed random enemy IDs and per-shot array searches. Projectiles reference their targets directly. Removing the ID draw changes the spawn sequence for an old random seed. Spawn rules and combat balance are unchanged.

### Fixed

- Disabled both upgrade buttons on defeat and guarded their callbacks. Restart restores both buttons.
- Kept defeat as the final state when the reactor falls on the last kill of a wave.
- Clamped projectile travel to the target to prevent overshooting at low frame rates.
- Centered the range preview on the same origin used for targeting.
- Removed the unused wave timer that carried over between runs.

### Documentation

- Added contributor guidance, a review of the playable prototype and a 0.3 migration plan with vertical slice milestones.

## 0.2 — playable baseline

This is the team's working version. The supplied README and script header identify 0.1. No version history was available to establish which features first appeared in 0.2. This section records observed behavior without assigning a release date.

### Existing features

- A procedurally drawn 12 × 12 isometric arena and a central reactor with 100 HP.
- Aliens approaching from four sides, attacking the reactor and growing stronger across waves.
- Automatic nearest-target selection and homing shots from the base.
- Five credits per kill, purchasable damage and range upgrades, and waves advanced by kill count.
- A Russian HUD, game over and restart.

### Issues at the time of capture

- Upgrade purchases can spend credits and replace the status message after defeat.
- A wave transition can overwrite the defeat message on the same frame.
- At low frame rates a shot can pass its target repeatedly without hitting it.
- The range indicator is centered 20 pixels above the point used to select targets.
- The unused wave timer keeps its value across restarts.
