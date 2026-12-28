extends SceneTree

const Main := preload("res://scripts/main.gd")
const Game := preload("res://main.tscn")
const Research := preload("res://progression/research.gd")
const Director := preload("res://run/wave_director.gd")
const Enemy := preload("res://combat/enemy.gd")

var game: Main
var checks := 0
var failures := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(passed: bool, message: String) -> void:
    checks += 1
    if not passed:
        failures += 1
        printerr("FAIL: ", message)


func _run() -> void:
    game = Game.instantiate() as Main
    game.research.path = ""
    root.add_child(game)
    game.set_process(false)
    seed(12345)
    _construction()
    _variants()
    _boss()
    _skills()
    _profile()
    print("Progression checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _construction() -> void:
    var d := game.arena.defenses
    game.hud.pads[0].pressed.emit()
    game._process(2)
    _check(game.hud.builder.visible and game.spawn_timer == 1, "Construction pauses the run")
    game.hud.builder.choice[1].pressed.emit()
    _check(d.slots[0].spec == d.OPTIONS[1] and game.state.credits == 0, "One free mortar")
    game._open_pad(1)
    game._build(1, 0)
    _check(d.slots[1] == null and game.state.credits == 0, "No second free build")
    game.state.credits = 200
    game._build(1, 0)
    game._open_pad(2)
    game._build(2, 2)
    _check(d.slots[1] != null and d.slots[2] != null and game.state.credits == 145, "Paid builds")
    for i in 3:
        game._open_pad(0)
        game._build(0, -1)
    _check(d.slots[0].level == 3 and game.state.credits == 50, "Upgrade price and cap")
    game._restart()
    _check(d.slots.count(null) == 12 and d.free_build, "Clear towers on restart")


func _target(offset: float) -> Enemy:
    var enemy := game.arena.spawn_enemy(1)
    enemy.position = game.reactor.position + Vector2(offset, 0)
    enemy.speed = 0
    return enemy


func _variants() -> void:
    var a := game.arena
    var shell := a.spawn_enemy(3, Director.SHELL)
    var hp := shell.hp
    shell.take_damage(2)
    _check(shell.armor == 0 and shell.hp == hp, "Armor absorbs damage first")
    var runner := a.spawn_enemy(2, Director.RUNNER)
    runner.position = Vector2(300, 365)
    runner.age = 2.7
    runner.advance(0.1, a.reactor)
    _check(runner.position.x - 300 > runner.speed * 0.2, "Runner rush")
    for kind in 3:
        game._restart()
        game._open_pad(0)
        game._build(0, kind)
        var one := _target(-190)
        var two := _target(-160)
        a.turret.cooldown = 2
        a.advance(0.12, 1)
        if kind == 0:
            _check(one.hp == 1 and two.hp == 2, "Gun hits only the nearest")
        elif kind == 1:
            _check(a.enemies.is_empty() and game.state.credits == 10, "Mortar blast gives two kills")
        else:
            _check(one.slow > 0 and two.slow > 0 and two.hp == 1, "Cryo deals area slow")
    game._restart()


func _boss() -> void:
    game.state.wave = 5
    game._process(1)
    var boss := game.arena.boss
    _check(boss != null and boss.spec == Director.BOSS, "Boss at wave five")
    game.state.kills = 40
    game._process(0.01)
    _check(game.state.wave == 5, "Living boss blocks wave completion")
    boss.take_damage(500)
    game._process(0.01)
    _check(game.state.wave == 6 and game.state.credits == 30, "Boss reward and wave advance")
    game._restart()


func _skills() -> void:
    var data := game.research
    _check(not data.buy("fork"), "No free research")
    data.points = 100
    _check(not data.buy("salvo") and not data.buy("unknown"), "Reject locked or unknown nodes")
    game._research()
    game._process(5)
    _check(game.spawn_timer == 1, "Tree pauses the run")
    game.hud.research.action.pressed.emit()
    _check(data.active("fork") and game.state.programs.is_empty(), "Research takes effect next run")
    game._research()
    for id in Research.IDS:
        if id != "fork":
            _check(data.buy(id), "Can unlock " + id)
    var balance := data.points
    _check(data.buy("blast") and not data.active("hunt") and data.points == balance, "Switch for free")
    _check(data.build().size() == 18, "One alternative per branch")
    data.buy("shield")
    game._restart()
    game.reactor.take_damage(1)
    _check(game.reactor.hp == 100 and not game.reactor.barrier, "First hit blocked")
    game.reactor.take_damage(500)
    _check(game.reactor.hp == 30 and not game.reactor.spare, "Single emergency hull")
    game.arena.begin_wave(3)
    _check(game.reactor.hp == 38 and game.arena.defenses.slots[0].level == 2, "Drone and repair")
    _target(-160)
    _target(315)
    game._pulse()
    _check(game.arena.enemies.is_empty() and game.state.pulse_time == 22, "Map pulse and recharge")
    _target(140)
    game._pulse()
    _check(game.arena.enemies.size() == 1, "Pulse cooldown")
    game.state.credits = 125
    game.reactor.take_damage(1)
    game.reactor.take_damage(500)
    game._process(0.01)
    var reward := data.points
    game._process(4)
    _check(reward > balance and data.points == reward, "Exactly one defeat reward")
    game.hud.restart_button.pressed.emit()
    _check(game.state.credits == 25 and data.carry == 0, "Cargo recovery consumed once")


func _profile() -> void:
    var file := "user://test_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
    var data := game.research
    data.path = file
    data.carry = 15
    _check(data.save_profile() and data.save_profile(), "Create and replace profile")
    var fresh := Game.instantiate() as Main
    fresh.research.path = file
    root.add_child(fresh)
    fresh.set_process(false)
    _check(fresh.research.points == data.points and fresh.research.known.size() == 24, "Load progress")
    _check(fresh.state.credits == 15 and "blast" in fresh.state.programs and not "hunt" in fresh.state.programs, "Restore loadout")
    var again := Research.new()
    again.path = file
    again.load_profile()
    _check(again.carry == 0, "Reserve removed from disk after launch")
    fresh.free()
    var incompatible := ConfigFile.new()
    incompatible.set_value("profile", "version", 999)
    incompatible.save(file)
    again.load_profile()
    _check(not again.writable and not again.save_profile(), "Preserve unknown save version")
    DirAccess.remove_absolute(file)
