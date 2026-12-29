# Expedition • 0.7.x delivery plan

## Baseline and boundaries

The 0.6.4 scene already resolves combat in arena coordinates, exposes 12 sites, eight weapons, 16 evolutions, seven species, three bosses, temporary modules and per-pad damage. Its director starts waves on a kill quota. The kill callback loses the species identity. The laboratory uses lifetime samples for both discovery and population control. Credits are a scalar and the v1 file only retains research, records and fauna. A direct change to that file could destroy classic progress.

Use an inherited game scene for the incremental campaign. Reuse the arena, towers, ship, projectiles, effects, module choices, controls and boss attacks. Keep the classic scene playable with its own profile. Resolve a challenge from a finite roster and all surviving enemies. Never count unrelated kills as progress. Persist the economy and installations at checkpoints. Resume interrupted combat in farm mode without a victory or a second reward.

## Order and acceptance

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

Start with salvage. Purchase the first mutated strain for biomass. Spend biomass and salvage on armored stock after the first trial. Spend chitin on energy-bearing strains after the second. Use all materials on advanced technology. Quantum cores come from a voluntary prestige. Only permanent balances and upgrades cross a reset. Keep the primary salvage flow available at every tier.


## Implementation and tuning in 0.7.9

F5 starts [the expedition](../expedition.tscn). Its controller extends the classic script, reuses combat and responds to the arena's typed harvest signal. Classic runs still use the original scene, quota, research and transmission system. Expedition uses the new tree in place of access points, and emergency recovery in place of the classic defeat report.

### Economy extension guide

1. Give each currency a stable key in [materials.gd](../data/expedition/materials.gd). Define its display title, tint, discovery requirement, extraction upgrade and persistence. An empty gate means initially visible. The special prestige gate activates on the first reset. Other gates use research IDs. The HUD enumerates the catalog, including unlocked zero balances.
2. Add a table or extend a table in `DROPS`. Entries are independent pairs of quantity and probability. Assign the table key to the enemy resource's `drop_table` field. Existing enemies can share a table. Split offspring use the young table. The economy service also accepts an explicit source key. Salvage follows the shared kill accounting path so existing modules apply once. Other currencies go directly into the wallet. A locked resource cannot drop from a trial visitor.
3. Add a plan in [blueprints.gd](../data/expedition/blueprints.gd). Cost maps support any combination of registered resources. Each component costs `ceil(base * growth ** level)`. The wallet checks every component before deducting anything. Place extraction research after discovery and make sure discovery itself is affordable from earlier sources. The default extraction bonus adds one unit per level. Prestige yield is calculated at reset.
4. For a new farm species, append its stable catalog entry and corresponding population ID. Keep existing numeric IDs intact. Use the same ID in the population branch. Update the laboratory layout if adding more rows. Adding drop tables to existing species requires no new gameplay code.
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

Spawn one crawler after one second and a group every three seconds thereafter. Paid levels control weights, group size, frequency, passive cap, mutation health and elite chance. Zero weights fall back to the basic crawler. The graph and laboratory edit the same settings. The lure also respects the cap. A farm overload grants no evacuation rewards and pauses passive spawns for eight seconds.

[Assault definitions](../data/expedition/assaults.gd) drive preview, roster, timing, rewards and boss scaling. W shows an optional preview. Confirmation evacuates the old group without loot and starts a three-second countdown. No DPS check applies. The three rosters contain 56, 76 and 96 enemies at rank zero, plus eight per rank and any offspring. The boss rotates across the three existing forms. Resolve after combat, prioritize hull loss and require both the remaining roster and the active enemy list to be empty. A failed trial preserves earned drops, purchases and completed trials. Clearance rewards are granted once.

### Prestige and persistence

- Rank 1 adds recycling. Rank 2 starts with a split shot and a draft. Rank 3 grants a controllable mutation. Rank 4 adds an escort. Rank 5 adds a renewable shield. Effects stack. The last boss is a strengthened Inspector with 3,200 HP. After the last victory the field stays open.
- A reset removes ordinary balances, sites, modules, research, population settings and trial progress. It retains quantum cores, permanent research, bestiary entries, achievements, history and lifetime counters. The campaign has no separate cosmetic inventory.
- `user://expedition_v2.cfg` is written via a temporary file and rename. Saves occur every ten seconds of simulation, after purchases and population edits, at trial resolution, on prestige and at normal window close. Only the new game reads this file. A missing file permits a one-time read-only import of discovered species and a veteran badge from a version 1 profile. Classic points, builds and carry stay in the original file. They cannot be exchanged for cores.
- Loading resumes the installed defense and economic state in farm mode. An interrupted wave must be called again. Enemies, projectiles, short-lived effects, rolling income windows and the exact simulation frame are not serialized. Lifetime totals and cycle damage are saved. The logbook uses cycle-average damage per second and rolling rates over up to 60 seconds of active play. There is no offline accrual.

### Verification notes

The seeded five-minute balance test measures the first 20 salvage at 12 seconds. The idle strategy earned 495 salvage. Investing only in population earned 1,096 with eight overloads. A combined strategy earned 1,391 with no overloads. Only the latter cleared the first assault, called at 300 seconds and completed at 316.4 seconds. These scripted examples still need comparison with human playtests.

The campaign test supplies materials after discovery and buys eligible upgrades through the game before fighting each of the 18 assaults. It tests completion under a strong build. Natural progression time remains unmeasured beyond the first trial. Recheck late-game scarcity, new player comprehension, draft value and the final Inspector on more builds.

The expedition load scenario uses 12 evolved towers and 200 stationary targets. On an M3 Pro at 1280 × 720, 3,600 measured frames averaged 11.66 ms with a p95 of 16.33 ms. The test recorded 328 reactions and returned to 501 nodes after restart. Frame times depend on the machine and other running applications.
