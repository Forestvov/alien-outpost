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
    print("Delivery checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _cases() -> void:
    var m := game.modules
    m.rng.seed = 83
    var rates := [0, 0, 0, 0]
    for i in 10000:
        rates[m.RARITY[m._draw(m._pool(), true, false)]] += 1
    for tier in 4:
        _check(absi(rates[tier] - 100 * m.WEIGHTS[tier]) < 200, "First choice rarity %d" % tier)
    m.award(true)
    var old := m.choices.duplicate()
    _check(m.RARITY[old[0]] >= 2 and m.reroll() and m.RARITY[m.choices[0]] >= 2, "Boss guarantee")
    _check(not old.all(func(i: int) -> bool: return i in m.choices), "Fresh option")
    _check(m.reroll() and not m.reroll(), "Rerolls bounded")
    for id in ["market", "crit", "budget", "insurance", "grant_run", "magnet", "exchange"]:
        m.award()
        m.choices.assign([m.IDS.find(id)])
        game._pick()
        game._install(m.choices[0])
    _check(game.state.earned == 15 and m.rerolls == 3, "Signing reward and exchange")
    game._lure()
    _check(game.lure_time == 10, "Lure")
    game._pick()
    game.reactor.hp = 24
    game._trade(Main.RunState.Upgrade.RANGE)
    game._trade(Main.RunState.Upgrade.DAMAGE)
    _check(game.reactor.hp == 12 and a.turret.attack_range == 345 and game.state.turret_damage == 1, "Market floor")
    game._pick()
    game.reactor.take_damage(100)
    _check(game.reactor.hp == 25 and not game.reactor.insurance, "One rescue")
    a.turret.shot_count = 4
    _check(a.turret.critical_volley(), "Crit period")
    a.advance(1, 1)
    _check(is_equal_approx(a.turret.cooldown, 98.25), "Emergency haste")
    _reset()
    a.add_module("tax")
    a.add_module("repairbot")
    a.add_module("genes")
    game.reactor.hp = 50
    for i in 15:
        _target().take_damage(120)
    _check(game.state.earned == 95 and game.reactor.hp == 56, "Tax and repair")
    var victim := _target()
    a.advance(0.1, 1)
    _check(a.support.allies.size() == 1 and victim.hp == 95, "Friendly specimen")
    a.add_module("orbit")
    a.support.orbital_time = 0
    a.advance(0.1, 1)
    _check(a.support.countdown > 0, "Satellite lock")
    a.advance(0.7, 1)
    _check(victim.hp == 76, "Satellite and ally")
    _reset()
    a.add_module("doom")
    game.state.total_kills = 99
    var survivor := _target()
    _target().take_damage(120)
    a.advance(0.01, 1)
    _check(survivor.hp == 65 and a.support.wipes == 0, "Centennial blast")
    survivor.armor = 1
    survivor.ignite(1, 1)
    _check(survivor.direct_damage(2, ["borer","ember"]) == 7, "Armor and heat")
    _check(_target().direct_damage(2, ["first"]) == 4, "First contact")
    a.add_module("winterfall")
    var ice := _target()
    ice.frozen = 1
    ice.take_damage(120)
    _check(survivor.chilled == 4, "Cold spread")
    _reset()
    game._open_pad(0)
    game._build(0, Tower.Spec.Kind.CRYO)
    a.add_module("honey")
    var cold := _target()
    a.defenses.slots[0].try_fire(a.enemies)
    a.defenses.slots[0].cooldown = 99
    a.advance(0.3, 1)
    _check(cold.chilled > 4 and a.pad_damage[0] == 1, "Chill and direct credit")
    cold.ignite(1, 2, 0)
    a.advance(0.5, 1)
    _check(a.pad_damage[0] == 3, "Burn credit")
    a.fields.add(Tower.Form.FIELD, cold.position, 70, 1, 0.2, 2, Vector2.ZERO, 0, 0)
    a.advance(0.2, 1)
    _check(a.pad_damage[0] == 5 and a.synergies.totals[1] == 3, "Separate zone and reaction credit")
    _reset()
    a.add_module("bounce")
    var mark := _target()
    var bank := _target(Vector2(290, 300))
    a.launch(game.reactor.position, mark)
    for i in 120:
        a.advance(1.0 / 60, 2)
    _check(mark.hp == 98 and bank.hp == 98 and a.support.rebounds.is_empty(), "Single return")
    game.reactor.take_damage(100)
    game._process(0.1)
    _check(game.hud.results.visible and game.research.best_damage == 4, "Run report")
    var path := "user://run_report_%d.cfg" % Time.get_ticks_usec()
    game.research.path = path
    game.research.save_profile()
    var profile := Main.Research.new()
    profile.path = path
    profile.load_profile()
    _check(profile.best_damage == 4, "Record persisted")
    DirAccess.remove_absolute(path)
    game.research.path = ""
    _reset()
    _check(a.total_damage == 0 and a.pad_damage.max() == 0 and m.rerolls == 2, "Run reset")
