extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Turret := preload("res://combat/turret.gd")

const SPEED := 620.0
const HIT_DISTANCE := 16.0
var target: Enemy
var source: Turret
var tint := Color("4cffff")
var impact := false
var visual_offset := Vector2.ZERO
var flight := 0.0


func advance(delta: float, damage: int, skills: Array[String]) -> bool:
    if not is_instance_valid(target) or not target.is_inside_tree():
        return true
    if target.is_queued_for_deletion() or target.hp <= 0:
        return true
    if flight < 0.16:
        flight += delta
        queue_redraw()
    position = position.move_toward(target.position, SPEED * delta)
    if position.distance_to(target.position) >= HIT_DISTANCE:
        return false
    impact = true
    position = target.position
    if source and source.spec:
        damage = source.spec.power + source.level - 1
        target.slow = maxf(target.slow, source.spec.chill)
    elif "hunt" in skills and target.hp * 3 <= target.max_hp:
        damage *= 2
    if "venom" in skills and target.slow > 0.0:
        damage += 1
    target.take_damage(damage)
    return true


func _draw() -> void:
    var point := Vector2(0, -16) + visual_offset * maxf(0, 1.0 - flight / 0.16)
    draw_circle(point, 8, Color(tint, 0.24))
    draw_circle(point, 5, tint)
    draw_circle(point, 2, Color.WHITE)
