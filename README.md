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

See the [contributor guide](AGENTS.md), [roadmap](ROADMAP.md) and [changelog](CHANGELOG.md).
