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
    await _journey()
    await _compare_income()
    for ranks: Vector3i in [Vector3i.ZERO,Vector3i.ONE,Vector3i(4,2,4),Vector3i(8,4,8)]:
        await _density(ranks)
    quit(1 if failed else 0)


func _simulate(policy: String) -> void:
    var game := Game.instantiate() as Session
    game.checkpoint.path = ""
    root.add_child(game)
    game.set_process(false)
    seed(1234)
    game.migration.rng.seed = 789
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
    if first < 3 or first > 15:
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


# Equal active weight and kill capacity. Isolate supply from tower placement and DPS.
func _income(target: String, hunt: bool) -> Dictionary:
    var game := Game.instantiate() as Session
    game.checkpoint.path = ""
    root.add_child(game)
    game.set_process(false)
    seed(1234)
    game.migration.rng.seed = 789
    game.population.rng.seed = 95
    game.economy.rng.seed = 105
    game.trials.cleared = 3
    var tree := game.tree
    tree.levels.assign({"runner":3,"shell":3,"spitter":3,"pace":1,"group":1,"limit":1,
        "runner_hp":1,"shell_hp":1,"spitter_hp":1,"runner_pay":1,"shell_pay":1,"spitter_pay":1,
        "sprout":2,"geode":2,"beacon":2})
    tree.reveal()
    game.economy.reveal(tree,game.state.wallet)
    if target:
        for id: String in ["runner","shell","spitter"]:
            tree.levels[id] = 5 if id == target else 2
    game.population.hunt = hunt
    game.population.lure_id = target
    for frame in 30*60:
        if frame % (19*30) == 0:
            game._lure()
        game._process(STEP)
        for enemy: Session.Arena.Enemy in game.arena.enemies.duplicate():
            enemy.take_damage(999)
        if frame % 30 == 0:
            await process_frame
    var result := game.state.wallet.balances.duplicate()
    print("Income ",target if target else "mixed"," hunt=",hunt," kills=",game.state.total_kills," ",result)
    game.free()
    return result


func _compare_income() -> void:
    var mixed := await _income("",false)
    for id: String in ["","runner","shell","spitter"]:
        var ordinary := mixed if id == "" else await _income(id,false)
        var hunt := await _income(id,true)
        if hunt.scrap <= ordinary.scrap:
            printerr("FAIL: no hunting premium ",id)
            failed = true
        if id:
            var key: String = Session.Economy.Materials.PRIMARY[id]
            if ordinary[key] <= mixed[key] or hunt[key] <= ordinary[key]:
                printerr("FAIL: no specialization premium ",id)
                failed = true


func _density(ranks: Vector3i) -> void:
    var game := Game.instantiate() as Session
    game.checkpoint.path = ""
    root.add_child(game)
    game.set_process(false)
    seed(1234)
    game.migration.rng.seed = 789
    game.population.rng.seed = 1234
    game.state.credits = 50000
    for i in 3:
        for j in ranks[i]:
            game._buy(["pace","group","limit"][i])
    game._open_pad(0)
    game._build(0,0)
    game._close_menus()
    var total := 0
    for frame in 30*60:
        game._process(STEP)
        total += game.arena.enemies.size()
        if frame % 30 == 0:
            await process_frame
    var average := total / 1800.0
    print("Density ",ranks," kills=",game.state.total_kills," mean=",average," peak=",game.stats.peak,
        " overloads=",game.stats.overloads)
    if game.stats.peak > game.population.cap(game.tree) or (ranks == Vector3i.ONE and average < 30):
        printerr("FAIL: population density ",ranks)
        failed = true
    game.free()


# A fresh profile with real loot, paid upgrades and no synthetic kills.
func _journey() -> void:
    var game := Game.instantiate() as Session
    game.checkpoint.path = ""
    root.add_child(game)
    game.set_process(false)
    seed(1234)
    game.migration.rng.seed = 789
    game.population.rng.seed = 12
    game.economy.rng.seed = 401
    game.modules.rng.seed = 920
    var route := ["cannon","runner","salvage","mortar","cryo","drive","fork","blast","plating","arc",
        "shield","pace","group","limit","plating","drive","scope","cannon","slots","repair_drone",
        "shell","shell","brood","mill","rail","salvo","keen","pierce","cannon","slots","drive",
        "spitter","coil","yield","trade","bot","wing","slots","drive","cannon","keen","lethal","plating"]
    var index := 0
    var pad := 0
    var next_trial := 300
    for frame in 30*900:
        game._process(STEP)
        if frame % 30 != 0:
            continue
        await process_frame
        var second := int(frame/30)
        if game.trials.cleared == 3:
            game._challenge()
            game._accept()
            print("First prestige at ",second," s, kills=",game.stats.prior_kills," overloads=",game.stats.overloads)
            break
        if game.trials.mode != Session.Mode.FARM:
            continue
        if game.modules.pending:
            game._pick()
            game._install(game.modules.choices[0])
        if index < route.size():
            var id: String = route[index]
            var prior := game.tree.level(id)
            game._buy(id)
            if game.tree.level(id) > prior or prior == game.tree.book.plans[id].cap:
                index += 1
        if second % 5 == 0:
            pad %= game.systems.slots(game.tree)
            var tower := game.arena.defenses.slots[pad]
            var kind: int = [0,1,2,0,1,3,1,2,4,0,1,3][pad]
            if kind and not game.tree.level(game.systems.TOWERS[kind]):
                kind = 0
            game._open_pad(pad)
            game._build(pad,-1 if tower else kind)
            if tower and tower.can_evolve():
                game._evolve(pad,0)
            game._close_menus()
            pad += 1
        if second >= next_trial:
            print("Paid trial ",game.trials.cleared+1," at ",second," hull=",game.reactor.hp," purchases=",index)
            game._challenge()
            game._accept()
            next_trial += 120
    if game.tree.prestige != 1:
        printerr("FAIL: no prestige by 900 s")
        failed = true
    game.free()
