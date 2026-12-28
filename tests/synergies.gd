extends SceneTree

const Main := preload("res://scripts/main.gd")
const Game := preload("res://main.tscn")
const Enemy := preload("res://combat/enemy.gd")
const Tower := preload("res://combat/turret.gd")
const Synergies := preload("res://combat/synergies.gd")
const R := Synergies.Reaction
const Kind := Tower.Spec.Kind
const Form := Tower.Form
const CENTER := Vector2(452, 292)

var game: Main
var arena: Main.Arena
var combos: Synergies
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
    arena = game.arena
    combos = arena.synergies
    seed(12345)
    _thermal()
    _conduction()
    _collapse()
    _shatter()
    _detonation()
    _secondary()
    _guide()
    _coverage()
    print("Synergy checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _reset() -> void:
    game._restart()
    arena.turret.cooldown = 30
    game.state.credits = 2000


func _tower(slot: int, kind: Kind, branch: int = -1) -> Tower:
    game._open_pad(slot)
    game._build(slot, kind)
    if branch >= 0:
        for i in 2:
            game._open_pad(slot)
            game._build(slot, -1)
        game._evolve(slot, branch)
    var tower := arena.defenses.slots[slot]
    tower.cooldown = 30
    return tower


func _target(offset: Vector2 = Vector2.ZERO, hp: int = 100) -> Enemy:
    var enemy := arena.spawn_enemy(1)
    enemy.position = CENTER + offset
    enemy.hp = hp
    enemy.max_hp = hp
    enemy.speed = 0
    return enemy


func _fire(tower: Tower) -> void:
    tower.try_fire(arena.enemies)
    arena.advance(0.20, 1)


func _thermal() -> void:
    for reverse in [false, true]:
        _reset()
        var fire := _tower(0, Kind.FIRE)
        var ice := _tower(1, Kind.CRYO)
        var victim := _target()
        _fire(ice if reverse else fire)
        _check(combos.counts[R.THERMAL] == 0, "One element cannot react")
        _fire(fire if reverse else ice)
        _check(victim.hp == 94 and combos.totals[R.THERMAL] == 4, "Fire and ice in either order")
        _check(victim.chilled > 0 and victim.burn > 0, "Retain both statuses")
        _check(arena.reactions.marks.size() == 1, "Visible trigger")
    _reset()
    var cold := _target()
    cold.chill(0.1)
    arena.advance(0.11, 1)
    cold.ignite(1.0, 1)
    _check(combos.pending.is_empty(), "Expired chill cannot react")
    cold.slow = 2.0
    cold.ignite(1.0, 1)
    cold.contact.emit(Enemy.Element.ARC)
    _check(combos.pending.is_empty(), "Ordinary slow is not ice")
    arena.skills.append("icewave")
    arena.pulse()
    arena.advance(0.01, 1)
    _check(combos.counts[R.THERMAL] == 1, "Ice pulse chills burning targets")
    _reset()
    var plasma := _tower(0, Kind.FIRE, 1)
    _target().chill(2.4)
    _fire(plasma)
    _check(combos.counts[R.THERMAL] == 0, "Plasma does not ignite")


func _conduction() -> void:
    _reset()
    var gun := _tower(0, Kind.ARC)
    var victim := _target()
    victim.chill(3)
    _fire(gun)
    _check(combos.totals[R.CONDUCTION] == 3 and victim.hp == 95, "Arc direct and reaction")
    _reset()
    var p := _target()
    p.chill(4)
    var far := _target(Vector2(111, 0))
    for i in 3:
        _target(Vector2(10 * i, 25)).chill(2)
    arena.fields.add(Form.FIELD, CENTER, 94, 1.5, 0.5, 1)
    arena.advance(0.5, 1)
    _check(combos.counts[R.CONDUCTION] == 1 and combos.totals[R.CONDUCTION] == 12, "One pulse with three neighbors")
    _check(far.hp == 100, "Select nearest three")
    arena.advance(0.5, 1)
    _check(combos.counts[R.CONDUCTION] == 1, "Nearby reaction throttled")
    arena.advance(0.5, 1)
    _check(combos.counts[R.CONDUCTION] == 2, "Recovery permits another pulse")


func _collapse() -> void:
    _reset()
    var well := _tower(0, Kind.MORTAR, 1)
    var mortar := _tower(1, Kind.MORTAR)
    _target()
    _fire(well)
    _check(combos.counts[R.COLLAPSE] == 0, "Creating a well cannot collapse it")
    combos.mortar(CENTER, well.get_instance_id())
    combos.mortar(CENTER + Vector2(131, 0), mortar.get_instance_id())
    _check(combos.pending.is_empty(), "Ignore owner and distant hit")
    _fire(mortar)
    _check(combos.counts[R.COLLAPSE] == 1 and combos.totals[R.COLLAPSE] == 7, "Other mortar collapses well")
    _check(arena.fields.zones.front().spent, "Well spent immediately")
    arena.advance(0.01, 1)
    _check(arena.fields.zones.is_empty(), "Spent well removed")


func _shatter() -> void:
    _reset()
    var ice := _tower(0, Kind.CRYO, 1)
    var rail := _tower(1, Kind.RAIL)
    var victim := _target()
    victim.chill(3)
    _fire(rail)
    _check(combos.counts[R.SHATTER] == 0, "Requires full freeze")
    _fire(ice)
    for i in 5:
        _target(Vector2(0, 30 + i * 18))
    _fire(rail)
    _check(combos.counts[R.SHATTER] == 1 and combos.totals[R.SHATTER] == 26, "Frozen primary plus four shards")
    _check(victim.frozen > 0, "Shattering preserves remaining freeze")
    arena.advance(1.0, 1)
    _fire(rail)
    _check(combos.counts[R.SHATTER] == 1, "Cannot shatter a thawed target")
    _reset()
    var laser_target := _target()
    laser_target.frozen = 0.6
    arena.fields.add(Form.LASER, CENTER - Vector2.RIGHT * 24, 18, 0.8, 0.25, 2, CENTER + Vector2.RIGHT * 64)
    arena.advance(0.26, 1)
    _check(combos.totals[R.SHATTER] == 6, "Laser pulse can shatter")


func _detonation() -> void:
    _reset()
    var fire := _tower(0, Kind.FIRE, 0)
    var coil := _tower(1, Kind.ARC)
    _target()
    _fire(fire)
    _fire(coil)
    _check(combos.totals[R.DETONATION] == 6, "Discharge ignites napalm")
    arena.advance(1.0, 1)
    _fire(coil)
    _check(combos.counts[R.DETONATION] == 1, "Consumed pool cannot be used twice")
    _reset()
    _target()
    arena.fields.add(Form.NAPALM, CENTER, 74, 2.4, 0.2, 1)
    arena.fields.add(Form.FIELD, CENTER, 94, 1.5, 0.5, 1)
    arena.advance(0.51, 1)
    _check(combos.counts[R.DETONATION] == 1, "Overlapping fields resolve without mutating the iterator")


func _secondary() -> void:
    _reset()
    var initial := game.research.fauna.samples
    for i in 2:
        var victim := _target(Vector2(30 * i, 0), 1)
        victim.armor = 1
        victim.chill(1)
        victim.ignite(1, 1)
    _target(Vector2(250, 0)).chill(1)
    arena.enemies.back().ignite(1, 1)
    _check(combos.pending.size() == 2, "Two distant groups react independently")
    arena.advance(0.01, 1)
    _check(combos.totals[R.THERMAL] == 8, "Actual armor and HP loss excludes overkill")
    _check(game.state.total_kills == 2 and game.state.credits == 2010 and game.research.fauna.samples == initial + 2, "Exactly one reward per kill")
    _check(arena.chain.pending.is_empty() and combos.pending.is_empty(), "No recursive damage")
    _reset()
    var source := _target(Vector2.ZERO, 1)
    source.chill(1)
    source.ignite(1, 1)
    source.take_damage(2, true)
    var next := _target(Vector2(50, 0))
    arena.advance(0.01, 1)
    _check(next.hp == 96 and game.state.total_kills == 1, "Reaction survives lethal trigger")
    _check(arena.chain.pending.size() == 1, "Critical chain is independent")


func _guide() -> void:
    _reset()
    _tower(0, Kind.MORTAR, 1)
    var slots := arena.defenses.slots
    var pairs := Synergies.loadout(slots, [], game.reactor.position)
    _check(pairs[R.COLLAPSE].second == -1, "Guide requires two different mortars")
    _tower(1, Kind.MORTAR)
    _tower(2, Kind.ARC)
    _tower(3, Kind.FIRE, 0)
    _tower(4, Kind.CRYO, 1)
    _tower(5, Kind.RAIL)
    pairs = Synergies.loadout(slots, [], game.reactor.position)
    for pair in pairs:
        _check(pair.first >= 0 and pair.second >= 0, "Guide recognizes tower pair")
    var victim := _target()
    victim.chill(2)
    victim.ignite(2, 1)
    arena.advance(0.05, 1)
    game.hud.guide_button.pressed.emit()
    _check(game._paused() and game.hud.guide.visible, "Guide pauses")
    _check(game.hud.guide.scores[R.THERMAL].text.contains("4"), "Per-run damage displayed")
    game._process(2)
    _check(victim.chilled > 1 and combos.recent.size() == 1, "Status timers pause")
    game._open_pad(0)
    _check(not game.hud.builder.visible, "Modal blocks construction")
    game.hud.guide.back.pressed.emit()
    _check(not game._paused(), "Close guide")
    game._restart()
    _check(combos.totals.max() == 0 and combos.counts.max() == 0 and combos.recent.is_empty(), "Clean run counters")
    _check(arena.reactions.marks.is_empty(), "No stale labels")


func _coverage() -> void:
    _reset()
    var ice := _tower(0, Kind.CRYO)
    var flame := _tower(3, Kind.FIRE)
    var slots := arena.defenses.slots
    var ship := game.reactor.position
    var pairs := Synergies.loadout(slots, [], ship)
    _check(pairs[R.THERMAL].overlap < 0, "Opposite pads cannot share a target at base range")
    pairs = Synergies.loadout(slots, ["icewave"], ship)
    _check(pairs[R.THERMAL].first == -2 and pairs[R.THERMAL].overlap > 0, "Ice pulse extends coverage")
    for tower: Tower in [ice, flame]:
        tower.level = 2
        tower.calibration = Tower.Calibration.LONG
        tower.sync_modules(arena.skills)
    pairs = Synergies.loadout(slots, [], ship)
    _check(pairs[R.THERMAL].overlap > 0, "Long range enables shared targets")
    _tower(2, Kind.CRYO)
    pairs = Synergies.loadout(slots, [], ship)
    _check(pairs[R.THERMAL].first == 2, "Prefer the better overlap")
