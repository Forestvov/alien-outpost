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
    print("Transmission checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


const Event := Main.Arena.Events.Event


func _offer(id: int) -> void:
    a.signals_log.current = id
    game._sync_radio()
    game.hud.radio.pressed.emit()


func _cases() -> void:
    var feed := a.signals_log
    var state := game.state
    var ship := a.reactor
    var panel := game.hud.transmission
    feed.rng.seed = 734
    var seen: Array[int] = []
    for i in 7:
        feed.begin(2 * i + 2)
        _check(feed.current >= 0 and not feed.current in seen, "unique transmission")
        seen.append(feed.current)
    feed.begin(16)
    _check(feed.current != seen.back(), "no repeat on refill")
    _reset()
    state.kills = 8
    game._process(0.01)
    _check(state.wave == 2 and game.hud.radio.visible and not game._paused(), "nonmodal offer")
    game._radio()
    var elapsed := state.elapsed
    game._process(1)
    _check(panel.visible and state.elapsed == elapsed, "read in safety")
    game._close_menus()
    _check(feed.current >= 0 and not game._paused(), "postpone")
    game._radio()
    var money := state.credits
    panel.decline.pressed.emit()
    game._decide(false)
    _check(state.credits == money + 5 and not game.hud.radio.visible, "single refund")
    _offer(Event.REDSHIFT)
    panel.accept.pressed.emit()
    _check(feed.rate() == 1.4 and feed.movement() == 1.25 and game.hud.radio.disabled, "accelerate")
    state.kills = 16
    game._process(0.01)
    _check(state.wave == 3 and feed.active < 0 and feed.rate() == 1 and not game.hud.radio.visible, "expiry")
    _offer(Event.GRAVITY)
    game._decide(true)
    _check(feed.rate() == 0.8 and feed.movement() == 0.6, "gravity")
    _reset()
    var target := _target()
    _offer(Event.ORE)
    game._decide(true)
    var armored := _target()
    _check(target.armor == 0 and armored.armor == 3 and armored.armor_cap == 3, "new armor only")
    armored.take_damage(105)
    _check(state.credits == 9, "ore payout")
    _reset()
    _offer(Event.STATIC)
    game._decide(true)
    target = _target()
    a.advance(5.9, 1)
    _check(target.hp == 100 and ship.hp == 100, "storm waits")
    a.advance(0.11, 1)
    _check(target.hp == 91 and ship.hp == 97 and feed.timer > 5, "storm hits both sides")
    _reset()
    ship.hp = 16
    _offer(Event.PARTS)
    game._decide(true)
    _check(panel.accept.disabled and panel.visible and ship.hp == 16 and state.credits == 0, "safe hull")
    ship.hp = 17
    game._decide(true)
    _check(ship.hp == 1 and state.credits == 65, "nonlethal sale")
    _offer(Event.CONTRABAND)
    game._decide(true)
    _check(state.credits == 20 and game.modules.pending == 1, "purchased draft")
    _offer(Event.CONTRABAND)
    _check(panel.accept.disabled, "insufficient funds")
    state.credits = 45
    for i in Modules.IDS.size():
        game.modules.award()
    _check(not feed.eligible(state, ship, game.modules), "no empty offers")
    game._close_menus()
    _offer(Event.HITCHHIKERS)
    game._decide(true)
    _check(a.enemies.size() == 10 and ship.hp == 36, "repair with guests")
    _reset()
    _check(feed.active < 0 and feed.current < 0 and feed.bag.is_empty() and not panel.visible, "restart")
    _offer(Event.STATIC)
    game._decide(true)
    ship.hp = 3
    feed.timer = 0.001
    state.kills = 8
    game._process(0.01)
    _check(state.game_over and state.wave == 1 and not game.hud.radio.visible, "defeat takes priority")
