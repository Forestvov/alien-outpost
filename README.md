# Alien Outpost 0.7.9

Single-player incremental tower defense in Godot 4.8 Standard. Import `project.godot` and press F5 to launch the new expedition. The interface is currently in Russian.

![Staged expedition with all materials discovered](docs/expedition.png)

[Technology map](docs/blueprints.png) · [Population](docs/population.png) · [Assault preview](docs/assault.png) · [Economy and technical guide](docs/EXPEDITION.md)

## Play the expedition

Place the free machine gun on a central socket. The field stays in farm mode until you start an assault. Spend 30 salvage on the runner to earn biomass. Use the first clearance and 12 biomass plus 110 salvage to unlock shells for chitin. After wave two, unlock the spitter for plasma. Inspect drop tables in the laboratory. Target the resources you need by lowering other species weights. A zero-weight population defaults to crawlers.

| Key | Action |
| --- | --- |
| T | Open the 64-node research map. Use the wheel to zoom, drag to move and click a node for details |
| B | Set population weights and intensity within unlocked limits |
| W | Preview and confirm the next trial. After three clears, preview a voluntary prestige |
| K | Spend quantum cores on nine permanent technologies after your first prestige |
| J | Review cycle DPS, lifetime totals, species, achievements and prestige history |
| M, C, R | Choose modules, inspect weapon synergies or lure a group |
| 1–6, Shift + 1–6 | Select a socket. Unlock the outer ring through research |
| Q, S, V, Esc | Fire an unlocked pulse, toggle audio, reduce motion or close a panel |

Overloading the hull clears the field without evacuation loot. Purchased equipment survives. The last trial at prestige five unlocks perpetual farming. Expedition progress uses `user://expedition_v2.cfg`. A load resumes the economy and installed weapons in farm mode. In-progress trials restart on request. Launch with `-- --no-profile` for a disposable session.

## Classic mode • 0.6.4

Open `main.tscn` in the editor and use F6 for automatic waves, transmissions and the original research profile. The following instructions describe this classic scene only.

![Courier under attack in a staged 0.6 encounter](docs/courier_battle.png)

[Landing](docs/landing.png) · [Evolution choice](docs/courier_evolution.png) · [Art direction and sources](docs/ART.md) · [Game design and balance](docs/DESIGN.md)

Earlier in-engine captures include the [synergy guide](docs/synergies.png), [arsenal](docs/arsenal.png), [laboratory](docs/lab.png) and [research](docs/tree.png).

See the [module draft](docs/modules.png) and [defeat report](docs/report.png) in staged examples. Press M for up to three offers, two free rerolls per run and the optional hull market. A completed boss wave offers an epic or legendary first card while available. Records update at defeat.

A healer leads waves 3, 8 and 13, then every five waves. Watch for fast and armored elites from wave 4. Every fifth wave rotates among three bosses. Deal the indicated damage during a [special attack](docs/inspector.png) to interrupt it.

Even waves offer a [transmission](docs/transmission.png). Read it with E, accept the terms, decline for five salvage or leave it until later in the same wave.

[Combat effects](docs/effects.png) distinguish armor hits, critical impacts and blocked attacks. Boss warnings briefly lower other sounds.

### Classic controls

1. Open Godot 4.8 Standard.
2. Import `project.godot` from this folder.
3. Open `main.tscn` and press F6.

The ship fires automatically. Try a free arc coil on the inner ring and use the lure to draw a pack. After four kills, pick a module. Four adult kills also unlock the first optional species. Enable it in the laboratory for more salvage. A boss arrives every fifth wave.

Upgrade any tower twice. Level three opens two [evolution cards](docs/DESIGN.md#tower-evolutions) with 3D previews. Click one to commit for the rest of the run at no extra cost. Esc postpones the choice. Gold `III +` pads can evolve, including towers upgraded by the drone. The two paths are independent per tower. You can recalibrate after evolving.

For a quick test, place a free machine gun and spend 25 then 40 salvage on its upgrades. Choose the minigun for continuous fire or explosive rounds for tight groups.

To try [weapon synergies](docs/DESIGN.md#weapon-synergies), place a free cryo turret on pad 1 and a flamethrower on pad 7 for 35 salvage. Watch for Thermal Shock when both hit the same enemy. Use B to increase crawler health once mutations unlock. Press C to inspect the best pad pairs, trigger counts and damage during a run or after defeat.

By default, every sixth volley from each weapon deals double direct damage. When all five marks under ship damage turn pink, its next volley is critical. A critical kill sets off a chain of up to three blast generations. Try it on a pack from the lure.

White numbers show HP lost, cyan shows armor spent and gold marks a lethal hit. Pink numbers and the critical label take priority on critical hits. Salvage is available immediately as the golden fragments fly home. All six panels pause combat.

| Input | Action |
| --- | --- |
| Pad button or 1–6 | Build, upgrade or recalibrate an inner tower. Pad buttons also work on the outer ring |
| Shift + 1–6 | Select outer pads 7–12 |
| Hover an occupied pad button or the range upgrade | Inspect firing range |
| C | Toggle the synergy guide and pause combat while inspecting reactions |
| M | Choose a temporary module after four kills and after each wave |
| B | Enable discovered species, adjust their size and rewards or increase swarm density |
| R | Attract six extra enemies immediately, with an 18 s cooldown |
| S | Toggle combat sound for this session |
| V | Toggle camera shake and reduce combat and card motion |
| T | Open or close research. Select a node and confirm in the details panel |
| Q | Fire the pulse after unlocking it and beginning a new run |
| E | Read or postpone a transmission |
| Esc | Close the current panel |
| New run button after defeat | Restart with the selected research build |

Access points are earned on defeat. New technology and mode selections apply from the next run. The local profile lives in `user://research_v1.cfg`. Its version is checked before loading. An unreadable or incompatible save disables writes for that session. Use `-- --no-profile` after the engine options for a disposable in-memory profile.

Laboratory changes affect future spawns immediately and persist across runs. Old version 1 profiles start with zero samples and keep existing research. Samples are saved at species discoveries, every 25 samples, on profile changes, defeat and normal window close. Closing the window ends the run without defeat rewards.

## Run gameplay checks

From the repository root, set `GODOT` to the Godot executable. For example, on macOS with the app in Downloads, run the following commands.

```sh
export GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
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
"$GODOT" --windowed --resolution 1280x720 --path . --script res://tests/art.gd
"$GODOT" --windowed --resolution 960x540 --path . --script res://tests/art.gd
```

The suites use isolated profiles. Progression and arsenal checks also write and remove unique test files in the Godot user directory. Each suite exits with a nonzero status on failed checks. Check the output for the final summary and any engine errors. Use a window for visual checks.

## Measure combat load

Run these commands separately with the same Godot binary and display settings.

```sh
"$GODOT" --headless --fixed-fps 60 --path . --script res://tests/combat_load.gd
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd -- --full-arsenal
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd -- --chain
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd -- --evolved
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd -- --synergies
```

The first two commands use 50, 100 or 200 moving enemies at high HP. The ship fires normally. A second pass injects 24 additional shots every 30 steps. Each trial warms up for 30 steps and measures the next 180 at a simulated 60 Hz. The headless run repeats each trial five times. The windowed run measures one trial per scenario.

The third command fills all 12 sockets in catalog order and measures 3,600 steps against 200 targets with 100,000 HP each. Their movement speed is zero. Disc knockback still applies.

The fourth command starts eight chains among 200 stationary targets. After one warmup, it records three trials of 90 frames. Each must award 200 kills and 1,000 salvage, exhaust the damage queue and restore the initial node count on restart. The fifth command repeats the 12-tower scenario with level-three towers and a mix of both evolution paths.

The final command groups 200 high-HP targets in four clusters under 12 evolved towers. It reports reaction counts and actual damage in guide order and fails if any reaction deals zero total damage. All special scenarios support the headless flags above.

Use the headless `tick_mean` and `tick_p95` to compare simulation work, including injected shots. Windowed `frame_mean` and `frame_p95` measure elapsed time between frames, including engine and display overhead. All timings are in microseconds. Check peak projectile counts and the node count after each restart. The script fails if the enemy count, reactor HP or post-reset node count drifts.

See the [contributor guide](AGENTS.md), [roadmap](ROADMAP.md) and [changelog](CHANGELOG.md).
