# Alien Outpost

A playable isometric defense prototype for PC. The working title may change before release. The original prototype is tagged `v0.2`. Development toward 0.3 is in progress.

## Play

1. Open Godot 4.8 Standard.
2. Import `project.godot` from this folder.
3. Press F5 to run the project.

The turret automatically fires at the nearest alien in range. Each kill earns five credits. Check reactor health and resources along the top of the screen. Use the bottom-right buttons to upgrade damage or range. Protect the reactor for as many waves as possible. After defeat, use the restart button on the bottom bar to start a fresh run. The current interface is in Russian.

## Run gameplay checks

From the repository root, set `GODOT` to the Godot executable. For example, on macOS with the app in Downloads, run the following commands.

```sh
export GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --script res://tests/gameplay.gd
```

The seeded suite exercises the main scene and exits with a nonzero status on failed checks. Check the output for the final summary and any engine errors. Use a window for visual checks.

## Measure combat load

Run these commands separately with the same Godot binary and display settings.

```sh
"$GODOT" --headless --fixed-fps 60 --path . --script res://tests/combat_load.gd
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd
```

Each scenario holds 50, 100 or 200 moving enemies at high HP. The turret fires normally. A second pass injects 24 additional shots every 30 steps. Each trial warms up for 30 steps and measures the next 180 at a simulated 60 Hz. The headless run repeats each trial five times. The windowed run measures one trial per scenario.

Use the headless `tick_mean` and `tick_p95` to compare simulation work, including injected shots. Windowed `frame_mean` and `frame_p95` measure elapsed time between frames, including engine and display overhead. All timings are in microseconds. Check peak projectile counts and the node count after each restart. The script fails if the enemy count, reactor HP or post-reset node count drifts.

See the [contributor guide](AGENTS.md), [roadmap](ROADMAP.md) and [changelog](CHANGELOG.md).
