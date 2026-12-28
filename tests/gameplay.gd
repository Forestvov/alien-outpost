extends SceneTree

const Enemy := preload("res://combat/enemy.gd")
const Main := preload("res://scripts/main.gd")
const GAME := preload("res://main.tscn")
const STEP := 1.0 / 60.0

var game: Main
var checks := 0
var failures := 0


func _initialize() -> void:
    _run.call_deferred()


func _run() -> void:
    game = GAME.instantiate() as Main
    game.research.path = ""
    root.add_child(game)
    game.set_process(false)
    seed(12345)
    _check_initial_state()
    _test_run()
    _test_upgrades()
    _test_targeting()
    _test_attack_timing()
    _test_range_upgrade()
    _test_hits(60)
    _test_hits(15)
    _test_shared_target()
    _test_defeat()
    _test_repeat_restart()
    print("Gameplay checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _check(condition: bool, description: String) -> void:
    checks += 1
    if not condition:
        failures += 1
        printerr("FAIL: ", description)


func _check_initial_state() -> void:
    _check(game.reactor.hp == 100 and game.state.credits == 0, "Starting HP and credits")
    _check(game.state.wave == 1 and game.state.kills == 0, "Starting wave and kills")
    _check(game.state.turret_damage == 1 and game.state.turret_range == 310.0, "Starting weapon")
    _check(game.spawn_timer == 1.0 and game.arena.turret.cooldown == 0.0, "Starting timers")
    _check(game.arena.enemies.is_empty() and game.arena.shots.is_empty(), "Empty battlefield")
    _check(not game.state.game_over and not game.hud.restart_button.visible, "Run is active")
    _check(not game.hud.damage_button.disabled and not game.hud.range_button.disabled, "Upgrades enabled")


func _test_run() -> void:
    for frame in 59:
        game._process(STEP)
    _check(game.arena.enemies.is_empty(), "No early spawn")
    game._process(STEP)
    _check(game.arena.enemies.size() == 1, "First spawn after one second")
    var previous_wave := 1
    var saw_shot := false
    for frame in 60 * 300:
        game._process(STEP)
        saw_shot = saw_shot or not game.arena.shots.is_empty()
        if game.state.game_over:
            break
        if game.state.wave != previous_wave:
            var expected_kills := 4 * previous_wave * (previous_wave + 1)
            _check(game.state.credits == expected_kills * 5, "Wave %d reward total" % previous_wave)
            _check(game.state.wave == previous_wave + 1 and game.state.kills == 0, "Wave counter reset")
            previous_wave = game.state.wave
    _check(saw_shot and previous_wave >= 3, "Automatic fire and two wave transitions")
    _check(game.state.game_over and game.reactor.hp == 0 and game.hud.restart_button.visible, "Natural defeat")
    game.hud.restart_button.pressed.emit()
    _check_initial_state()


func _test_upgrades() -> void:
    game.hud.damage_button.pressed.emit()
    game.hud.range_button.pressed.emit()
    _check(game.state.credits == 0 and game.state.turret_damage == 1 and game.state.turret_range == 310.0,
            "Unaffordable upgrades rejected")
    game.state.credits = 60
    game.hud.damage_button.pressed.emit()
    _check(game.state.credits == 25 and game.state.turret_damage == 2, "Damage costs 35")
    game.hud.range_button.pressed.emit()
    _check(game.state.credits == 0 and game.state.turret_range == 345.0, "Range costs 25")
    _check(game.hud.damage_button.text.ends_with("(50)") and game.hud.range_button.text.ends_with("(55)"),
            "Next prices shown")
    game.state.credits = 150
    for cost in [55, 95]:
        var balance := game.state.credits
        _check(game.hud.range_button.text.ends_with("(%d)" % cost), "Range price before purchase")
        game.hud.range_button.pressed.emit()
        _check(balance - game.state.credits == cost, "Range cost matches the HUD")
    game._restart()


func _stationary_enemy(offset: float) -> Enemy:
    var enemy := game.arena.spawn_enemy(game.state.wave)
    enemy.position = game.reactor.position + Vector2.RIGHT * offset
    enemy.speed = 0.0
    return enemy


func _test_targeting() -> void:
    _stationary_enemy(310.0)
    game.arena.turret.try_fire(game.arena.enemies)
    _check(game.arena.shots.is_empty(), "Range boundary excluded")
    _stationary_enemy(250.0)
    var nearest := _stationary_enemy(150.0)
    game._process(STEP)
    _check(game.arena.shots.size() == 1 and game.arena.shots[0].target == nearest, "Nearest target")
    _check(is_equal_approx(game.arena.turret.cooldown, 0.55), "Fire interval")
    nearest.free()
    _check(game.arena.enemies.size() == 2, "Freed enemy removed from targeting")
    game._process(STEP)
    _check(game.arena.shots.is_empty() and game.state.credits == 0, "Lost target cancels shot")
    game._restart()


func _test_attack_timing() -> void:
    var enemy := _stationary_enemy(52.0)
    game.arena.turret.cooldown = 5.0
    game._process(STEP)
    _check(game.reactor.hp == 100, "Attack boundary excluded")
    enemy.position.x -= 1.0
    game._process(STEP)
    _check(game.reactor.hp == 96, "Attack immediately on entry")
    game._process(0.89)
    _check(game.reactor.hp == 96, "No repeat attack before cooldown")
    game._process(0.02)
    _check(game.reactor.hp == 92, "Repeat attack after 0.9 seconds")
    game._restart()


func _test_range_upgrade() -> void:
    var enemy := _stationary_enemy(330.0)
    game._process(STEP)
    _check(game.arena.shots.is_empty(), "No fire beyond default range")
    game.state.credits = 25
    game.hud.range_button.pressed.emit()
    _check(game.arena.turret.attack_range == 345.0, "Range upgrade reaches the turret")
    game._process(0.54)
    _check(game.arena.shots.is_empty(), "Empty firing attempt still consumes cooldown")
    game._process(0.02)
    _check(game.arena.shots.size() == 1 and game.arena.shots[0].target == enemy,
            "Target enters upgraded range")
    var shot := game.arena.shots[0]
    var origin := game.reactor.position + Vector2(0, -18)
    _check(is_equal_approx(shot.position.distance_to(origin), 620.0 * 0.02),
            "Shot moves from the muzzle on the firing frame")
    game._restart()
    _check(game.arena.turret.attack_range == 310.0, "Restart resets turret range")
    _check(not is_instance_valid(shot) and not is_instance_valid(enemy), "Restart frees actors")


func _test_hits(fps: int) -> void:
    var target := _stationary_enemy(100.0)
    game.arena.turret.cooldown = 2.0
    game.arena.launch(game.reactor.position + Vector2(80, 0), target)
    for frame in fps:
        game._process(1.0 / fps)
    _check(target.hp == 1 and game.arena.shots.is_empty(), "One hit at %d FPS" % fps)
    game._restart()


func _test_shared_target() -> void:
    _stationary_enemy(100.0)
    game.arena.turret.try_fire(game.arena.enemies)
    game.arena.turret.try_fire(game.arena.enemies)
    game.arena.turret.cooldown = 2.0
    game.state.credits = 35
    game.hud.damage_button.pressed.emit()
    for frame in 12:
        game._process(STEP)
    _check(game.arena.enemies.is_empty() and game.arena.shots.is_empty(), "Damage upgrade applies in flight")
    _check(game.state.credits == 5 and game.state.kills == 1, "One kill and reward for two lethal shots")
    game._restart()


func _test_defeat() -> void:
    game.state.credits = 100
    game.reactor.take_damage(99)
    game.state.kills = 7
    var enemy := _stationary_enemy(0.0)
    enemy.hp = 1
    game.arena.launch(game.reactor.position, enemy)
    game._process(STEP)
    _check(game.state.game_over and game.state.wave == 1, "Defeat takes priority over wave advance")
    var message := game.hud.status_label.text
    _check(message.contains("Корабль уничтожен"), "Defeat message wins on simultaneous kill")
    _check(game.hud.damage_button.disabled and game.hud.range_button.disabled, "Disable both purchases")
    var balance := game.state.credits
    game.hud.damage_button.pressed.emit()
    game.hud.range_button.pressed.emit()
    _check(game.state.credits == balance and game.state.turret_damage == 1 and game.state.turret_range == 310.0,
            "Reject purchases even on direct signals after defeat")
    _check(game.hud.status_label.text == message, "Preserve defeat message after purchase attempts")
    var spawn_time := game.spawn_timer
    game._process(3.0)
    _check(game.spawn_timer == spawn_time, "Freeze spawning after defeat")
    game.hud.restart_button.pressed.emit()
    _check_initial_state()


func _test_repeat_restart() -> void:
    var node_count := get_node_count()
    for cycle in 2:
        game.state.credits = 200
        game.hud.damage_button.pressed.emit()
        game.hud.range_button.pressed.emit()
        _check(game.state.credits == 140, "One purchase per click after restart")
        _stationary_enemy(100.0)
        game.arena.turret.try_fire(game.arena.enemies)
        game.reactor.take_damage(25)
        _check(game.hud.health_meter.value == 75.0, "Damage updates the health meter immediately")
        game.reactor.take_damage(100)
        game._process(STEP)
        _check(game.hud.health_meter.value == 0.0 and game.state.game_over, "Lethal hit clamps HP")
        game.hud.restart_button.pressed.emit()
        _check_initial_state()
        _check(game.hud.health_meter.value == 100.0, "Restart restores the health meter")
        _check(get_node_count() == node_count, "Restart leaves no extra nodes")
        _check(game.hud.restart_requested.get_connections().size() == 1, "One restart listener")
        _check(game.state.changed.get_connections().size() == 1, "One HUD listener")
