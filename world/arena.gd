extends Node2D

const TILE_W := 72.0
const TILE_H := 36.0
const GRID_SIZE := 12


func spawn_position() -> Vector2:
    var side := randi() % 4
    match side:
        0: return Vector2(randf_range(250, 1030), 115)
        1: return Vector2(1080, randf_range(180, 590))
        2: return Vector2(randf_range(250, 1030), 620)
        3: return Vector2(200, randf_range(180, 590))
    return Vector2.ZERO


func _draw() -> void:
    # Diamond-shaped isometric ground tiles.
    for x in range(GRID_SIZE):
        for y in range(GRID_SIZE):
            var p := Vector2(
                640 + (float(x - y) * TILE_W * 0.5),
                330 + (float(x + y - GRID_SIZE) * TILE_H * 0.5)
            )
            var points := PackedVector2Array([
                p + Vector2(0, -TILE_H * 0.5),
                p + Vector2(TILE_W * 0.5, 0),
                p + Vector2(0, TILE_H * 0.5),
                p + Vector2(-TILE_W * 0.5, 0)
            ])
            var shade := 0.12 + float((x + y) % 3) * 0.018
            draw_colored_polygon(points, Color(0.10, 0.18 + shade, 0.20 + shade, 1))
            for k in range(4):
                draw_line(points[k], points[(k + 1) % 4], Color(0.20, 0.32, 0.34, 0.65), 1.0)

    # A few glowing cracks and perimeter lights give the arena some character.
    for i in range(8):
        var x := 300.0 + float(i) * 95.0
        draw_circle(Vector2(x, 590), 3.0, Color(0.1, 0.75, 0.8, 0.45))
