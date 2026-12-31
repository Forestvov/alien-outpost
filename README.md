# Alien Outpost 0.10.8

Single-player incremental tower defense in Godot 4.8 Standard. Import `project.godot` and press F5. Select English or Russian and choose one of three independent expedition slots. The first slot resumes the original expedition. Sound, reduced motion and antialiasing can be toggled from the menu.

![Expedition field](docs/field.png)

[Launcher](docs/menu.png) · [Systems drawer](docs/systems.png) · [Field encounter](docs/encounter.png) · [Arsenal](docs/armory.png) · [Evolution choice](docs/branch.png) · [Mechanics and verification](docs/EXPEDITION.md#verification-notes)

[First discoveries](docs/discovery.png) · [Technology map](docs/blueprints.png) · [Weapon comparison](docs/grades.png) · [Population](docs/population.png) · [Rare strains](docs/rares.png) · [Assault preview](docs/assault.png) · [Prestige choices](docs/prestige.png) · [Permanent tree](docs/cores.png) · [Upgraded ship](docs/ship.png) · [Economy and technical guide](docs/EXPEDITION.md)

## Play the expedition

The shield shows current and maximum hull integrity. Click the speed control beside it to change speed. The top right button previews the next trial or the next prestige cycle. Click a lit plus on a pad to build, or click a turret to inspect it. Hover to reveal its grade. Buy ship damage and range on the technology chart.

Use the four squares beside Technology for species, modules, synergies, journal, permanent research and sound or motion settings. The lower right shows lure and unlocked pulse controls. The chip appears when a module is available. Hover a balance for its name, exact total and available income rate.

Place the free machine gun on a central socket. The field stays in farm mode until you start an assault. Spend 30 salvage on the runner to earn biomass. Use the first clearance and 12 biomass plus 110 salvage to unlock shells for chitin. After wave two, unlock the spitter for plasma. Inspect drops, spawn shares and income per minute on the technology chart. Focus production by investing in a species, its guaranteed escorts and its kill rewards. Purchased ranks stay fully active for the cycle. Old saves resume with all paid ranks applied.

| Key | Action |
| --- | --- |
| T | Explore up to 95 nodes. Drag to pan, scroll to zoom, click for details. Обзор fits discovered nodes and Центр returns to the ship |
| B | Jump to the crawler on the same chart. Use the bottom row for owned species and Частота и стая for group controls |
| W | Preview threats, rewards and the next discovery. Confirm the next trial. After three clears, choose an inheritance and confirm a voluntary prestige |
| K | Spend cores on 19 permanent technologies. Trade materials, switch weapon modifiers and manage unlocked systems |
| F | Cycle through ×1, ×2 and ×3 simulation speed. Opening a menu pauses combat |
| H | Hide or show the bottom controls and resources |
| F11 | Switch between windowed and fullscreen display |
| Esc | Close the drawer or active panel first. From the farm, save and return to the launcher. Finish the trial before leaving |
| J | Review cycle DPS, lifetime totals, species, achievements, prestige history and inherited choices |
| M, C, R | Choose modules, inspect weapon synergies or lure a group |
| 1–6, Shift + 1–6 | Select a socket. Unlock the outer ring through research |
| Q, S, V | Fire an unlocked pulse, toggle audio or reduce motion |

A fresh map has six choices. Buy a first rank to reveal neighbors. Buy the runner and defeat one to reveal the material filter. Try Частота → Стая → Гнездо. A new farm starts with 16 attackers and gets four more every 1.5 seconds before upgrades. The second gigantism rank reveals a separate mutation chance. Compare crawler health and base salvage before buying. The species node increases both its share and arrival rate. A first purchase reveals Живучесть for more HP and salvage and Трофей for more loot. Follow the connecting line to Выводок to add up to three guaranteed members of that species per passive pack while there is space. Choose ×1, ×5 or Макс. and check the total price before confirming.

Try Шмыг → Живучесть → Пылеглот to hunt rare biomass carriers. Панцирник and Плевун have rare strains for chitin and plasma. Gold diamonds mark rare arrivals. Increase Гнездо to raise the population limit. Prioritize turret upgrades and hull defenses before investing further in the horde.

All fourteen placeable weapons can reach V in the expedition. Reopen an installed weapon to compare its model, damage and firing interval with the next grade. Choose one of two free specializations at III or press Esc to decide later. A gold III + means that choice is pending. Automatic upgrades wait for your decision on that weapon.

Each trial grants salvage, a module choice and a benefit for this cycle.

1. Choose a researched species with the arrows at the foot of the chart. R calls up to six of that species. Select По весам to use the usual distribution.
2. Open the tower you want to improve. The next valid manual upgrade is free. The factory leaves this kit for you.
3. Enable trophy hunting on the chart. R replaces the first member of the group with a healing captain worth triple loot. Switch it off for ordinary lures.

These benefits reset on prestige. They remain available during final free play.

After three victories press W to review the next cycle. Carry one eligible technology and one purchased weapon blueprint at rank I for free. Each list initially selects its first entry. Click a different choice to replace it or click again to deselect. Esc cancels the entire transfer. A runner and Tesla blueprint let you farm biomass and build a free electric coil immediately. Earlier choices must be selected again to carry them into another cycle. Use J → Наследие to review your choices.

After prestige I, each cycle awards a core at 500, 2,500 and 10,000 kills. I unlocks exchange for discovered materials. II adds switchable weapon modifiers. III mutates every eighth farm or lure enemy. IV lets you automate construction after placing the first gun. V adds a choice of fire or ice for periodic shots by evolved towers. These abilities stack. The [ship](docs/ship.png) changes with each rank and with installed equipment.

Overloading the hull clears the field without evacuation loot. Purchased equipment survives. The last trial at prestige five unlocks perpetual farming. The slots use `user://expedition_v2.cfg`, `user://expedition_2.cfg` and `user://expedition_3.cfg`. Shared preferences live in `user://display_v1.cfg`. A load resumes the economy and installed weapons in farm mode. In-progress trials restart on request. Launch with `-- --no-profile` for a disposable session.

## Demo builds

The first farm event starts after 52 active farm seconds. Meteor showers, golden hordes, magnetic storms, caravans, supply pods and time rifts rotate without replacement. A bounty marker shows the payout multiplier. Leaders heal their pack and the first alien in every 24th arriving pack is a titan.

Six new blueprints branch off the existing chart. Try Medic Trophy → Acid Spray → Plague Gun, Piercing → Graviton, Air Wing → Hive, Satellite → Orbital or Blink → Quantum. Unlock the corresponding materials and trials first. See the [expedition guide](docs/EXPEDITION.md) for all gates.

For a local rebuild, install matching Godot 4.8 Standard export templates and run from the project root.

```sh
mkdir -p build/0.10.8
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --export-release "macOS"
"$GODOT" --headless --path . --export-release "Windows Desktop"
```

Extract `build/0.10.8/AlienOutpost-macOS.zip` before launching on macOS. The universal application is signed ad hoc for internal testing. `build/0.10.8/AlienOutpost.exe` is the Windows x86-64 build with embedded game data. Windows runtime testing and distribution signing are still pending. For a profile-free menu use `-- --no-profile`. Adding `--play` to those user arguments starts a disposable farm directly.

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

The demo suite without flags writes unique disposable files to test the three slots across a relaunch. The in-memory variant also checks RU → EN → RU and the no-profile path.

```sh
"$GODOT" --headless --path . --script res://tests/demo.gd
"$GODOT" --headless --path . --script res://tests/demo.gd -- --no-profile
"$GODOT" --windowed --resolution 1280x720 --path . --script res://tests/demo.gd -- --no-profile
"$GODOT" --windowed --resolution 960x540 --path . --script res://tests/demo.gd -- --no-profile
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd -- --advanced --expedition
```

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
