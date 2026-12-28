extends Node2D

const Reactor := preload("res://world/reactor.gd")

signal died

const ATTACK_DISTANCE := 52.0
const ATTACK_INTERVAL := 0.9

var max_hp := 1
var hp := max_hp
var speed: float
var damage: int
var attack_timer := 0.0


func setup(wave: int, spawn: Vector2) -> void:
    position = spawn
    max_hp = 2 + int(wave / 3)
    hp = max_hp
    speed = 24.0 + minf(wave * 1.4, 24.0)
    damage = 4 + int(wave / 4)


func advance(delta: float, reactor: Reactor) -> void:
    var direction := (reactor.position - position).normalized()
    position += direction * speed * delta
    attack_timer -= delta
    if attack_timer <= 0.0 and position.distance_to(reactor.position) < ATTACK_DISTANCE:
        reactor.take_damage(damage)
        attack_timer = ATTACK_INTERVAL


func take_damage(amount: int) -> void:
    if hp <= 0 or amount <= 0:
        return
    hp = maxi(0, hp - amount)
    if hp == 0:
        died.emit()
    else:
        queue_redraw()


func _draw() -> void:
    # Movement changes the node transform. Only HP changes invalidate the drawing.
    var shadow := PackedVector2Array()
    for i in 24:
        var angle := TAU * float(i) / 24.0
        shadow.append(Vector2(cos(angle) * 17, 12 + sin(angle) * 8))
    draw_colored_polygon(shadow, Color(0.01, 0.02, 0.025, 0.65))
    draw_colored_polygon(PackedVector2Array([
        Vector2(-13, 1), Vector2(-8, -15), Vector2(0, -21),
        Vector2(10, -14), Vector2(14, 3), Vector2(0, 12)
    ]), Color(0.34, 0.72, 0.43))
    draw_circle(Vector2(0, -18), 9, Color(0.48, 0.86, 0.53))
    draw_circle(Vector2(-4, -19), 2, Color(0.9, 0.2, 0.18))
    draw_circle(Vector2(4, -19), 2, Color(0.9, 0.2, 0.18))
    var ratio := float(hp) / max_hp
    draw_rect(Rect2(-13, -32, 26, 4), Color(0.12, 0.08, 0.08))
    draw_rect(Rect2(-13, -32, 26.0 * ratio, 4), Color(0.95, 0.3, 0.22))
