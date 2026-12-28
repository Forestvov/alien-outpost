extends Node2D

const Enemy := preload("res://combat/enemy.gd")

signal fired(origin: Vector2, target: Enemy)

const FIRE_INTERVAL := 0.55
const MUZZLE_OFFSET := Vector2(0, -18)

var cooldown := 0.0
var attack_range: float:
    set(value):
        if attack_range != value:
            attack_range = value
            queue_redraw()


func advance(delta: float, enemies: Array[Enemy]) -> void:
    cooldown -= delta
    if cooldown <= 0.0:
        try_fire(enemies)
        cooldown = FIRE_INTERVAL


func try_fire(enemies: Array[Enemy]) -> void:
    var nearest: Enemy
    var best_distance := attack_range * attack_range
    for enemy in enemies:
        var distance := position.distance_squared_to(enemy.position)
        if distance < best_distance:
            best_distance = distance
            nearest = enemy
    if nearest != null:
        fired.emit(position + MUZZLE_OFFSET, nearest)


func _draw() -> void:
    draw_arc(Vector2.ZERO, attack_range, 0, TAU, 96, Color(0.15, 0.8, 0.9, 0.13), 2.0)
