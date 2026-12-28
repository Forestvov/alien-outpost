extends SceneTree

const Main := preload("res://scripts/main.gd")
const Game := preload("res://main.tscn")
const Enemy := preload("res://combat/enemy.gd")
const Tower := preload("res://combat/turret.gd")
const Kind := Tower.Spec.Kind
const Form := Tower.Form

var game: Main
var checks := 0
var failures := 0
var gun: Tower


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
    seed(12345)
    _selection()
    _gun()
    _mortar()
    _cryo()
    _arc()
    _rail()
    _fire()
    _disc()
    _sniper()
    _lifecycle()
    print("Evolution checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _prepare(kind: Kind, branch: int = -1) -> void:
    game._restart()
    game.state.credits = 1000
    game.arena.turret.cooldown = 30
    game._open_pad(0)
    game._build(0, kind)
    gun = game.arena.defenses.slots[0]
    gun.cooldown = 30
    for level in 2:
        game._open_pad(0)
        game._build(0, -1)
    if branch >= 0:
        game.hud.builder.cards[branch].pressed.emit()
        _check(gun.form == Tower.Evolution.PAIRS[kind][branch] and not game._paused(), gun.title())


func _target(x: float, y: float = 0, hp: int = 100) -> Enemy:
    var enemy := game.arena.spawn_enemy(1)
    enemy.position = gun.position + Vector2(x, y)
    enemy.hp = hp
    enemy.max_hp = hp
    enemy.speed = 0
    return enemy


func _shoot(duration: float = 0.18) -> void:
    gun.try_fire(game.arena.enemies)
    game.arena.advance(duration, 1)


func _selection() -> void:
    _prepare(Kind.GUN)
    _check(game._paused() and game.hud.pads[0].text == "III +", "Paid third level offers both paths")
    var credits := game.state.credits
    game._close_menus()
    game._evolve(0, 0)
    _check(gun.can_evolve(), "Hidden selection rejected")
    game._open_pad(0)
    game._evolve(0, 2)
    _check(gun.can_evolve(), "Invalid branch rejected")
    game._evolve(1, 0)
    _check(gun.can_evolve(), "Wrong slot rejected")
    game._calibrate(0, 1)
    game._evolve(0, 0)
    game._open_pad(0)
    game._evolve(0, 1)
    _check(gun.form == Form.MINIGUN and game.state.credits == credits, "Free irreversible branch")
    _check(gun.calibration == Tower.Calibration.RAPID and gun.attack_range == 170, "Calibration retained")
    game._open_pad(1)
    game._build(1, Kind.GUN)
    var other := game.arena.defenses.slots[1]
    _check(not other.evolve(1, []) and other.form == Form.NONE, "Level one cannot evolve")
    game.arena.add_module("factory")
    game.arena.begin_wave(2)
    _check(not other.evolve(1, []) and other.level == 2, "Level two cannot evolve")
    game.arena.begin_wave(3)
    _check(other.can_evolve() and other.evolve(1, []) and gun.form == Form.MINIGUN, "Automation and independent twins")
    _check(other.spec == gun.spec and other.form == Form.BURST, "No shared resource mutation")


func _gun() -> void:
    _prepare(Kind.GUN, 0)
    var interval := gun.interval()
    var victim := _target(64)
    for i in 4:
        _shoot()
    _check(is_equal_approx(gun.interval(), interval / 2) and victim.hp == 88, "Spin-up doubles fire rate")
    victim.position += Vector2.LEFT * 500
    gun.try_fire(game.arena.enemies)
    _check(gun.spin == 0, "No target resets spin")
    _prepare(Kind.GUN, 1)
    var direct := _target(54)
    var next := _target(92)
    game.arena.add_module("shrapnel")
    _shoot()
    _check(direct.hp == 97 and next.hp == 96, "Explosives stack with shrapnel without self splash")


func _mortar() -> void:
    _prepare(Kind.MORTAR, 0)
    _target(60)
    var far := _target(160)
    _shoot()
    _check(far.hp == 100 and game.arena.fields.zones.size() == 3, "Cluster delayed")
    game.arena.advance(0.5, 1)
    _check(far.hp == 97 and game.arena.fields.zones.is_empty(), "Three bombs resolve once at low FPS")
    _prepare(Kind.MORTAR, 1)
    var center := _target(50)
    var pulled := _target(165)
    var boss := game.arena.spawn_enemy(5, game.director.BOSS)
    boss.speed = 0
    boss.position = pulled.position
    var initial := boss.position
    _shoot()
    game.arena.advance(0.5, 1)
    _check(pulled.position.distance_to(center.position) < 70 and initial == boss.position, "Gravity excludes boss")
    game.arena.advance(1, 1)
    _check(game.arena.fields.zones.is_empty(), "Gravity expires")


func _cryo() -> void:
    _prepare(Kind.CRYO, 0)
    _target(53)
    for i in 4:
        _target(128 + i * 10)
    _shoot()
    var victims := game.arena.enemies
    _check(victims[1].hp == 97 and victims[3].slow > 0 and victims[4].hp == 100, "Three distinct shards")
    _prepare(Kind.CRYO, 1)
    game.arena.add_module("fuse")
    var ice := _target(100)
    var frozen := _target(180)
    _shoot()
    _check(ice.frozen == 1 and frozen.frozen == 1, "Freeze honors fuse")
    frozen.position = game.reactor.position + Vector2.LEFT * 46
    game.arena.advance(0.75, 1)
    _check(game.reactor.hp == 100, "Freeze suspends attacks")
    game.arena.advance(0.3, 1)
    _check(game.reactor.hp < 100 and frozen.frozen == 0, "Attacks resume on thaw")


func _arc() -> void:
    _prepare(Kind.ARC, 0)
    for i in 8:
        _target(45 + i * 32)
    _shoot()
    _check(game.arena.enemies[5].hp == 96 and game.arena.enemies[6].hp == 100, "Lightning hits six")
    game.arena.add_module("capacitor")
    _shoot()
    _check(game.arena.enemies[7].hp == 96, "Capacitor adds two jumps")
    _prepare(Kind.ARC, 1)
    _target(66)
    _shoot()
    var late := _target(80)
    game.arena.advance(1.6, 1)
    _check(late.hp == 97, "Field hits a new arrival three times")


func _rail() -> void:
    _prepare(Kind.RAIL, 0)
    var target := _target(44)
    var side := _target(120, 55)
    _shoot()
    game.arena.advance(0.65, 1)
    _check(target.hp == 88 and side.hp == 100, "Laser pulse count and width")
    _prepare(Kind.RAIL, 1)
    var near := _target(22)
    var left := _target(170, 60)
    var right := _target(170, -60)
    var miss := _target(70, 115)
    _shoot()
    _check(left.hp == 94 and right.hp == 94 and miss.hp == 100, "Three rays")
    _check(near.hp == 94, "Overlapping rays do not triple hit")


func _fire() -> void:
    _prepare(Kind.FIRE, 0)
    game.arena.add_module("smelter")
    _target(70)
    _shoot()
    var next := _target(80)
    game.arena.advance(0.22, 1)
    _check(next.burn > 0 and next.burn_power == 3, "Napalm ignites late arrivals")
    _prepare(Kind.FIRE, 1)
    game.arena.add_module("lens")
    var direct := _target(260)
    var other := _target(270, 40)
    _shoot(0.5)
    _check(gun.attack_range == 293 and direct.hp == 94 and other.hp == 97, "Plasma reach, direct and splash")


func _disc() -> void:
    _prepare(Kind.DISC, 0)
    game.arena.add_module("shrapnel")
    for i in 6:
        _target(45 + i * 50)
    _shoot()
    for i in 5:
        game.arena.advance(0.16, 1)
    _check(game.arena.enemies[4].hp == 96 and game.arena.enemies[5].hp == 100 and game.arena.shots.is_empty(), "Five homing impacts")
    _check(game.arena.enemies[0].hp == 96, "Shrapnel applies only to guns and harpoons")
    _prepare(Kind.DISC, 1)
    _target(60)
    _shoot()
    var late := _target(85)
    game.arena.advance(1, 1)
    _check(late.hp == 94, "Three saw ticks")


func _sniper() -> void:
    _prepare(Kind.SNIPER, 0)
    var tether := _target(165)
    _shoot(0.3)
    _check(is_equal_approx(tether.position.distance_to(gun.position), 60) and tether.slow == 2, "Winch")
    _prepare(Kind.SNIPER, 1)
    var main := _target(90)
    var near := _target(175)
    gun.shot_count = 5
    _shoot()
    _check(main.hp == 82 and near.hp == 94, "Warhead critical doubles only direct damage")


func _lifecycle() -> void:
    _prepare(Kind.MORTAR)
    game._close_menus()
    _target(65)
    gun.try_fire(game.arena.enemies)
    game._open_pad(0)
    game._evolve(0, 1)
    game.arena.advance(0.2, 1)
    _check(game.arena.fields.zones.is_empty(), "Old shells keep their original form")
    _shoot()
    game._lab()
    game._process(2)
    _check(game.arena.fields.zones.front().age == 0, "Pause freezes fields")
    game._restart()
    _check(game.arena.fields.zones.is_empty() and game.arena.defenses.slots.count(null) == 12, "Restart clears forms and fields")
