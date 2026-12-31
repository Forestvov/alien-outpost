extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Turret := preload("res://combat/turret.gd")

const Form := Turret.Form
const SPEED := 620.0
const HIT_DISTANCE := 16.0
var target: Enemy
var source: Turret
var form := Form.NONE
var visited: Array[Enemy] = []
var tint := Color("4cffff")
var impact := false
var critical := false
var crit_bonus := 0
var visual_offset := Vector2.ZERO
var flight := 0.0
var trail := Vector2.ZERO


func advance(delta: float, damage: int, skills: Array[String]) -> bool:
    if not is_instance_valid(target) or not target.is_inside_tree():
        return true
    if target.is_queued_for_deletion() or target.hp <= 0:
        return true
    if flight < 0.16:
        flight += delta
        queue_redraw()
    trail = position.direction_to(target.position)*minf(43.0,flight*SPEED)
    queue_redraw()
    position = position.move_toward(target.position, SPEED * delta)
    if position.distance_to(target.position) >= HIT_DISTANCE:
        return false
    impact = true
    position = target.position
    if source and source.spec:
        damage = source.power(form)
        if source.spec.chill > 0.0:
            target.chill(source.spec.chill + (2 if "honey" in skills else 0))
    elif "hunt" in skills and target.hp * 3 <= target.max_hp:
        damage *= 2
    if critical:
        damage += crit_bonus
    target.take_damage(target.direct_damage(damage, skills), critical, 0, source.slot if source else -1)
    return true


func _draw() -> void:
    var point := Vector2(0, -16) + visual_offset * maxf(0, 1.0 - flight / 0.16)
    if not trail.is_zero_approx():
        draw_line(point-trail,point,Color(tint,0.28),6,true)
        draw_line(point-trail*0.65,point,Color(tint,0.76),2,true)
    if form == Form.SEEKER:
        draw_arc(point, 10, 0, TAU, 12, tint, 3.0)
        draw_line(point - Vector2(12, 0), point + Vector2(12, 0), Color.WHITE, 2.0)
    elif form == Form.PLASMA:
        draw_circle(point, 16, Color(tint, 0.35))
        draw_circle(point, 10, tint)
    elif form == Form.MINIGUN or form == Form.WINCH:
        draw_line(point, point - source.aim * 16, tint, 3.0)
    if critical:
        draw_circle(point, 12, Color("ff368650"))
        draw_arc(point, 8, 0, TAU, 12, Color("ff86aa"), 2)
    draw_circle(point, 8, Color(tint, 0.24))
    draw_circle(point, 5, tint)
    draw_circle(point, 2, Color.WHITE)
