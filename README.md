# Alien Outpost

A single-player isometric tower defense, roguelite and incremental prototype for PC. Defend a crashed ship, build defenses and recover permanent technology after defeat. The working title may change before release. The original prototype is tagged `v0.2`.

[Battle preview](docs/battle.png) · [Research preview](docs/tree.png) · [Game design and balance](docs/DESIGN.md)

The previews are in-engine captures of a staged boss encounter and a test research profile.

## Play

1. Open Godot 4.8 Standard.
2. Import `project.godot` from this folder.
3. Press F5 to run the project. The current interface is in Russian.

The ship fires automatically. Press a numbered pad to install a free first defense. Spend salvage from kills on more towers, tower levels or the ship's own damage and range. A boss arrives every fifth wave.

| Input | Action |
| --- | --- |
| Pad button or 1–6 | Open construction or upgrade a tower. Both construction and research pause combat |
| Hover an occupied pad button or the range upgrade | Inspect firing range |
| T | Open or close research. Select a node and confirm in the details panel |
| Q | Fire the pulse after unlocking it and beginning a new run |
| Esc | Close the current panel |
| New run button after defeat | Restart with the selected research build |

Access points are earned on defeat. New technology and mode selections apply from the next run. The local profile lives in `user://research_v1.cfg`. Its version is checked before loading. An unreadable or incompatible save disables writes for that session. Use `-- --no-profile` after the engine options for a disposable in-memory profile.

## Run gameplay checks

From the repository root, set `GODOT` to the Godot executable. For example, on macOS with the app in Downloads, run the following commands.

```sh
export GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --script res://tests/gameplay.gd
"$GODOT" --headless --path . --script res://tests/progression.gd
```

The suites use isolated profiles. The progression suite also writes and removes a unique test file in the Godot user directory. Each suite exits with a nonzero status on failed checks. Check the output for the final summary and any engine errors. Use a window for visual checks.

## Measure combat load

Run these commands separately with the same Godot binary and display settings.

```sh
"$GODOT" --headless --fixed-fps 60 --path . --script res://tests/combat_load.gd
"$GODOT" --windowed --disable-vsync --path . --script res://tests/combat_load.gd
```

Each scenario holds 50, 100 or 200 moving enemies at high HP. The turret fires normally. A second pass injects 24 additional shots every 30 steps. Each trial warms up for 30 steps and measures the next 180 at a simulated 60 Hz. The headless run repeats each trial five times. The windowed run measures one trial per scenario.

Use the headless `tick_mean` and `tick_p95` to compare simulation work, including injected shots. Windowed `frame_mean` and `frame_p95` measure elapsed time between frames, including engine and display overhead. All timings are in microseconds. Check peak projectile counts and the node count after each restart. The script fails if the enemy count, reactor HP or post-reset node count drifts.

See the [contributor guide](AGENTS.md), [roadmap](ROADMAP.md) and [changelog](CHANGELOG.md).
