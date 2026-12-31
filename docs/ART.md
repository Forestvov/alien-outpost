# Art direction

## 0.10.8 field presentation

[Battle controls](../ui/expedition_hud.gd) use original vector symbols drawn in Godot. The [opening field](field.png) and [systems drawer](systems.png) use a disposable profile. The [crowded encounter](encounter.png) uses staged research, weapon grades and resources to exercise all five balance cells and combat shortcuts.

[Moonlight](../visuals/moonlight.gdshader) shades the existing painted crater. It uses the ground plane's 1,312 × 738 projected footprint to place engine light, cabin light and up to two transient light pools. [Regolith](../visuals/regolith.gdshader) adds cool rims and warm highlights to the procedural meshes. The Courier now carries copper feeds and vents. Mounts have grade-colored supports. Runners bound and armored enemies roll, with phase offsets per creature. Reduced motion stops ambient light flicker, gait, moving exhaust, rising bubbles and embers. No external assets were introduced.

## 0.9 additions

The [launcher](menu.png) combines the existing crater painting with the original Courier mesh in an orthographic viewport. The [living terrain](encounter.png) uses hand-authored procedural craters, rocks, plant meshes, prestige crystals and changing ground tint. `visuals/biosphere.gd` builds the static and animated layers. Combat light pulses, projectile trails, residue and critical rings are cosmetic.

The [six new families](armory.png) and their [specializations](branch.png) use `visuals/models.gd` in both the arena and the preview. The catalog maps their sound cues to existing project recordings. Menu, material, bounty and chart symbols are drawn with Godot primitives. No new external artwork, music or fonts were added. The encounter, arsenal and evolution captures use staged progression and balances.

## 0.8.6–0.8.8 additions

[Courier](../visuals/courier.gd) builds the original ship upgrades from mesh primitives. Each plating rank adds a panel per flank. Barrier emitters and drone mounts follow installed systems. Prestige adds permanent hardware in five steps. [Stage](../visuals/stage.gd) rebuilds the hull only when the loadout changes. The gun mount remains fixed.

The [ship](ship.png), [prestige preview](prestige.png), [core chart](cores.png), [expanded chart](blueprints.png) and [population](population.png) show staged progression in Godot 4.8. The [swarm](swarm.png) shows an early farm after earning three upgrades in combat. No third-party assets were added.

## 0.8.4 additions

[Three rare strains](rares.png) reuse the regular combat kinds. The runner has orange skin and luminous pollen sacs. The shell carries a cyan crystal fan. The spitter has two eye stalks. [Critters](../visuals/critters.gd) builds these original meshes. The stage caches one mesh per rare kind. The gold diamond above each rare remains separate from elite and captain markings. The specimen lineup uses staged positions and a temporary caption. No external artwork was added.

## 0.8.1 additions

The chart uses original vector drawings in [tech_icons.gd](../ui/tech_icons.gd) and Godot canvas primitives. Weapon comparisons and the battlefield share [models.gd](../visuals/models.gd) and [evolution_models.gd](../visuals/evolution_models.gd). Extra hardware sits beside or behind the barrel to preserve muzzle alignment. The [map](blueprints.png) and [upgrade comparison](grades.png) are staged Godot captures. This pass added no external artwork or fonts.

## 0.6

[First landing](landing.png) · [Combat](courier_battle.png) · [Tower choices](courier_evolution.png)

## The unlicensed landing

A parcel courier has crash-landed in a tow-away zone. The local Crater Director wears a monocle and a top hat. The crew may lose the ship, but the parking fine survives. The winged parcel on the console has eyes. Its contents are still trying to get out.

Build future gags around the local bureaucracy, delivery service and wildlife. Draw characters and props from this setting. Avoid names, dialogue, logos, silhouettes and signature devices from other properties.

## Visual rules

- Reserve plum and mauve for the ground. Keep the 12 pads and the routes between them clear. The high-contrast frame of fungi and teeth sits outside the normal spawn lines.
- Use cream and vermilion for the hull, cyan glass and a yellow warning stripe for recognition. Keep the silhouette readable from an orthographic 30-degree elevation. Violet shadows and narrow ink edges separate the shapes.
- Exaggerate a few features per species. The Crawler has an antenna and a protruding tongue. Shell has ivory horns. Brood carries little eyes around its skirt. A stitched dressing identifies the healer. Give effects and health bars enough room for larger mutations.
- Use a shared palette with the field guide and combat fragments. The flight deck uses a winged package emblem, ink edges, and different icons for the four main actions. Keep labels and hotkeys as text.
- The flat ground illustration lies on a 3D plane. The courier, enemies, weapons, exhaust, sign and cargo are procedural meshes. The level uses an orthographic camera with slight translation for damage feedback. A new camera pitch or a free camera requires new ground art.
- `visuals/regolith.gdshader` shades mesh normals in bands. `visuals/ink.gdshader` samples the depth discontinuity on the far side of each silhouette. The pass is shared by the world and evolution previews. The arena clock drives exhaust and motion. Rendering must never draw from gameplay randomness.

## Art sources

The only new external raster input in this pass is [crater.png](../visuals/crater.png), generated for this project with the built-in OpenAI ImageGen tool from text alone. The delivered PNG is 1672 × 941. Keep its Godot import sidecar. No source frames, third-party game assets, fonts, characters or audio were supplied or copied for this pass. The previews are Godot captures. The battle preview uses a staged test encounter. See [DESIGN.md](DESIGN.md#audio-and-motion) for the existing sound bank.

Record usage terms and review the final asset set and brand before commercial release. This production note records provenance only.

### Generation prompt

```text
Use case: illustration-story
Asset type: final widescreen background plate for a 16:9 orthographic tower defense game, edge to edge, 2048x1152.
Draw an original surreal alien moon clearing, seen from a high angled top-down isometric game camera looking down, the entire image is ground. No sky, no horizon, no scene border. Hand inked 2D adult sci-fi comedy cartoon backgrounds, premium TV animation cel look, thin confident dark plum outlines, big clean graphic shapes, wobbly organic curves and crisp flat color fills with two-tone shadow cuts. Colorful and absurd. Twilight on a backwater moon. Muted medium dusty violet / mauve moon rock clearing with broad irregular graphic patches of lavender and plum shadow, sparse pebbles, several tiny flat elliptical lunar craters, narrow ink cracks. Keep the entire inner 68% width x 74% height of the picture open, low detail and quiet for gameplay, just barren dusty ground, no objects in the middle.
At the EXTREME LEFT AND RIGHT EDGES only, create a wild, asymmetric fringe of original bizarre alien life and rocks. Bright fluorescent chartreuse toxic puddles leaking with little bubbles and glossy drips among dark indigo layered rocks, stylized teal twisted tubular plants with coral pink tips, a few grotesque pink umbrella mushrooms, a wide-eyed toothy bog plant, an absurd abandoned alien skull with three eye sockets half buried in the dust. Frame with some cropped colorful foliage along the extreme bottom corners and sparingly along the very top. Strong contrast at edges. A few medium sized gorgeous readable props, not a dense forest. Top light from upper left.
No spaceship, no structures, no characters walking, no circles of platforms, no roads or paths, no grid, no portal, no typography, no text, no interface, no logos or recognizable franchise elements. Avoid photorealism, painterly textures and 3D rendering.
```
