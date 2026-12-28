extends SceneTree

const Main := preload("res://scripts/main.gd")
const Game := preload("res://main.tscn")
const Enemy := preload("res://combat/enemy.gd")
const Audio := preload("res://audio/combat_audio.gd")
var game: Main
var checks := 0
var failures := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(condition: bool, label: String) -> void:
    checks += 1
    if not condition:
        failures += 1
        printerr("FAIL: ", label)


func _run() -> void:
    game = Game.instantiate() as Main
    game.research.path = ""
    root.add_child(game)
    game.set_process(false)
    _volleys()
    _chain()
    _cleanup()
    _sound()
    print("Combat feedback checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _target(point: Vector2, hp: int = 2) -> Enemy:
    var enemy := game.arena.spawn_enemy(1)
    enemy.position = point
    enemy.speed = 0
    enemy.max_hp = hp
    enemy.hp = hp
    return enemy


func _volleys() -> void:
    var a := game.arena
    var target := _target(game.reactor.position + Vector2(130, 0), 30)
    a.turret.cooldown = 10
    for i in 6:
        a.turret.try_fire(a.enemies)
        _check(a.shots.back().critical == (i == 5), "Critical cadence on shot %d" % (i + 1))
        if i == 4:
            _check(game.hud.charge[-1].color == Color("ff5685"), "Ship meter predicts critical")
        if i < 5:
            a.advance(0.25, 1)
    _check(game.hud.charge[0].color == Color("423853"), "Ship meter discharges")
    target.armor = 1
    a.turret.shot_count += 1
    a.advance(0.25, 2)
    var marker := a.feedback.hits[-1]
    _check(target.hp == 22 and marker.critical and marker.lost == 3 and marker.blocked == 1,
        "Critical state travels with projectile and doubles impact damage before armor")
    for kind in 8:
        game._restart()
        game._open_pad(0)
        game._build(0, kind)
        var tower := a.defenses.slots[0]
        var victim: Enemy = _target(tower.position + Vector2(62, 0), 40)
        a.turret.cooldown = 10
        tower.shot_count = 5
        a.advance(0.11, 1)
        _check(victim.hp == 40 - 2 * tower.spec.power, "Critical defense %d" % kind)
        _check(a.fx.sound.cooldown[kind + 1] > 0, "Weapon cue %d" % kind)
    game._restart()
    var primary := _target(Vector2(400, 365), 10)
    var secondary := _target(Vector2(390, 365), 10)
    a.turret.split_period = 2
    a.turret.shot_count = 5
    a.advance(0.45, 1)
    _check(primary.hp == 8 and secondary.hp == 8 and a.fx.shots.size() == 1,
        "Twin critical shares one report and one counter")


func _chain() -> void:
    game._restart()
    var a := game.arena
    a.turret.cooldown = 10
    var samples := game.research.fauna.samples
    for i in 5:
        _target(Vector2(235 + i * 65, 340))
    a.enemies.front().take_damage(1, true)
    _check(a.chain.pending.size() == 1 and game.state.credits == 5, "Immediate salvage and delayed blast")
    game._lab()
    game._process(0.5)
    _check(a.fx.scrap.front().age == 0 and a.enemies.size() == 4, "Menu pauses particles and damage")
    game._lab()
    for depth in 3:
        a.advance(0.11, 1)
        _check(a.enemies.size() == 3 - depth and a.fx.blasts.back().depth == depth + 1, "Chain step")
    a.advance(0.50, 1)
    _check(a.chain.pending.is_empty() and a.enemies.size() == 1, "Chain stops at depth three")
    _check(game.state.total_kills == 4 and game.research.fauna.samples == samples + 4, "One kill and sample each")
    _check(a.fx.sound.cooldown[Audio.Cue.SALVAGE] > 0 and game.state.credits == 20, "Collection never pays twice")
    a.enemies.front().take_damage(2)
    _check(a.chain.pending.is_empty(), "Ordinary kill has no blast")
    a.advance(3.0, 1)
    _check(a.fx.bursts.is_empty() and a.fx.scrap.is_empty() and a.fx.blasts.is_empty(), "Effects expire")


func _cleanup() -> void:
    var a := game.arena
    for i in 100:
        _target(Vector2(310, 260)).take_damage(5, true)
    _check(a.fx.scrap.size() == 48 and a.fx.bursts.size() == 48 and a.chain.pending.size() == 100,
        "Visual limits never discard scheduled damage")
    game.hud.motion.pressed.emit()
    a.fx.kick(3.0)
    a.advance(0.016, 1)
    _check(a.position == Vector2.ZERO and not a.fx.motion, "Camera shake disabled")
    game._restart()
    _check(a.chain.pending.is_empty() and a.fx.bursts.is_empty() and a.fx.scrap.is_empty(), "Clean restart")
    _check(a.turret.shot_count == 0 and a.position == Vector2.ZERO and not a.fx.motion, "Restart resets cadence and retains preferences")
    game.hud.motion.pressed.emit()
    a.fx.kick(3)
    a.advance(0.016, 1)
    _check(a.position.length() > 0 and a.position.length() < 5, "Bounded camera kick")
    a.advance(0.5, 1)
    _check(a.position == Vector2.ZERO, "Camera recenters")


func _sound() -> void:
    var sound := game.arena.fx.sound
    _check(sound.voices.size() == 14, "Complete sound bank")
    for voice in sound.voices:
        _check(voice.stream != null and voice.stream.get_length() > 0.05, "Playable sample")
    sound.play(Audio.Cue.HIT)
    var variation := sound.variation
    sound.play(Audio.Cue.HIT)
    _check(sound.variation == variation, "Simultaneous hits coalesced")
    game.hud.sound.pressed.emit()
    game._restart()
    sound.play(Audio.Cue.BLAST)
    _check(not sound.enabled and sound.cooldown.max() == 0, "Mute persists across runs")
