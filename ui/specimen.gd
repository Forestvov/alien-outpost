extends Control

# Hand-drawn field guide icons with the same silhouettes as the combat models.
var kind: int
var pigment: Color


func _draw() -> void:
    var ink := Color("110f22")
    var c := Vector2(26, 28)
    draw_circle(c, 24, ink)
    if kind in [1, 2, 6]:
        for side in [-1, 1]:
            var start := c + Vector2(9 * side, -6)
            draw_colored_polygon(PackedVector2Array([start, start + Vector2(8 * side, 5),
                start + Vector2(side * 10, -14)]), Color("faf0da") if kind == 2 else pigment)
    if kind == 4:
        for i in 6:
            draw_circle(c + Vector2.from_angle(i * TAU / 6) * 15, 6, Color("f579c9"))
    draw_circle(c, 16, pigment.darkened(0.35))
    draw_circle(c + Vector2(0, -3), 14, pigment)
    draw_circle(c + Vector2(0, 7), 5, ink)
    if kind == 5:
        draw_arc(c + Vector2(0, 7), 7, 0, TAU, 18, pigment, 3, true)
    var count := 1 if kind < 2 else 2
    for i in count:
        var eye := c + Vector2(0 if count == 1 else -7 + i * 14, -5)
        draw_circle(eye, 8, ink)
        draw_circle(eye, 7, Color("fff7dc"))
        draw_circle(eye + Vector2(2, 0), 4, ink)
        draw_circle(eye + Vector2(3, -1), 1.4, Color.WHITE)
    if kind == 3:
        draw_rect(Rect2(11, 6, 30, 8), Color.WHITE)
        draw_rect(Rect2(24, 4, 4, 11), Color("e04864"))
        draw_rect(Rect2(20, 8, 12, 4), Color("e04864"))
