extends Node2D

const Synergies := preload("res://combat/synergies.gd")
const Defenses := preload("res://run/defenses.gd")
const Reaction := Synergies.Reaction
const LIFETIME := 1.05
const MAX_MARKS := 8

class Mark:
    var kind: Reaction
    var center: Vector2
    var label: String
    var box: Rect2
    var age := 0.0

var marks: Array[Mark] = []


func clear() -> void:
    marks.clear()
    queue_redraw()


func show_reaction(kind: Reaction, center: Vector2, damage: int) -> void:
    if marks.size() >= MAX_MARKS:
        marks.pop_front()
    var mark := Mark.new()
    mark.kind = kind
    mark.center = center
    mark.label = tr(Synergies.NAMES[kind])
    if damage > 0:
        mark.label += "  •  %d" % damage
    var width := ThemeDB.fallback_font.get_string_size(mark.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 24
    var x := clampf(center.x - width * 0.5, 15, 1265 - width)
    var ceiling := 208.0 if x < 203 else (162.0 if x + width > 1075 else 108.0)
    var y := clampf(center.y - 115, ceiling, 640)
    mark.box = Rect2(x, y, width, 28)
    for i in range(1, 33):
        if not _overlaps(mark.box):
            break
        var offset := ceilf(i * 0.5) * 34 * (1 if i % 2 else -1)
        if y + offset >= ceiling and y + offset <= 640:
            mark.box.position.y = y + offset
    marks.append(mark)
    queue_redraw()


func _overlaps(box: Rect2) -> bool:
    for pad: Vector2 in Defenses.PADS:
        if box.intersects(Rect2(pad + Vector2(-38, 4), Vector2(76, 52))):
            return true
    for old in marks:
        if old.box.grow(2).intersects(box):
            return true
    return false


func advance(delta: float) -> void:
    if marks.is_empty():
        return
    for i in range(marks.size() - 1, -1, -1):
        marks[i].age += delta
        if marks[i].age >= LIFETIME:
            marks.remove_at(i)
    queue_redraw()


func _draw() -> void:
    for mark in marks:
        if mark.age < 0.42:
            _flash(mark)
    for mark in marks:
        var tint: Color = Synergies.COLORS[mark.kind]
        var alpha := minf(1, (LIFETIME - mark.age) * 4)
        var box := mark.box
        box.position.y -= mark.age * 6
        draw_rect(box, Color("130f25", alpha * 0.94))
        draw_rect(Rect2(box.position, Vector2(4, box.size.y)), Color(tint, alpha))
        draw_string(ThemeDB.fallback_font, box.position + Vector2(1, 20), mark.label,
            HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 16, Color(tint, alpha))


func _flash(mark: Mark) -> void:
    var t := mark.age / 0.42
    var tint: Color = Synergies.COLORS[mark.kind]
    var center := mark.center + Vector2.UP * 14
    var r: float = Synergies.RADII[mark.kind]
    var radius := r * (1 - pow(1 - t, 3))
    var fade := 1.0 - t
    match mark.kind:
        Reaction.THERMAL:
            draw_arc(center, radius, t * 2, t * 2 + PI, 24, Color(tint, fade), 5, true)
            draw_arc(center, radius, t * 2 + PI, t * 2 + TAU, 24, Color("69ecff", fade), 5, true)
        Reaction.CONDUCTION:
            draw_arc(center, radius * 0.43, 0, TAU, 6, Color(tint, fade), 3)
        Reaction.COLLAPSE:
            draw_circle(center, r * fade * 0.46, Color("190f32", fade))
            for i in 3:
                draw_arc(center, (r - i * 27) * fade, 0, TAU, 32, Color(tint, fade), 3)
        Reaction.SHATTER:
            for i in 12:
                var axis := Vector2.from_angle(i * TAU / 12)
                var tip := center + axis * radius * (0.65 + 0.26 * (i % 2))
                draw_line(tip - axis * 26, tip, Color(tint, fade), 4, true)
        Reaction.DETONATION:
            draw_circle(center, radius, Color(tint, 0.18 * fade))
            draw_arc(center, radius, 0, TAU, 40, Color(tint, fade), 5)
            for i in 9:
                var axis := Vector2.from_angle(i * TAU / 9)
                draw_line(center + axis * radius * 0.72, center + axis * radius, Color("ffd783", fade), 3)
