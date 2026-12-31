# Alien Outpost roadmap

**Current milestone** — Playable 0.10.8 internal demo on Godot 4.8 Standard. The owner clarified the concept after the initial combat extraction. The single-player Steam target combines tower defense, roguelite choices and incremental progression. See the [expedition guide](docs/EXPEDITION.md) for mechanics and tuning.

## Incremental campaign

See the [0.7.x implementation plan](docs/EXPEDITION.md) for tasks, dependencies, verification gates and economy design.

## 0.10.8 • Battle presentation

The owner selected the visual pass directly after 0.9.9. Shipped the expedition HUD redesign, edge and impact lighting, model details, motion, combat residue and localized ship messages. The proposed 0.10.0–0.10.7 progression, construction and content changes remain unimplemented. Check [the field](docs/field.png) and [the full loadout](docs/encounter.png) at both supported test resolutions.

## 0.9 • Internal demo

| Step | Delivered |
| --- | --- |
| 0.9.0 | Higher research costs at rank III and above, higher rare salvage and later boss health |
| 0.9.1 | Flanks, pincers, crowd separation, leaders, mutations and titans |
| 0.9.2 | Projectiles, critical rings, acid, destruction marks and additional grade V effects |
| 0.9.3 | Terrain, animated vegetation, prestige crystals and changing ground tint |
| 0.9.4 | Compact HUD, resource animations, research icons, tooltips and discoveries |
| 0.9.5 | Six new families and twelve evolutions, for 14 towers and 28 specializations |
| 0.9.6 | Six randomized farm events, separate from the campaign trials |
| 0.9.7 | Launcher, three saves, audio, graphics settings and fullscreen |
| 0.9.8 | English expedition, local achievements, loadout and performance checks |
| 0.9.9 | Release presets and local macOS and Windows test builds |

### Before a public demo

1. Run the Windows build on Windows hardware. Test input, persistence, fullscreen, graphics and sustained horde performance.
2. Observe first-time players in both languages. Record time to first blueprint, first overload, recovery, trial one, prestige and voluntary retry. Verify that bounty markers are legible in a dense pack.
3. Compare progression after the first prestige with actual earned materials. The funded campaign is a combat regression test. Check whether players have meaningful reasons to spend late-game scrap.
4. Confirm the final name, review rights and credits, and prepare distribution signing and platform-specific packaging before publishing. Steam services remain outside the local demo.

## 0.8 • Discovery and weapon progression

All nine steps are playable. The 0.9 playtest checklist covers irreversible research and recovery from overloads.

| Step | Scope | Acceptance |
| --- | --- | --- |
| 0.8.0 • Delivered | One connected, pannable and zoomable tree centered on the ship | A fresh profile shows only the ship and its first choices. Buying rank I reveals connected neighbors. Hidden nodes and their links stay invisible in the overview and tooltips. |
| 0.8.1 • Delivered | Discovery conditions, population controls and five weapon grades | Verify the population and turret criteria below. Allow additional reveals through rank thresholds, combined branches, first encounters and boss kills. |
| 0.8.2 • Delivered | Partial prestige and inheritance | Preview the starting build, retained bonuses and losses. Carry one eligible technology and one blueprint at rank I. Check history in the logbook. |
| 0.8.3 • Delivered | Trial progression | Added targeted lures, a manual upgrade kit and trophy hunts. Preview only the nearest visible discovery. |
| 0.8.4 • Delivered | Economy and species | Integrated population controls into the chart. Added per-species health and loot, three rare strains and faster farming. Measured density and material yield. |
| 0.8.5 • Delivered | Prestige mechanics | Exchange, weapon modifiers, genetic bursts, paid construction and hybrid volleys. 19 permanent nodes and three core milestones per prestige cycle. |
| 0.8.6 • Delivered | Ship evolution | Equipment and all five prestige ranks add visible hardware. |
| 0.8.7 • Delivered | Automation and controls | Three simulation speeds and bulk research with mixed costs and previews. |
| 0.8.8 • Delivered | Balance and regression | Irreversible upgrades, opening hordes, guaranteed escorts and a capacity of 192. Tested first prestige, old saves, combat load and both viewport sizes. |

### Population and kill rewards

Use one discovery tree for all expedition farm upgrades. Apply purchased ranks in full for the cycle. Show projected changes to each species and measure income in active play.

| Player decision | Existing upgrades | Verify in play |
| --- | --- | --- |
| Increase spawn frequency | `pace` | Seconds between groups decrease independently of enemy movement speed. |
| Increase enemy count | `group`, `limit`, species `_pack` | Show group size and the active enemy cap separately. Spawns respect the cap. |
| Raise enemy HP for better returns | `bulk`, species `_hp` | Show HP and the extra salvage per kill together. Purchases affect future spawns. |
| Improve kill value | `salvage`, `yield`, species `_pay` and material extraction | Show guaranteed salvage separately from optional material rolls. Check actual payouts, including combinations with mutations. Emergency removals still pay nothing. |

### Five weapon grades

Raise the expedition upgrade cap from III to V for all eight placeable turret families. Give every grade a distinct in-world model and matching preview. Preserve each weapon's identity at gameplay zoom.

| Grade | Visual target |
| --- | --- |
| I | Compact base weapon with a recognizable barrel or emitter |
| II | Reinforced mount and visible feed, magazine or power unit |
| III | Distinct silhouette for each existing evolution choice |
| IV | Branch-specific barrel assembly, coils or auxiliary hardware |
| V | Signature final silhouette with a distinct firing effect |

The expedition keeps the choice between two forms at III. Separate the evolution threshold from the maximum grade. Allow postponement and keep automatic upgrades from choosing or skipping a branch. IV and V develop the chosen form. Preserve the existing skill-based progression of the ship's built-in gun.

Verify manual and automated upgrades, prices, damage and firing cadence, calibration, HUD labels, branch previews, recoil and muzzle alignment. Load a 0.7.9 save with both pending and evolved grade III towers. Round-trip grades IV and V with the same form and calibration. Compare adjacent grades at 1280 × 720 and 960 × 540 and keep classic mode compatible.

## Delivered

| Step | Result |
| --- | --- |
| 1–2 | Captured the playable `v0.2` baseline, added tests and fixed defeat state, range alignment and low-FPS hit detection |
| 3 | Extracted arena, reactor, HUD and run state |
| 4 | Extracted typed combat scenes, removed random IDs and added load comparisons |
| 5 | Added enemy and turret resources, mixed waves, boss encounters, six placement sockets and three tower levels |
| 6 | Built an original 3D terrain and ship prototype with an orthographic camera, rotating weapons, flashes and hit feedback |
| Progression | Added 24 research nodes, a choice of two modes per branch, local saves, defeat rewards and restart with a new build |
| Arsenal | Expanded to 12 sockets, eight towers, three calibration settings and 12 run modules. Added damage numbers, attack traces and a terrain and material pass |
| Xenobiology | Added four optional species, persistent samples, three mutation ranks, extra swarm density and an active lure |
| 0.4.0 | Added critical volleys, chain blasts, sound, recoil, disintegration, automatic salvage visuals and optional camera shake |
| 0.5.1 | Added two exclusive evolution paths per tower, 3D choice cards, active fields and 16 distinct models |
| 0.5.2 | Added five weapon synergies, shared range hints, status markers and per-reaction damage tracking |
| 0.6.0 | Built the illustrated courier crash site, cel-shaded cast, flight deck and shared outlines for gameplay and previews |
| 0.6.1 | Expanded to 30 modules with weighted tiers, rerolls and boss offers. Added a defeat report with actual damage by pad, synergy totals and persistent bests. |
| 0.6.2 | Added two new bosses, interruptible attacks, a healing mini-boss and two elite traits. |
| 0.6.3 | Added seven optional transmissions with wave modifiers, risky trades and a pausable event panel. |
| 0.6.4 | Added attack anticipation, impact flashes, species debris, animated blasts and hull ripples. Prioritized boss and hull cues using the existing 14 sounds. |
| 0.7.0–0.7.2 | Added continuous farming, population controls, progressive material discovery and mixed payments |
| 0.7.3–0.7.5 | Delivered 64 research nodes, gated weapon families and three manual encounters per cycle |
| 0.7.6–0.7.9 | Added five prestiges, nine permanent technologies, a journal, versioned saves and balance experiments |

## Vertical slice plan

Keep one polished map for the 4–6 week target. Reassess timing after playtests.

| Priority | Work | Evidence to collect |
| --- | --- | --- |
| 1. First run | Test free placement, first module pick, discovery prompts, mutation rewards and weapon reach. Compare builds in the design notes | Time to first purchase, first population edit, first defeat, first boss kill and voluntary retry |
| 2. Pacing | Tune the HP curve after wave four, test interruption thresholds for all three bosses and assess the value of each mutually exclusive mode | Wave reached, damage sources, unused nodes and dominant strategies |
| 3. Presentation | Test readability of attack cues, ship lighting and silhouettes. Review the mix with headphones and speakers and add English UI | Readability at several resolutions, audio mix and localization pass |
| 4. PC build | Profile sustained multi-tower runs, check persistence across builds, test a standalone PC export and gather external feedback | Frame-time distribution, save integrity, restart cleanup and playtest notes |

Playtest how soon players trigger their first reaction. Compare branch picks and boss damage with the reaction totals in the guide. Check whether consuming a gravity well or napalm pool pays off against both scattered and dense waves. Compare the value of high-tier drafts against the damage report.

Resolve the working title before public branding. Consider new maps, a larger tree and Steam integration after validating the slice. Confirm major concept changes with the owner.

## 0.10.8 verification

Godot 4.8 Standard on Apple M3 Pro passed the campaign, expedition, pacing, disposable save, classic regression and startup checks. Each window size (1280 × 720 and 960 × 540) passed 74 expedition control, 105 launcher and 292 art checks. The HUD tests cover direct pad selection, drawer and Esc priority, the complete bottom row, mouse activation, event priority and localized technology access.

The 1280 × 720 compatibility renderer ran 3,600 frames per scenario with VSync off, 200 stationary targets and twelve grade V defenses. All resets returned to 496 nodes.

| Load | Mean frame (ms) | Frame p95 (ms) | Simulation p95 (ms) |
| --- | ---: | ---: | ---: |
| Evolved | 6.98 | 7.21 | 0.85 |
| Advanced | 9.00 | 12.99 | 0.91 |
| Synergies | 15.05 | 19.87 | 1.42 |
| Synergies, repeat | 9.86 | 18.55 | 1.64 |

Both reaction runs exceeded the 16.67 ms frame budget at p95. Profile rendering under overlapping area effects before increasing density. The universal macOS ZIP passed ad hoc signature verification and menu and farm launches. The Windows x64 executable's embedded pack ran under Godot on macOS. Native Windows QA is pending.

## 0.9.9 verification

Godot 4.8 Standard on Apple M3 Pro passed the classic, expedition, pacing, campaign and demo suites. Windowed art, controls and launcher checks passed at 1280 × 720 and 960 × 540. A separate restart restored each of three disposable saves and shared preferences. See [campaign measurements](docs/EXPEDITION.md#verification-notes).

The compatibility renderer ran 3,600 samples per scenario at 1280 × 720 with VSync off, 200 stationary targets and twelve grade V weapons. Each reset returned to 490 nodes.

| Scenario | Mean frame (ms) | Frame p95 (ms) | Simulation p95 (ms) |
| --- | ---: | ---: | ---: |
| Evolved | 6.93 | 7.31 | 0.86 |
| Synergies | 7.43 | 12.13 | 1.53 |
| Advanced | 7.26 | 9.91 | 1.03 |

The ad hoc signed macOS release passed signature verification and a 600-frame farm run. One timed menu shutdown reported live objects and resources at exit. Ten repeat launches exited cleanly. The Windows executable's embedded pack started in Godot on macOS. Native Windows execution remains unverified.

## 0.8.8 verification

Godot 4.8 Standard passed 1,100 counted headless checks plus the pacing scenarios. Each of 1280 × 720 and 960 × 540 passed 248 windowed checks. The scripted route reached first prestige in 559 simulation seconds with earned resources. All 18 funded trial encounters passed. See the [measurements](docs/EXPEDITION.md#verification-notes) for the horde, loot and frame time results. Later prestige timing still needs observation with human players.

## 0.8.4 verification

Godot 4.8 Standard passed 1,082 headless checks and 233 windowed checks at each of 1280 × 720 and 960 × 540. The [pacing scenarios](docs/EXPEDITION.md#verification-notes) compare four farm densities and eight loot policies. All 18 funded trial encounters passed. Test sustained natural farming and first prestige timing with players before finalizing prices.

## 0.8.3 verification

Godot 4.8 Standard passed 994 headless checks and 222 windowed checks per resolution at 1280 × 720 and 960 × 540. The trial cases cover the reward preview, blocked and duplicate victories, zero-weight targeting, the free upgrade, a captain in the final available spawn slot, payout and prestige cleanup. All 18 supplied-material encounters passed. Natural progression past trial one remains a balance question.

## 0.8.2 verification

Godot 4.8 Standard passed 961 headless checks and 212 windowed checks per resolution at 1280 × 720 and 960 × 540. The suite includes transfer eligibility, cancellation, stale selection rejection, a free inherited build, optional history fields and saving across cycles. All 18 supplied-material encounters passed. Compare inheritance strategies in natural runs before finalizing the candidate list.

## 0.8.1 verification

Godot 4.8 Standard passed 860 headless checks and 203 windowed checks at each of 1280 × 720 and 960 × 540. The suite covers five starting choices, 65 expedition nodes, nine permanent nodes, mixed purchases, discovery after prestige, grade III migration and all 16 paths to V. The expedition stress test now upgrades all 12 sites to V. See [campaign measurements](docs/EXPEDITION.md#verification-notes).

## 0.7.9 verification

Godot 4.8 passed 611 headless checks and 99 checks per window size at 1280 × 720 and 960 × 540. The combined result includes the classic suites. The [campaign guide](docs/EXPEDITION.md) distinguishes the economy simulation from the supplied-material combat run. Next verify real time to the first prestige with players, income per material, build diversity and late-wave difficulty.

## Classic regression checklist

- Launch with 100 hull, zero salvage on a fresh profile, wave 1, ship damage 1 and range 310. The first spawn is due after one second.
- Preserve the 0.55 s ship firing interval, nearest-target selection, projectile speed of 620 px/s and damage upgrades at impact. Exercise a stationary target at 60 and 15 Hz.
- Confirm that a removed target cancels shots without reward, and that two lethal projectiles give one reward.
- Verify 5 salvage per ordinary kill, a quota of eight kills times the wave number and a live boss preventing wave completion. Defeat must take priority.
- Verify one free manual build, paid construction, tower upgrade caps, area damage and slowing. Ship upgrades initially cost 35 and 25.
- Verify that all six panels pause combat and purchases apply once. Confirm research prerequisites, alternative modes, profile reload and one-use salvage recovery.
- Check both rings, all eight attacks, calibration and temporary module cleanup. Confirm actual armor and HP loss and test a lethal splash.
- Check legacy profiles, species discovery, changes to future spawns, rewards for larger enemies, lure cooldown and persistence on close.
- Check both forms per defense, postponed choices, automated upgrades, branch isolation, in-flight shots and field cleanup.
- Test each reaction, same-type recovery, independent groups, field consumption and lethal triggers. Inspect coverage after recalibration and confirm totals reset.
- Check sixth-volley charge, per-target armor, chain depth, sound, motion, and the 200-enemy chain payout.
- Test restart after defeat twice, including controls, timers, model cleanup and activated abilities. Run the [load scenarios](README.md#measure-combat-load) in a window and headless.
- Verify module offer rarity, boss guarantees and rerolls near exhaustion. Check per-pad totals and records after defeat.
- Exercise all three boss casts, interruptions, recovery, summon rewards and an early quota before the boss arrives.
- Check wave-limited offers, nonlethal payments, shield feedback, audio priorities, motion settings and restart.

## 0.6.4 checks

Godot 4.8 Standard passed 523 headless checks across 11 suites. Windowed checks passed 84 per resolution at 1280 × 720 and 960 × 540, including mouse and keyboard interaction with transmissions, module cards and the restart button. The 600-step disposable launch and headless 200-kill chain test passed.

The 200-target synergy trial with 12 evolved towers reproduced 328 reactions and the same damage per reaction in headless and windowed runs. On an M3 Pro at 1280 × 720 with VSync disabled, 3,600 measured frames averaged 11.35 ms with p95 at 15.86 ms. Node counts returned to 385 in a window and 361 headless. These measurements cover a synthetic encounter. Test late waves with players on target PCs before setting final budgets.

## 0.6.0 checks

Godot 4.8 Standard passed 360 gameplay checks and 46 art checks headless. Both 1280 × 720 and 960 × 540 passed the 46 art checks plus 27 windowed checks. In the 200-target synergy trial, 3,600 measured frames on the M3 Pro at 1280 × 720 with VSync disabled averaged 9.87 ms with p95 at 14.22 ms. The encounter produced the same 328 reactions as 0.5.2 and returned to 282 nodes in a window. Verify readability on target PCs before locking the style.

## 0.5.2 checks

Godot 4.8 Standard passed 360 checks including 53 for synergies. The guide was exercised with mouse and keyboard at 1280 × 720 and 960 × 540. The 200-target synergy trial produced 328 reactions in four dense groups, including the 30 warmup steps. On the M3 Pro at 1280 × 720 with VSync disabled, 3,600 measured frames averaged 9.72 ms with a p95 of 14.90 ms. Node counts returned to 275 in a window and 257 headless.

## 0.5.1 checks

Godot 4.8 Standard passed 307 checks including 53 evolution checks. All 12 pads accepted mouse selections at 1280 × 720 and 960 × 540. The evolved 200-target trial on an M3 Pro at 1280 × 720 measured 6.90 ms mean and 7.56 ms p95 over 3,600 steps. Node counts returned to 236 in a window and 218 headless.

In two scripted stress runs starting with all sockets evolved, all modules, rank-two species, maximum density and repeated lures, all-A reached wave 13 and all-B reached wave 12. These artificial starting conditions exercise interactions. They do not measure progression speed or establish a preferred path.

## 0.4.0 checks

On an M3 Pro with the compatibility renderer at 1280 × 720, the 200-enemy scenario measured 4.17 ms mean and 5.40 ms p95 with the ship gun alone. The extra 24-shot burst case measured 4.45 ms mean and 6.27 ms p95. The 3,600-step run with all 12 sockets occupied and 200 zero-speed targets measured 4.73 ms mean and 6.33 ms p95.

The 200-kill chain test measured 11.60 ms p95 and 26.43 ms worst frame after reducing the detail of older effects. Each of four trials awarded 1,000 salvage. All scenarios returned to 214 nodes in a window and 208 headless after restart. Frame times are local observations. Recheck mixed encounters on target PCs.

In a single seeded exercise at 60 Hz the ship alone fell on wave 3 after 58 s. Filling all 12 sockets, taking the first offered module each time and buying ship upgrades reached wave 11 in a 232 s run. Enabling all species at rank two, maximum density and repeated lures led to defeat on wave 9 after 85 s. These observations guide playtests and do not establish balance.

## Historical baseline

### Step 4 measurements

At step 4, all 93 gameplay checks passed on Godot 4.8 stable. A separate comparison with `f884cb1` matched run stats, timers and combat state hashes for 34,695 steps at 60 and 15 Hz. The comparison seeded each spawn independently because removing random IDs changed how many random numbers each spawn consumes.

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
