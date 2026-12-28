# Changelog

## Unreleased

### Added

- Tagged the playable baseline as `v0.2` in local Git. Excluded Godot caches, local builds and export credentials.
- Added a seeded headless gameplay suite covering the run loop, targeting, upgrades, low frame rates, defeat and restart.
- Added checks for repeated restarts, health display, signal connections and upgrade costs across multiple purchases.

### Changed

- Extracted the arena, reactor and HUD into separate scenes. Static terrain and reactor drawing commands are now cached independently of combat.
- Moved wave counters, credits, upgrades, pricing and defeat state into a per-run `RunState`. Kept combat timing, rewards and price progression unchanged.
- Moved run stats and a reactor health meter to the top bar. Status messages, upgrades and restart now appear along the bottom, leaving the left enemy path visible. The HUD refreshes on gameplay events.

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
