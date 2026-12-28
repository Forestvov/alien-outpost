extends Node2D

signal damaged(amount: int)

const MAX_HP := 100

var hp := MAX_HP


func reset() -> void:
    hp = MAX_HP


func take_damage(amount: int) -> void:
    if amount <= 0 or hp == 0:
        return
    hp = maxi(0, hp - amount)
    damaged.emit(amount)


func _draw() -> void:
    # Shadow and layered reactor platform.
    draw_set_transform(Vector2(0, 20), 0.0, Vector2(94, 38))
    draw_circle(Vector2.ZERO, 1.0, Color(0.015, 0.025, 0.035, 0.7))
    draw_set_transform(Vector2.ZERO)
    var platform := PackedVector2Array([
        Vector2(0, -44), Vector2(88, 0),
        Vector2(0, 44), Vector2(-88, 0)
    ])
    draw_colored_polygon(platform, Color(0.20, 0.34, 0.39))
    draw_polyline(PackedVector2Array([platform[0], platform[1], platform[2], platform[3], platform[0]]), Color(0.35, 0.85, 0.88), 3.0)
    draw_rect(Rect2(Vector2(-30, -58), Vector2(60, 55)), Color(0.16, 0.27, 0.33))
    draw_rect(Rect2(Vector2(-22, -66), Vector2(44, 18)), Color(0.22, 0.48, 0.54))
    draw_circle(Vector2(0, -39), 13, Color(0.15, 0.9, 1.0))
    draw_circle(Vector2(0, -39), 6, Color(0.8, 1.0, 1.0))
    draw_line(Vector2(-38, -5), Vector2(38, -5), Color(0.4, 0.85, 0.9), 2.0)
