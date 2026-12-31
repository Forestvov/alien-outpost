# Expedition • 0.10.8

## Baseline and boundaries

The 0.6.4 scene already resolves combat in arena coordinates, exposes 12 sites, eight weapons, 16 evolutions, seven species, three bosses, temporary modules and per-pad damage. Its director starts waves on a kill quota. The kill callback loses the species identity. The laboratory uses lifetime samples for both discovery and population control. Credits are a scalar and the v1 file only retains research, records and fauna. A direct change to that file could destroy classic progress.

Use an inherited game scene for the incremental campaign. Reuse the arena, towers, ship, projectiles, effects, module choices, controls and boss attacks. Keep the classic scene playable with its own profile. Resolve a challenge from a finite roster and all surviving enemies. Never count unrelated kills as progress. Persist the economy and installations at checkpoints. Resume interrupted combat in farm mode without a victory or a second reward.

## 0.7.x delivery plan

Each step depends on the preceding playable and save/load checks. Run the expedition suite after each step and repeat the classic checks before release.

| Step | Work and acceptance |
| --- | --- |
| 0.7.0 | Separate farm, countdown and finite assault. No automatic transitions. Failure clears threats without payout and retains purchases. Save and reopen a farm. |
| 0.7.1 | Schedule groups under a cap. Unlock and weight species, vary health and elite odds. Disable expensive types without losing the starter fallback. |
| 0.7.2 | Configure resource definitions, per-species yields, multilevel costs and extraction. Test the full chain, mixed payments, affordability, visibility and persistence. |
| 0.7.3 | Connect 50–70 nodes to five branches. Pan, zoom, inspect requirements, buy and see current and next levels. Verify the graph is reachable. |
| 0.7.4 | Gate specializations, sites and drone support. Check locked purchases, upgrades, evolution and combat effects. |
| 0.7.5 | Preview three encounters per cycle. Exercise elite and boss waves, countdown, voluntary retries, one reward per clear. |
| 0.7.6 | Confirm prestige explicitly. Preserve permanent currency, research and lifetime records. Exercise ranks zero through five and endless play after the last victory. |
| 0.7.7 | Present income, population, next objective, DPS, kills, elapsed time and prestige history. Test paused time and viewport scaling. |
| 0.7.8 | Measure the first affordable upgrade and first trial with a repeatable strategy. Aim for 10–20 s and 5–10 minutes respectively. Compare overpopulation against balanced investment. |
| 0.7.9 | Check atomic saves, version migration, invalid profiles, repeated input, cold import, regression and sustained combat load. |

## Resource design

Start with salvage. Purchase the first mutated strain for biomass. Spend biomass and salvage on armored stock after the first trial. Spend chitin on energy-bearing strains after the second. Use all materials on advanced technology. Quantum cores come from voluntary prestige and subsequent hunting milestones. A prestige preserves permanent balances and upgrades along with two optional rank I selections. Keep the primary salvage flow available at every tier.


## Implementation and tuning in 0.10.8

F5 opens [the launcher](../launch.tscn). Choose Russian or English and a save slot to start [the expedition](../expedition.tscn). F6 on `main.tscn` runs classic mode. The expedition controller extends the classic script, reuses combat and responds to the arena's typed harvest signal. Classic runs still use the original scene, quota, research and transmission system. Expedition uses the new tree in place of access points, and emergency recovery in place of the classic defeat report.

### Expedition HUD

[The battle view](field.png) keeps numeric hull health and speed at the upper left and the trial action at the upper right. The shield turns coral at 30% hull. The bottom rail displays unlocked materials only. Hover any icon for a breakdown. The four squares next to Technology open [ship systems](systems.png). H hides the lower controls. Esc dismisses the drawer first. Buy damage and range through T. Attack damage numbers remain over enemies. A turret's grade is shown on hover and a pending evolution stays marked.

The [HUD](../ui/expedition_hud.gd) presents event information independently of camera movement. Farm events take priority over ordinary short notices. Boss casts have their own warning. The classic interface remains in [hud.tscn](../ui/hud.tscn).

### Research discovery

The [fresh chart](discovery.png) shows the ship, frequency, crawler, runner, salvage, cannon and plating. The [expanded chart](blueprints.png) keeps a fixed coordinate for each technology. A rank I purchase reveals its children. The overview, hit targets, tooltips and connections use only the discovered set. Permanent technology has a separate [chart](cores.png) under K. The two charts have 95 and 19 nodes respectively.

Select ×1, ×5 or Макс. before confirming. The quote accumulates each price in order until the next purchase exceeds the wallet, the rank cap or the available socket count. The controller checks the requested count and applies each purchase once before saving. Changing selection restores ×1. Research stays fully active throughout the cycle. Older version 2 checkpoints load with paid levels intact and any reduced settings ignored. New saves keep the legacy settings dictionary empty.

F cycles through one, two or three simulation steps per frame. Combat menus pause all steps. An overload, a trial transition or an open panel stops the remaining steps. Speed resets to ×1 on launch.

A primary path in [routes.gd](../data/expedition/routes.gd) controls first discovery. Purchase requirements in [blueprints.gd](../data/expedition/blueprints.gd) still apply after discovery. A path stays visible across prestige. Additional conditions are handled by [Growth](../expedition/growth.gd).

| Discovery | Trigger |
| --- | --- |
| Split shot and duplicator | Runner plus cannon or smelting respectively |
| Material filter | Runner research and one adult runner kill, in either order |
| Instability | Gigantism II |
| Contracts | Elite research and a boss kill, in either order |

Instability adds 10 percentage points per purchased rank up to 50%. It rolls once per new farm spawn. A success adds one mutation rank on top of the purchased gigantism rank. Each rank adds 50% of base HP, 20% of base size and three salvage before smelting. A crawler with rank II, one salvage upgrade and one smelting upgrade has 4 HP and pays 13 base salvage. The preview excludes optional drops, area bonuses, elite rewards and streaks.

### Advanced arsenal

The [build menu](armory.png) supports 14 families with 28 [grade III specializations](branch.png). These six additions use [advanced fire](../combat/advanced_fire.gd). The table gives research costs. Placing the weapon uses a separate build price.

| Family | Parent | Clears | Research cost | Grade III choice |
| --- | --- | ---: | --- | --- |
| Acid Spray | Medic Trophy | 0 | 290 salvage, 38 biomass | Wider, longer puddle or double tick damage |
| Graviton | Piercing | 1 | 540 salvage, 34 chitin | Wider, longer pull or a delayed blast |
| Plague Gun | Acid Spray | 1 | 560 salvage, 54 biomass, 22 chitin | Up to three transmissions per tick or double infection damage |
| Hive | Air Wing | 2 | 840 salvage, 80 biomass, 18 plasma | Four drones or two harder hits per volley |
| Orbital | Satellite | 2 | 1,250 salvage, 48 chitin, 40 plasma | Crossed beams or a narrower beam with double damage |
| Quantum | Blink | 2 | 1,650 salvage, 100 biomass, 48 chitin, 58 plasma | Chain up to eight targets or use wider explosions |

Try Graviton with a mortar to cluster targets before detonation. Freeze enemies along the Orbital beam path to trigger shatter. Open C to inspect compatible weapons and actual reaction totals.

### Weapon grades

The initial machine gun is free. The first two upgrades cost the base weapon price and that price plus 15 salvage. Grade III offers two forms at no charge. Postponement keeps the weapon active. The factory can raise another eligible weapon while a choice is pending. [Grades IV and V](grades.png) cost the weapon price plus 55 and 95 salvage respectively. Each step adds one direct damage and 0.2 to the base fire rate multiplier. Plasma deals 6, 7 and 8 direct damage at III, IV and V. Secondary effects retain their existing tuning.

The version 2 checkpoint accepts older files without discovery or encounter fields. Rebuild paths from owned IDs, saved species and campaign progress. Preserve site tuples of kind, grade, calibration and form. Grades I–II require an empty form. Grade III permits either a pending or a matching form. Grades IV–V require a matching form. Keep invalid files read-only.

### Economy extension guide

1. Give each currency a stable key in [materials.gd](../data/expedition/materials.gd). Define its display title, tint, discovery requirement, extraction upgrade and persistence. An empty gate means initially visible. The special prestige gate activates on the first reset. Other gates use research IDs. The HUD enumerates the catalog, including unlocked zero balances.
2. Add a table or extend a table in `DROPS`. Entries are independent pairs of quantity and probability. Assign the table key to the enemy resource's `drop_table` field. Existing enemies can share a table. Split offspring use the young table. The economy service also accepts an explicit source key. Salvage follows the shared kill accounting path so existing modules apply once. Other currencies go directly into the wallet. A locked resource cannot drop from a trial visitor.
3. Add a plan in [blueprints.gd](../data/expedition/blueprints.gd). Register the same ID with a parent and a free chart cell in [routes.gd](../data/expedition/routes.gd). Cost maps support any combination of registered resources. Each component costs `ceil(base * growth ** level * multiplier)`, where level is the number of ranks already owned. Salvage uses `1 + 0.15 * max(0, level - 1)`, raising the price from rank III onward. Other materials use 1. The wallet checks every component before deducting anything. Place extraction research after discovery and make sure discovery itself is affordable from earlier sources. The default extraction bonus adds one unit per level. Prestige yield is calculated at reset.
4. For a new farm species, append its stable catalog entry and corresponding population ID. Keep existing numeric IDs intact. Use the same ID in the population branch. Register its vitality, escort and trophy coordinates, primary material and chart shortcut. Check the horizontal shortcut budget. Adding drop tables to existing species requires no new gameplay code.
5. Exercise the new source with eligibility off and on. Test payment failure for each component, a checkpoint round trip and a reset. Keep unknown or incompatible saves read-only.

| Material | First access | Base drops | Efficiency |
| --- | --- | --- | --- |
| Salvage | Start | Adults pay 5–15, young 2, bosses 65 | Dismantling, smelting, magnet, streak and contract bonuses |
| Biomass | Runner for 30 salvage | Runner 1, medic 3, some later strains as a secondary roll | Culture |
| Chitin | First clear, shell for 110 salvage and 12 biomass | Shell 1, brood 2, blink has a secondary roll | Mill |
| Ion plasma | Second clear, spitter for 180 salvage, 18 biomass and 14 chitin | Spitter 1, blink 2 | Catalyst |
| Quantum cores | Third clear followed by a confirmed prestige | 4 plus current rank and resonance level | Resonance |

The orbital upgrade spends all four ordinary materials. Earlier resources also fund population levels, damage, extraction and support. Magnet coverage adds salvage within range. The collector extends this bonus to the entire field. Base drops are collected automatically even before those upgrades. The pickup animation is cosmetic.

### Population and trials

A new farm sends 16 crawlers after one second. Normal packs add four every 1.5 seconds at base frequency. B focuses the starter crawler on the [technology chart](population.png). Species shortcuts select owned families. The tempo shortcut opens the global population branch.

- A normal pack contains `g = 4 + 2 × group` weighted slots. The first pack after launch, prestige or a field reset gets 12 more. The interval in seconds is `60 × g / (g × (40 + 8 × pace) + 10 × paid_species_ranks)`. The free crawler weight is excluded from paid ranks. Selection boosts nonstarter weights by 30% per level.
- Each species has a three-rank Выводок path after its vitality or trophy node. Each rank adds one guaranteed member per passive pack while space permits. Draw from weighted slots and fixed escorts without replacement when the pack exceeds remaining capacity. For a species with weighted probability `p` and `e` escorts, regular expected arrivals per minute are `60 × (g × p + e) / interval` before saturation. Lures keep their separate count.
- Farm spawns, lures and hatchlings share a limit of `48 + 18 × limit`, up to 192. Farm and lure adults approach at 74% speed from a jittered ellipse of radii 493 and 284. Farm overloads pay nothing for evacuation and pause passive spawns for eight seconds.
- Vitality and trophy have three ranks each. Vitality adds one base HP pool, 8% size and three salvage per rank. Trophy adds five salvage per crawler or two salvage and one primary material for other species. Farm and lure enemies keep these effects from spawn to death. Global extraction, smelting and module bonuses use their values at death. Trial visitors and offspring use their normal stats and drops.
- The detail card shows base salvage, unlocked materials and optional drop odds. Balance tooltips use gross income sampled over up to 60 active seconds, including trial salvage. Spending leaves that rate unchanged. Reloading and prestige clear the sampling window.
- Vitality I reveals rare research for runners, shells and spitters. Each purchased rank gives a 5% replacement chance, up to 15%. A rare occupies one existing slot and can become a captain. Each first kill adds a journal entry. Existing numeric species IDs remain stable.

| Rare strain | Parent | Base HP / armor | Base loot before family upgrades |
| --- | --- | --- | --- |
| Пылеглот | Runner | 5 / 0 | 45 salvage, 8 biomass |
| Жеода | Shell | 12 / 8 | 75 salvage, 7 chitin, 4 biomass |
| Маячник | Spitter | 10 / 3 | 110 salvage, 6 plasma, 5 chitin |

[Assault definitions](../data/expedition/assaults.gd) drive preview, roster, timing, rewards and boss scaling. W shows an optional preview. Confirmation evacuates the old group without loot and starts a three-second countdown. No DPS check applies. The three rosters contain 56, 76 and 96 enemies at rank zero, plus eight per rank and any offspring. The boss rotates across the three existing forms. Resolve after combat, prioritize hull loss and require both the remaining roster and the active enemy list to be empty. A failed trial preserves earned drops, purchases and completed trials. Clearance rewards are granted once.

### Farm formations and events

[Migration](../expedition/migration.gd) counts passive packs that actually placed at least one enemy. Within each set of twelve, packs 4–6 attack from a flank with three extra slots, packs 8–10 split between opposite approaches and pack 12 gains a mutation. Starting at pack 18, every twelfth pack brings a healing captain. The first unit of every 24th pack becomes a titan with six times its HP and five times its bounty. These formations respect farm capacity. A lure leaves the pack counter unchanged.

The first event begins at 52 active farm seconds. Further events start 58 seconds apart. Each lasts 12 seconds and all six are drawn before reshuffling.

| Event | Farm effect |
| --- | --- |
| Meteor shower | Repeated strikes deal 12 area damage within 85 pixels. |
| Golden horde | One in three arrivals in each pack pays triple loot, starting with the first. |
| Magnetic storm | Periodic discharges freeze a group for 0.65 seconds. |
| Caravan | A narrow column arrives. Every fourth alien starting with the first gets five armor and pays quadruple loot. |
| Supply pod | Instantly gives `100 + 30 × wave` salvage and six of each unlocked ordinary secondary material. |
| Time rift | Halves enemy movement speed. |

Trial entry and farm recovery stop the current event. Prestige resets the scheduler. Checkpoints retain `run.pack_index` and `run.event_clock`. Active effects and draw order are transient. J tracks local achievements, including the first titan kill.

### Trial rewards

The [briefing](assault.png) shows only the current encounter. Undiscovered roster entries share a generic label. The next discovery hint follows the species path back to a visible node. It shows a price when the wave clear would satisfy the remaining gate. The preview and payout use the same salvage calculation, including the 15 salvage bonus from `grant_run` when active. A victory also offers a module, with a premium draw on the third clear.

| Victory | Cycle benefit | Rules |
| --- | --- | --- |
| Mass raid | Targeted lure | Use the chart arrows to choose the default weighted mix, the starter crawler or a purchased species. Only R overrides weights. Keep the ordinary group clock, mutations, cooldown and population cap. |
| Armored column | Upgrade kit | The next legal manual grade increase costs zero. It still stops for specialization at III. Building, calibration, automation, a pending specialization and a capped weapon leave the kit intact. |
| Customs inspection | Trophy hunt | Opt in on the chart. The first available lure slot becomes a captain of the selected or sampled species. Its healing and armor make it more dangerous. Triple the rolled salvage and materials on death. The regular second-trial captain pays its normal rate. |

The trophy multiplier stacks with the duplicator. One kill still counts once for streaks, modules and statistics. Changing lure settings affects future groups. Cleanup pays nothing. A prestige removes all three cycle benefits. They remain available in final free play.

Optional version 2 fields are `run.lure_id`, `run.hunt` and `sites.free_upgrade`. Old saves default to weighted lures and hunting off. An older save with at least two clears receives one unused kit. An explicit spent flag survives all further reloads. Reject unknown or unowned targets, hunt access below three clears and kits below two clears.

### Prestige and persistence

After the third trial, W opens the [inheritance panel](prestige.png). The game pauses until confirmation or cancellation. The preview shows the new core balance, the next rank bonus, active earlier bonuses, permanent research, opening stats and discarded resources. The first eligible option in each group is selected by default. Click it again to leave that slot empty. Esc closes the panel without changing the cycle.

- Choose at most one purchased technology from plating, salvage, runner, cannon, scope, pace, drive, slots, pulse and shield. Shield is omitted on entry to rank five because the rank supplies a renewable barrier.
- Choose at most one purchased tower blueprint from the thirteen nonstarter families. The next cycle starts with that family available for construction. The usual first free build can be spent on it or the machine gun. Installed grades, forms and calibrations reset.
- Each choice carries one rank for the next cycle. Reselect it at the next prestige to keep it. The runner opens biomass with a zero balance. Acquisition of higher ranks still uses ordinary research requirements.
- [Prestige](../expedition/prestige.gd) calculates and validates the transfer. Rebuild starting effects once after the run reset. Restore saved totals directly on load. The journal stores optional stable IDs in each history entry. Older rows display an empty transfer. J switches between cycle results and these choices through the Наследие button.
- Boss health by prestige rank 0–V is 450, 900, 1,650, 2,650, 3,650 and 4,350 HP. The final boss is the Inspector. After the last victory the field stays open.
- A reset removes ordinary balances, sites, modules, unselected ordinary research, population settings and trial progress. It retains discovered paths, quantum cores, permanent research, bestiary entries, achievements, history and lifetime counters. The campaign has no separate cosmetic inventory.
- Slot one retains `user://expedition_v2.cfg`. The other slots use `user://expedition_2.cfg` and `user://expedition_3.cfg`. Each checkpoint is written via a temporary file and rename. Shared preferences live in `user://display_v1.cfg`. Esc closes an open panel or saves and leaves the farm. H toggles the compact HUD and F11 toggles fullscreen. Saves occur every ten seconds of simulation, after purchases and population edits, at trial resolution, on prestige and at normal window close. A missing file permits a one-time read-only import of discovered species and a veteran badge from a version 1 profile. Classic points, builds and carry stay in the original file. They cannot be exchanged for cores.
- Loading resumes the installed defense and economic state in farm mode. An interrupted wave must be called again. Enemies, projectiles, short-lived effects, rolling income windows and the exact simulation frame are not serialized. Lifetime totals and cycle damage are saved. The logbook uses cycle-average damage per second and rolling rates over up to 60 seconds of active play. There is no offline accrual.

### Permanent research and ship equipment

The [permanent chart](cores.png) offers 19 upgrades. After prestige I, each cycle awards one core upon reaching 500, 2,500 and 10,000 kills. The cycle kill count prevents repeated payment. The five cumulative abilities use [protocols](../expedition/protocols.gd), the farm population and the arena.

| Prestige | New ability | Permanent upgrades |
| --- | --- | --- |
| I | Buy five units of unlocked biomass, chitin or plasma for 60, 120 or 180 salvage on K. Recycling research becomes available. | Reduce the price by 25% and increase output to seven. |
| II | Choose +15% fire rate, +8 percentage points of critical chance or +3 critical damage. Start with split shot and a module offer. | Equip two distinct modifiers and double their strength. |
| III | Begin with gigantism I. Every eighth farm or lure adult receives another mutation. | Trigger every fifth adult and add two ranks per burst. |
| IV | Gain an escort drone. After manual first placement, enable paid construction on K. Every six farm seconds, fill an empty pad with a machine gun or improve the weakest eligible turret. Reserve 150 salvage and the manual kit. | Cut the interval to three seconds and the automatic price by 25%. |
| V | Gain a renewable barrier. Evolved towers chill or ignite on every fifth volley. Select the element on K. | Trigger every third volley and hit one nearby target as well. |

The [ship](ship.png) shows rank-specific hardware, plating, shield emitters and drone support. Optional version 2 fields store the modifier pair, builder toggle, cooldown, element and genetic counter. A prestige resets construction and the counter. Weapon choices persist.

### Verification notes

[Seeded tests](../tests/pacing.gd) ran at 30 simulation steps per second. The first 20 salvage arrived in 4–6 seconds. Five minutes of idle farming yielded 3,402 salvage with four overloads. Population-only investment yielded 3,932 with ten overloads. A balanced build earned 15,556 with no overloads and cleared the first trial at 314.1 seconds.

A fresh automated run paid for upgrades from actual drops, called trials at 300, 420 and 540 seconds and reached prestige I at 561 seconds with 3,611 kills and no overloads. The separate [campaign regression](../tests/campaign.gd) supplied materials for all 18 encounters and finished with 47/200 hull. Human pacing and resource scarcity beyond prestige I still need playtesting.

With a single free gun over 60 seconds, increasing passive pack upgrades filled the field as follows.

| Pace / group / limit | Mean alive | Peak | Overloads |
| --- | ---: | ---: | ---: |
| 0 / 0 / 0 | 28.72 | 48 | 0 |
| 1 / 1 / 1 | 42.21 | 66 | 0 |
| 4 / 2 / 4 | 80.08 | 120 | 0 |
| 8 / 4 / 8 | 121.50 | 192 | 1 |

A separate drop test instantly killed 453 enemies per setup. Each pair compares ordinary play with trophy hunting enabled. This isolates loot selection from weapon strength and time to kill.

| Focus | Salvage | Biomass | Chitin | Plasma |
| --- | ---: | ---: | ---: | ---: |
| Mixed | 10,931 → 11,295 | 689 → 711 | 520 → 524 | 422 → 426 |
| Runner | 9,158 → 9,426 | 844 → 860 | 328 → 328 | 250 → 250 |
| Shell | 10,056 → 10,348 | 588 → 590 | 713 → 729 | 247 → 247 |
| Spitter | 12,158 → 12,474 | 530 → 538 | 438 → 438 | 744 → 760 |
