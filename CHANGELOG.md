# Changelog

## Unreleased

### Documentation

- Added contributor guidance, a review of the playable prototype and a proposed 0.3 migration with vertical slice milestones. Gameplay, scenes and project settings are unchanged.

## 0.2 — playable baseline

This is the team's working version. The supplied README and script header identify 0.1. No version history was available to establish which features first appeared in 0.2. This section records observed behavior without assigning a release date.

### Existing features

- A procedurally drawn 12 × 12 isometric arena and a central reactor with 100 HP.
- Aliens approaching from four sides, attacking the reactor and growing stronger across waves.
- Automatic nearest-target selection and homing shots from the base.
- Five credits per kill, purchasable damage and range upgrades, and waves advanced by kill count.
- A Russian HUD, game over and restart.

### Known issues

- Upgrade purchases can spend credits and replace the status message after defeat.
- A wave transition can overwrite the defeat message on the same frame.
- At low frame rates a shot can pass its target repeatedly without hitting it.
- The range indicator is centered 20 pixels above the point used to select targets.
- The unused wave timer keeps its value across restarts.
