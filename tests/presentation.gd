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
    print("Presentation checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


const Audio := preload("res://audio/combat_audio.gd")
const Cue := Audio.Cue


func _cases() -> void:
    var fx := a.fx
    var mix := fx.sound
    var ship := a.reactor
    ship.pay(12)
    _check(fx.ripple == 0 and mix.priority == 0 and ship.hp == 88, "no alarm on payment")
    ship.barrier = true
    ship.take_damage(8)
    _check(fx.shielded and fx.ripple > 0 and ship.hp == 88, "barrier absorbs hit")
    _check(mix.focus_cue == Cue.CRYO and mix.priority == 2, "barrier cue")
    var gun := mix.voices[Cue.GUN]
    _check(gun.volume_db < Audio.GAIN_DB[Cue.GUN], "duck active gun")
    var level := gun.volume_db
    mix.emphasize(Cue.CRITICAL, 1)
    _check(mix.focus_cue == Cue.CRYO, "retain cue against critical")
    fx.advance(0.30)
    _check(gun.volume_db > level and gun.volume_db < Audio.GAIN_DB[Cue.GUN], "soft release")
    fx.advance(0.1)
    _check(mix.priority == 0 and gun.volume_db == Audio.GAIN_DB[Cue.GUN], "restore gain")
    ship.take_damage(5)
    _check(not fx.shielded and fx.ripple > 0 and mix.focus_cue == Cue.HIT, "hull damage")
    var b := a.spawn_enemy(5, game.director.BOSS)
    a.encounters.advance(1.81, b, a.defenses, ship, a.feedback)
    _check(mix.focus_cue == Cue.RAIL and mix.priority == 3, "warning takes priority")
    var count := mix.variation
    mix.play(Cue.RAIL)
    _check(count == mix.variation, "do not steal active voice")
    fx.advance(0.35)
    b.take_damage(a.encounters.required)
    a.encounters.advance(0.01, b, a.defenses, ship, a.feedback)
    _check(mix.focus_cue == Cue.CRITICAL and fx.impacts.back().radius == 51, "interrupt")
    mix.set_enabled(false)
    _check(mix.focus_cue == -1 and gun.volume_db == Audio.GAIN_DB[Cue.GUN], "mute restores gain")
    mix.emphasize(Cue.BLAST, 3)
    _check(mix.focus_time == 0, "mute blocks warnings")
    mix.set_enabled(true)
    _reset()
    var victim := _target()
    victim.take_damage(4, true)
    _check(fx.impacts.front().center == victim.position + Vector2.UP * 21, "spark on body")
    _check(fx.impacts.size() == 1 and mix.priority == 1, "critical flash")
    for i in 100:
        fx.impact(Vector2(i, i), Color.WHITE, 20)
    _check(fx.impacts.size() == fx.MAX_IMPACTS, "impact cap")
    game._guide()
    game._process(0.8)
    _check(fx.impacts.front().age == 0 and mix.priority == 1, "pause effects")
    game._guide()
    game._process(0.8)
    _check(fx.impacts.is_empty() and mix.priority == 0, "resume and expire")
    fx.set_motion(false)
    ship.take_damage(5)
    _check(fx.shake == 0 and fx.ripple > 0, "visible stationary warning")
    _reset()
    _check(fx.ripple == 0 and mix.priority == 0 and fx.impacts.is_empty(), "clean reset")
