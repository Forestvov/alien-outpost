extends SceneTree

const Game := preload("res://expedition.tscn")
const Session := preload("res://scripts/expedition.gd")
const STEP := 1.0 / 30
var failed := false


func _initialize() -> void:
    _run.call_deferred()


func _run() -> void:
    for policy: String in ["idle", "pressure", "balanced"]:
        await _simulate(policy)
    quit(1 if failed else 0)


func _simulate(policy: String) -> void:
    var game := Game.instantiate() as Session
    game.checkpoint.path = ""
    root.add_child(game)
    game.set_process(false)
    seed(1234)
    game.population.rng.seed = 12
    game.economy.rng.seed = 401
    game.modules.rng.seed = 920
    var first := -1.0
    var goals := PackedStringArray(["pace","runner","salvage","cannon","mortar","cryo","drive","group","fork","blast","plating","arc","shield","drive","cannon"])
    if policy == "pressure":
        goals = PackedStringArray(["pace","group","limit","pace","bulk","pace","group","elite","bulk","group","limit"])
    var index := 0
    if policy == "balanced":
        game._open_pad(0)
        game._build(0,0)
    for frame in 30 * 300:
        game._process(STEP)
        if frame % 30 == 0:
            await process_frame
            if game.state.credits >= 20 and first < 0:
                first = game.state.elapsed
            if policy == "idle":
                continue
            if index < goals.size():
                var id := goals[index]
                var n := game.tree.level(id)
                game._buy(id)
                if game.tree.level(id) > n:
                    index += 1
            if policy == "balanced":
                if game.modules.pending:
                    game._pick()
                    game._install(game.modules.choices[0])
                if frame % 300 == 0:
                    var pad := int(frame / 300) % 6
                    var tower := game.arena.defenses.slots[pad]
                    var kind: int = [0,1,2,0,1,2][pad]
                    if not tower and game.tree.level(game.systems.TOWERS[kind]) == 0:
                        kind = 0
                    game._open_pad(pad)
                    game._build(pad,-1 if tower else kind)
                    if tower and tower.can_evolve():
                        game._evolve(pad,0)
                    game._close_menus()
    print("Pacing ", policy, " first=", snappedf(first,0.1)," kills=",game.state.total_kills,
        " scrap=",game.state.earned," peak=",game.stats.peak," overloads=",game.stats.overloads," purchased=",index)
    if first < 10 or first > 20:
        failed = true
    game._challenge()
    game._accept()
    for i in 30 * 80:
        game._process(STEP)
        if i % 30 == 0:
            await process_frame
        if game.trials.mode == Session.Mode.FARM:
            break
    print("Trial ",policy," cleared=",game.trials.cleared," at=", snappedf(game.state.elapsed,0.1)," hull=",game.reactor.hp)
    if game.trials.cleared != int(policy == "balanced"):
        failed = true
    game.free()
