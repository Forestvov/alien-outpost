extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Spec := preload("res://data/defenses/spec.gd")

const Evolution := preload("res://data/defenses/evolution.gd")
const Form := Evolution.Form

signal fired(origin: Vector2, target: Enemy)

const FIRE_INTERVAL := 0.55
const MUZZLE_OFFSET := Vector2(0, -18)
const EVOLUTION_LEVEL := 3
const MAX_LEVEL := 5
const GRADES := ["", "I", "II", "III", "IV", "V"]
const CRIT_PERIOD := 6

var spec: Spec
var level := 1
var form := Form.NONE
var spin := 0
var jam := 0.0
var cooldown := 0.0
var attack_range: float
var slot := -1
var crit_period := CRIT_PERIOD
var extra_critical := false
var shot_count := 0
var last_report := -1
var split_period := 0
var aim := Vector2.RIGHT
var flash := 0.0
var haste := 1.0
enum Calibration { STANDARD, RAPID, LONG }
var calibration := Calibration.STANDARD


func configure(definition: Spec, point: Vector2) -> void:
    spec = definition
    position = point
    attack_range = spec.distance


func can_upgrade(cap: int) -> bool:
    return level < cap and (level < EVOLUTION_LEVEL or form != Form.NONE)


func can_evolve() -> bool:
    return spec != null and level == EVOLUTION_LEVEL and form == Form.NONE


func evolve(branch: int, skills: Array[String]) -> bool:
    if not can_evolve() or branch not in [0, 1]:
        return false
    form = Evolution.PAIRS[spec.kind][branch]
    sync_modules(skills)
    return true


func title() -> String:
    return spec.title if form == Form.NONE else Evolution.TITLES[form]


func tint() -> Color:
    return spec.tint if form == Form.NONE else Evolution.COLORS[form]


func interval(grade: int = level) -> float:
    if not spec:
        return FIRE_INTERVAL
    return spec.interval / ((1.0 + 0.2 * (grade - 1)) * (1.0 + spin * 0.25))


func power(attack_form: Form = form, grade: int = level) -> int:
    return 6 + maxi(0, grade - EVOLUTION_LEVEL) if attack_form == Form.PLASMA else spec.power + grade - 1


func sync_modules(skills: Array[String]) -> void:
    crit_period = 4 if "crit" in skills else CRIT_PERIOD
    haste = 1.25 if "overdrive" in skills else 1.0
    if spec:
        attack_range = spec.distance + (60 if "lens" in skills else 0)
        if form == Form.PLASMA:
            attack_range += 80
        if calibration == Calibration.RAPID:
            haste *= 1.35
            attack_range -= 35
        elif calibration == Calibration.LONG:
            haste *= 0.82
            attack_range += 75
        split_period = 3 if "repeater" in skills else 0


func advance(delta: float, enemies: Array[Enemy]) -> void:
    cooldown -= delta * haste
    flash = maxf(0.0, flash - delta)
    if cooldown <= 0.0:
        try_fire(enemies)
        cooldown = interval()


func critical_volley() -> bool:
    return shot_count > 0 and (extra_critical or shot_count % crit_period == 0)


func try_fire(enemies: Array[Enemy]) -> void:
    var nearest: Enemy
    var second: Enemy
    var sniper := spec != null and spec.kind == Spec.Kind.SNIPER
    var strongest := -1
    var best := attack_range * attack_range
    var next_best := best
    for enemy in enemies:
        var distance := position.distance_squared_to(enemy.position)
        if sniper:
            if distance < attack_range * attack_range:
                if enemy.hp + enemy.armor > strongest:
                    second = nearest
                    nearest = enemy
                    strongest = enemy.hp + enemy.armor
                elif second == null:
                    second = enemy
            continue
        if distance < best:
            second = nearest
            next_best = best
            nearest = enemy
            best = distance
        elif split_period > 0 and distance < next_best:
            second = enemy
            next_best = distance
    if nearest == null:
        spin = 0
        return
    if form == Form.MINIGUN:
        spin = mini(4, spin + 1)
    aim = position.direction_to(nearest.position)
    flash = 0.1
    shot_count += 1
    fired.emit(position + MUZZLE_OFFSET, nearest)
    if split_period > 0 and shot_count % split_period == 0 and second != null:
        fired.emit(position + MUZZLE_OFFSET, second)
