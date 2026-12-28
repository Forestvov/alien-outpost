extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Spec := preload("res://data/defenses/spec.gd")

signal fired(origin: Vector2, target: Enemy)

const FIRE_INTERVAL := 0.55
const MUZZLE_OFFSET := Vector2(0, -18)
const MAX_LEVEL := 3

var spec: Spec
var level := 1
var cooldown := 0.0
var attack_range: float
var shot_count := 0
var split_period := 0
var aim := Vector2.RIGHT
var flash := 0.0


func configure(definition: Spec, point: Vector2) -> void:
    spec = definition
    position = point
    attack_range = spec.distance


func advance(delta: float, enemies: Array[Enemy]) -> void:
    cooldown -= delta
    flash = maxf(0.0, flash - delta)
    if cooldown <= 0.0:
        try_fire(enemies)
        cooldown = FIRE_INTERVAL if spec == null else spec.interval / (1.0 + 0.2 * (level - 1))


func try_fire(enemies: Array[Enemy]) -> void:
    var nearest: Enemy
    var second: Enemy
    var best := attack_range * attack_range
    var next_best := best
    for enemy in enemies:
        var distance := position.distance_squared_to(enemy.position)
        if distance < best:
            second = nearest
            next_best = best
            nearest = enemy
            best = distance
        elif split_period > 0 and distance < next_best:
            second = enemy
            next_best = distance
    if nearest == null:
        return
    aim = position.direction_to(nearest.position)
    flash = 0.1
    shot_count += 1
    fired.emit(position + MUZZLE_OFFSET, nearest)
    if split_period > 0 and shot_count % split_period == 0 and second != null:
        fired.emit(position + MUZZLE_OFFSET, second)
