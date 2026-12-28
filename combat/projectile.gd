extends Node2D

const Enemy := preload("res://combat/enemy.gd")

const SPEED := 620.0
const HIT_DISTANCE := 16.0

var target: Enemy


# Return true when the projectile should be retired. Damage is sampled at impact.
func advance(delta: float, damage: int) -> bool:
    if not is_instance_valid(target) or not target.is_inside_tree():
        return true
    if target.is_queued_for_deletion() or target.hp <= 0:
        return true
    position = position.move_toward(target.position, SPEED * delta)
    if position.distance_to(target.position) < HIT_DISTANCE:
        target.take_damage(damage)
        return true
    return false


func _draw() -> void:
    draw_circle(Vector2.ZERO, 5.0, Color(0.3, 0.95, 1.0))
    draw_circle(Vector2.ZERO, 2.0, Color.WHITE)
