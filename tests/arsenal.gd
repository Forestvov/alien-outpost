extends SceneTree

const Main := preload("res://scripts/main.gd")
const Game := preload("res://main.tscn")
const Enemy := preload("res://combat/enemy.gd")
const Tower := preload("res://combat/turret.gd")
const Fauna := preload("res://progression/fauna.gd")
const Research := preload("res://progression/research.gd")
const Modules := preload("res://run/modules.gd")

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
    seed(12345)
    _markers()
    _weapons()
    _draft()
    _lab()
    _abilities()
    _legacy()
    print("Arsenal checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _markers() -> void:
    var fx := game.arena.feedback
    var shell := game.arena.spawn_enemy(3, game.director.SHELL)
    shell.take_damage(1)
    _check(fx.hits[0].blocked == 1 and fx.hits[0].lost == 0, "Armor feedback")
    var health := shell.hp
    shell.take_damage(100)
    _check(fx.hits[1].lethal and fx.hits[1].blocked == 1 and fx.hits[1].lost == health, "Overkill clamped")
    for i in 200:
        fx.show_hit(Vector2(400, 200), 2, 0, false)
    _check(fx.hits.size() == 96, "Bounded damage text")
    fx.advance(1.0)
    _check(fx.hits.is_empty(), "Feedback expires")
    game._restart()


func _dummy(point: Vector2, hp: int = 20) -> Enemy:
    var enemy := game.arena.spawn_enemy(1)
    enemy.position = point
    enemy.hp = hp
    enemy.max_hp = hp
    enemy.speed = 0
    return enemy


func _weapons() -> void:
    var a := game.arena
    for kind in range(3, 8):
        game._restart()
        game._open_pad(11)
        game._build(11, kind)
        var gun := a.defenses.slots[11]
        var first := _dummy(gun.position + Vector2(30, 0))
        var second := _dummy(gun.position + Vector2(68, 0), 30)
        var side := _dummy(gun.position + Vector2(0, 100))
        gun.try_fire(a.enemies)
        match kind:
            Tower.Spec.Kind.ARC:
                _check(first.hp == 18 and second.hp == 28 and side.hp == 18, "Three separate arc targets")
            Tower.Spec.Kind.RAIL:
                _check(first.hp == 16 and second.hp == 26 and side.hp == 20, "Rail piercing width")
            Tower.Spec.Kind.FIRE:
                first.advance(0.5, game.reactor)
                _check(first.hp == 18 and second.hp == 29 and side.hp == 20, "Fire cone and burn")
            Tower.Spec.Kind.DISC:
                _check(first.position.x > gun.position.x + 30 and second.hp == 28, "Disc knockback and bounce")
            Tower.Spec.Kind.SNIPER:
                _check(a.shots.size() == 1 and a.shots[0].target == second, "Harpoon picks largest HP")
    game.state.credits = 500
    game._open_pad(11)
    game._build(11, -1)
    game._open_pad(11)
    var sniper := a.defenses.slots[11]
    game._calibrate(11, 1)
    _check(sniper.attack_range == 355 and sniper.haste > 1, "Rapid preset")
    game._calibrate(11, 2)
    _check(sniper.attack_range == 465 and sniper.haste < 1, "Range preset")
    a.add_module("lens")
    _check(sniper.attack_range == 525, "Lens stacks with calibration")
    game._restart()
    _check(a.defenses.slots.count(null) == 12 and a.feedback.hits.is_empty(), "Clean field after reset")


func _draft() -> void:
    var modules := game.modules
    modules.rng.seed = 123
    for i in 4:
        _dummy(Vector2(350, 240)).take_damage(21)
    _check(modules.pending == 1 and modules.choices.size() == 3, "Early choice")
    var options := modules.choices.duplicate()
    game._pick()
    game._pick()
    game._pick()
    _check(modules.choices == options and game._paused(), "No reroll on reopen")
    game.hud.pick.cards[0].pressed.emit()
    _check(modules.owned.size() == 1 and modules.owned[0] in game.arena.skills, "Apply selected module")
    _check(not game._paused() and not modules.take(options[0]), "No duplicate claim")
    for i in Modules.IDS.size() + 1:
        modules.award()
    for i in Modules.IDS.size() - 1:
        _check(modules.take(modules.choices.front()), "Claim unique module")
    _check(modules.owned.size() == Modules.IDS.size() and modules.pending == 0, "Draft capped")
    game._restart()
    _check(modules.owned.is_empty() and modules.pending == 0, "Modules expire")


func _lab() -> void:
    var f := game.research.fauna
    f.samples = 3
    _check(not f.adjust(3, 1) and not f.adjust(0, -1), "Species prerequisites")
    _check(f.gain() == "Шовник" and f.adjust(3, 1), "Unlock first extra species")
    _check(not f.adjust(3, 1), "Mutation requires samples")
    f.samples = 100
    game._lab()
    game.hud.lab.up[0].pressed.emit()
    game.hud.lab.density[2].pressed.emit()
    game._process(2)
    _check(game.spawn_timer == 1.0, "Lab pauses")
    game._lab()
    for i in 3:
        game._spawn()
    _check(game.arena.enemies.size() == 5, "Three normal, one density, one lab")
    var mutant := game.arena.enemies[0]
    _check(mutant.hp == 3 and mutant.size_factor > 1.0, "Larger and stronger mutant")
    mutant.take_damage(100)
    _check(game.state.credits == 8, "Salvage scales")
    game._lure()
    game._lure()
    _check(game.arena.enemies.size() == 10 and game.lure_time == 18, "Lure has a cooldown")
    game._restart()
    _check(game.lure_time == 0 and f.density == 2, "Only lab persists")
    _check(f.adjust(3, -1) and f.optional(0) == null, "Voluntary removal")


func _abilities() -> void:
    var a := game.arena
    var medic := a.spawn_enemy(1, Fauna.SPECIES[3])
    var neighbor := _dummy(medic.position)
    neighbor.take_damage(3)
    medic.skill_timer = 0
    medic.advance(0.01, game.reactor)
    _check(neighbor.hp == 19, "Medic pulse")
    var brood := a.spawn_enemy(1, Fauna.SPECIES[4])
    brood.take_damage(1000)
    _check(a.enemies.size() == 4 and a.enemies.back().hatchling, "Brood splits")
    var samples := game.research.fauna.samples
    a.enemies.back().take_damage(1)
    _check(game.research.fauna.samples == samples, "No samples from hatchlings")
    var spitter := a.spawn_enemy(1, Fauna.SPECIES[5])
    spitter.position = game.reactor.position + Vector2(151, 0)
    spitter.advance(0.01, game.reactor)
    _check(game.reactor.hp == 97, "Ranged attack")
    var blink := a.spawn_enemy(1, Fauna.SPECIES[6])
    blink.position = Vector2(220, 365)
    blink.skill_timer = 0
    blink.advance(0.01, game.reactor)
    _check(blink.position.x > 274, "Blink movement")
    game._restart()


func _legacy() -> void:
    var path := "user://arsenal_test_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
    var legacy := ConfigFile.new()
    legacy.set_value("profile", "version", 1)
    legacy.set_value("profile", "points", 7)
    legacy.set_value("profile", "known", ["fork"])
    legacy.save(path)
    var profile := Research.new()
    profile.path = path
    profile.load_profile()
    _check(profile.active("fork") and profile.points == 7 and profile.fauna.samples == 0, "Old profile remains playable")
    profile.fauna.samples = 80
    profile.fauna.adjust(5, 1)
    profile.fauna.adjust(5, 1)
    profile.fauna.density = 1
    _check(profile.save_profile(), "Save extended profile")
    var next := Research.new()
    next.path = path
    next.load_profile()
    _check(next.fauna.ranks[5] == 1 and next.fauna.density == 1 and next.active("fork"), "Lab and research persist together")
    game.research.path = path
    game.research.load_profile()
    _dummy(Vector2(350, 240)).take_damage(21)
    game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
    next.load_profile()
    _check(next.fauna.samples == 81 and next.points == 7, "Closing saves samples without defeat rewards")
    game.research.path = ""
    DirAccess.remove_absolute(path)
