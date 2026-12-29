extends SceneTree

const Main := preload("res://scripts/main.gd")
const Game := preload("res://main.tscn")
const Enemy := preload("res://combat/enemy.gd")
const Tower := preload("res://combat/turret.gd")
const Modules := preload("res://run/modules.gd")
var game: Main
var a: Main.Arena
var checks := 0
var failures := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(condition: bool, label: String) -> void:
    checks += 1
    if not condition:
        printerr("FAIL: ", label)
        failures += 1


func _reset() -> void:
    game._restart()
    game.spawn_timer = 100
    a.turret.cooldown = 100


func _target(pos: Vector2 = Vector2(525, 335)) -> Enemy:
    var enemy := a.spawn_enemy(1)
    enemy.position = pos
    enemy.hp = 100
    enemy.max_hp = 100
    enemy.speed = 0
    return enemy


func _run() -> void:
    game = Game.instantiate() as Main
    game.research.path = ""
    root.add_child(game)
    game.set_process(false)
    a = game.arena
    seed(12345)
    _reset()
    _cases()
    print("Encounter checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _boss(wave: int) -> Enemy:
    _reset()
    game.state.wave = wave
    game._spawn()
    game.spawn_timer = 100
    a.boss.position = Vector2(220, 260)
    a.boss.speed = 0
    game._process(1.81)
    _check(a.encounters.cast > 0 and game.hud.telegraph.visible, "Attack warning %d" % wave)
    return a.boss


func _cases() -> void:
    var director := _boss(5)
    _check(director.spec == Main.Director.BOSS, "Director")
    game._guide()
    game._process(9)
    _check(a.encounters.cast == 2.4, "Paused telegraph")
    game._guide()
    game._process(2.5)
    _check(game.reactor.hp == 91, "Fine hits")
    var sorter := _boss(10)
    _check(sorter.spec == Main.Director.SORTER, "Sorter")
    game._process(2.5)
    _check(a.enemies.size() == 5 and a.enemies.back().hatchling, "Four couriers")
    var inspector := _boss(15)
    _check(inspector.spec == Main.Director.INSPECTOR, "Inspector")
    game._process(2.5)
    _check(game.reactor.hp == 94, "No pad fallback")
    _reset()
    game.state.credits = 500
    for i in 4:
        game._open_pad(i)
        game._build(i, 0)
        a.defenses.slots[i].cooldown = 100
    game.state.wave = 15
    game._spawn()
    a.boss.speed = 0
    game._process(1.9)
    _check(a.encounters.targets.size() == 3, "Jam targets")
    var pad := a.defenses.slots[a.encounters.targets.front()]
    game._process(2.5)
    _check(pad.jam == 3 and a.encounters.jammed.size() == 3, "Three guns disabled")
    game._process(3.1)
    _check(pad.jam == 0 and a.encounters.jammed.is_empty(), "Guns recover")
    var second := _boss(20)
    second.take_damage(a.encounters.required)
    game._process(0.1)
    _check(a.encounters.cast == 0 and second.frozen > 0 and game.reactor.hp == 100, "Interrupt")
    var dead := _boss(25)
    dead.take_damage(9999)
    game._process(3)
    _check(a.enemies.is_empty() and not game.hud.telegraph.visible, "Death cancels cast")
    _reset()
    game.state.wave = 3
    game._spawn()
    var captain := a.enemies.front() as Enemy
    _check(captain.elite == Enemy.Elite.CAPTAIN and captain.extra_salvage == 15, "Mini-boss")
    var friend := _target(captain.position)
    friend.take_damage(6)
    captain.skill_timer = 0
    captain.advance(0.01, game.reactor)
    _check(friend.hp == 96, "Captain rally")
    var plated := _target()
    a.encounters.promote(plated, 4, 18)
    var rush := _target()
    a.encounters.promote(rush, 4, 9)
    _check(plated.armor == 4 and rush.elite == Enemy.Elite.RUSH, "Elite rotation")
    _reset()
    game.state.wave = 5
    game.state.kills = 40
    game._process(0.1)
    _check(game.state.wave == 5, "Lure cannot skip boss")
    game._spawn()
    a.boss.take_damage(999)
    game._process(0.1)
    _check(game.state.wave == 6 and game.modules.awards[0], "Boss wave reward")
