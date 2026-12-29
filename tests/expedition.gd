extends SceneTree

const Game := preload("res://expedition.tscn")
const Session := preload("res://scripts/expedition.gd")
var game: Session
var path := "user://test_expedition_%s.cfg" % Time.get_ticks_usec()
var failures := 0
var checks := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        printerr("FAIL: ", label)
        failures += 1


func _open() -> void:
    if is_instance_valid(game):
        game.free()
    game = Game.instantiate() as Session
    game.checkpoint.path = path
    root.add_child(game)
    game.set_process(false)


func _run() -> void:
    seed(12345)
    _open()
    _cases()
    game.free()
    if FileAccess.file_exists(path):
        DirAccess.remove_absolute(path)
    print("Expedition checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _cases() -> void:
    for i in 1800:
        game._process(1.0 / 60)
    _check(game.state.total_kills >= 8 and game.trials.cleared == 0, "endless farm")
    game._open_pad(0)
    game._build(0, 0)
    game._challenge()
    game._accept()
    game._process(1)
    game._challenge()
    game._accept()
    _check(game.trials.clock == 2 and game.arena.enemies.is_empty(), "single countdown")
    game._process(2)
    var credits := game.state.credits
    game.reactor.hp = 0
    game._process(0.01)
    _check(game.state.credits == credits and game.trials.cleared == 0 and game.arena.enemies.is_empty(), "emergency")
    _open()
    _check(game.state.credits == credits and game.arena.defenses.slots[0] != null and game.reactor.hp == 100, "reload")
    game._challenge()
    game._accept()
    for i in 1500:
        game._process(0.02)
        for unit in game.arena.enemies.duplicate():
            unit.take_damage(9999)
        if game.trials.cleared:
            break
    _check(game.trials.cleared == 1 and game.trials.mode == Session.Mode.FARM, "clear")
    _open()
    _check(game.trials.cleared == 1 and game.state.credits > credits, "saved reward")
    game._lab()
    game._buy("runner")
    game._adjust("crawler",-1)
    game.population.spawn(game.arena, game.tree, 40)
    _check(game.arena.enemies.size() == 12 and game.arena.enemies.back().spec == game.director.RUNNER, "population and cap")
    game._adjust("runner",-1)
    _open()
    _check(game.tree.level("runner") == 1 and game.population.sample(game.tree) == 0, "saved weights and fallback")
    _check(game.state.wallet.balances.has("bio") and not game.state.wallet.balances.has("shell"), "discovery")
    var coins := game.state.credits
    game._buy("shell")
    _check(game.state.credits == coins and not game.tree.level("shell"), "atomic mixed cost")
    for i in 12:
        game.arena.spawn_enemy(1, game.director.RUNNER).take_damage(100)
    _check(game.state.wallet.amount("bio") == 12, "bio drop")
    game._buy("shell")
    _check(game.tree.level("shell") == 1 and game.state.wallet.amount("bio") == 0, "combined price")
    game._close_menus()
    for i in 14:
        game.arena.spawn_enemy(1, game.director.SHELL).take_damage(100)
    game._save()
    _open()
    _check(game.state.wallet.amount("shell") == 14 and game.state.wallet.amount("ion") == 0, "persist materials")
    game._buy("spitter")
    _check(not game.tree.level("spitter"), "wave lock")
    _check(not game.state.wallet.pay({"bio":-1}), "reject malformed cost")
    game._research()
    _check(game.graph.visible and game.graph.positions.size() >= 50, "graph")
    var ready: Array[String] = []
    for pass_index in 10:
        for plan: Session.Growth.Book.Plan in game.tree.book.plans.values():
            if plan.id in ready:
                continue
            var reachable := true
            for key in plan.needs:
                reachable = reachable and key in ready
            if reachable:
                ready.append(plan.id)
    _check(ready.size() == game.tree.book.plans.size(), "acyclic graph")
    game._buy("cannon")
    _check(game.state.turret_damage == 2, "cannon applied")
    _open()
    _check(game.state.turret_damage == 2 and game.tree.level("cannon") == 1, "no duplicate effect")
    game._open_pad(9)
    _check(not game.hud.builder.visible, "locked socket")
    game._open_pad(1)
    game._build(1,1)
    _check(game.hud.builder.choice[1].disabled and not game.arena.defenses.slots[1], "weapon lock")
    game._close_menus()
    game.state.credits = 1000
    game._buy("mortar")
    game._open_pad(1)
    game._build(1,1)
    game._buy("plating")
    game._buy("slots")
    game._buy("drive")
    _open()
    _check(game.arena.defenses.slots[1].spec.kind == 1 and game.systems.slots(game.tree) == 8, "unlock and build")
    _check(game.reactor.capacity == 120 and game.reactor.hp == 120 and game.arena.fire_multiplier > 1, "hull and speed")
    for wave in [2,3]:
        game._challenge()
        _check(game.brief.visible and game.brief.copy.text.contains("Награда"), "preview")
        game._accept()
        game._process(3.01)
        if wave == 3:
            _check(game.arena.boss != null and game.arena.boss.hp > 0, "boss")
        else:
            _check(game.arena.enemies.front().elite != 0, "captain")
        for i in 1500:
            for unit in game.arena.enemies.duplicate():
                unit.take_damage(9999)
            game._process(0.02)
            if game.trials.cleared == wave:
                break
        var paid := game.state.credits
        game._finish(true)
        _check(game.trials.cleared == wave and game.state.credits == paid, "one reward")
        _open()
        _check(game.trials.cleared == wave, "trial saved")
    game._challenge()
    _check(game.brief.prestige and game.tree.prestige == 0, "opt in only")
    game._accept()
    game._accept()
    _open()
    _check(game.tree.prestige == 1 and game.state.wallet.amount("core") == 4, "prestige once")
    _check(game.state.credits == 0 and not game.tree.level("runner") and not game.state.wallet.balances.has("bio"), "cycle reset")
    _check(game.arena.defenses.slots[0] == null and game.trials.cleared == 0 and game.state.turret_damage == 1, "defense reset")
    game._cores()
    game._buy("resonance")
    _check(game.state.wallet.amount("core") == 2, "permanent purchase")
    game._close_menus()
    for rank in range(2,6):
        game.trials.cleared = 3
        var before := game.state.wallet.amount("core")
        game._challenge()
        game._accept()
        _open()
        _check(game.tree.prestige == rank and game.state.wallet.amount("core") == before + 4 + rank, "permanent carry")
    game.trials.cleared = 3
    game._challenge()
    game._advance_rank()
    _check(game.tree.prestige == 5 and not game.brief.visible and game.trials.cleared == 3, "final free play")
    _check(game.stats.history.size() == 5 and game.stats.history.front().cores == 4, "prestige history")
    _check(game.stats.prior_kills > 0 and not game.stats.species.is_empty(), "archive")
    game._logbook()
    var elapsed := game.state.elapsed
    game._process(2)
    _check(game.state.elapsed == elapsed and game.logbook.visible, "logbook pause")
    game._close_menus()
    var file := ConfigFile.new()
    file.load(path)
    file.set_value("sites","0",[900,3,0,9])
    file.save(path)
    var broken := FileAccess.get_file_as_string(path)
    _open()
    game._save()
    _check(not game.checkpoint.writable and FileAccess.get_file_as_string(path) == broken, "invalid data protected")
    file.clear()
    file.set_value("profile","version",1)
    file.set_value("fauna","samples",26)
    file.save(path)
    var previous := FileAccess.get_file_as_string(path)
    game.stats.import_classic(path)
    game.stats.import_classic(path)
    _check(game.stats.species.size() == 6 and game.stats.achievements.size() == 1, "idempotent legacy journal")
    _check(FileAccess.get_file_as_string(path) == previous, "classic unchanged")
    DirAccess.remove_absolute(path)
    _open()
    game._challenge()
    game._accept()
    game._process(3.1)
    game._save()
    _open()
    _check(game.trials.cleared == 0 and game.trials.mode == Session.Mode.FARM and game.state.credits == 0, "resume without win")
    _economy()


func _economy() -> void:
    var wallet := game.state.wallet
    var e := game.economy
    var tree := game.tree
    _check(wallet.balances.size() == 1 and wallet.balances.has("scrap"), "fresh visibility")
    game.state.credits = 10000
    game.arena.spawn_enemy(1,game.director.RUNNER).take_damage(50)
    _check(not wallet.balances.has("bio"), "locked drop")
    game._buy("runner")
    game._adjust("crawler",-1)
    game._close_menus()
    for i in 35:
        game._farm()
        game.arena.enemies.back().take_damage(999)
    _check(wallet.amount("bio") == 35, "target biomass")
    game._buy("culture")
    game._farm()
    game.arena.enemies.back().take_damage(999)
    _check(wallet.amount("bio") == 31, "yield scales")
    game.trials.cleared = 1
    game._buy("shell")
    game._adjust("runner",-1)
    game._close_menus()
    for i in 30:
        game._farm()
        game.arena.enemies.back().take_damage(999)
    _check(wallet.amount("shell") == 30, "target shell")
    game.trials.cleared = 2
    game._buy("spitter")
    game._adjust("shell",-1)
    game._close_menus()
    for i in 15:
        game._farm()
        game.arena.enemies.back().take_damage(999)
    _check(wallet.amount("ion") == 15, "target ion")
    var after := wallet.balances.duplicate()
    _check(not wallet.pay({"ion":16,"bio":1,"scrap":2}) and after == wallet.balances, "atomic failure")
    game._buy("coil")
    e.roll("spitter",tree,wallet,100.0,100)
    _check(wallet.amount("ion") == 12, "ion refinement")
    game._save()
    var prior := wallet.balances.duplicate()
    _open()
    _check(prior == game.state.wallet.balances, "full resource checkpoint")
