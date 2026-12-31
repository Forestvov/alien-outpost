extends Node2D

const LIFETIME := 0.78

class Hit:
    var cluster: Vector2i
    var origin: Vector2
    var lost: int
    var blocked: int
    var age := 0.0
    var lethal: bool
    var critical: bool
    var lane: int

class Trace:
    var start: Vector2
    var end: Vector2
    var tint: Color
    var age := 0.0

var hits: Array[Hit] = []
var traces: Array[Trace] = []
var sequence := 0
var boss_visible := false


func clear() -> void:
    hits.clear()
    traces.clear()
    sequence = 0
    boss_visible = false
    queue_redraw()


func show_hit(point: Vector2, hp: int, armor: int, lethal: bool, critical: bool = false) -> void:
    if hits.size() >= 96:
        hits.pop_front()
    var hit := Hit.new()
    hit.cluster = Vector2i((point / Vector2(90, 75)).floor())
    hit.origin = point
    # Separate simultaneous hits from neighboring targets, including lethal splashes.
    for i in range(hits.size() - 1, maxi(-1, hits.size() - 16), -1):
        var previous := hits[i]
        if previous.age > 0.28:
            break
        if absf(previous.origin.x - hit.origin.x) < 38 and absf(previous.origin.y - hit.origin.y) < 23:
            hit.origin.y = previous.origin.y - 24
            if hit.origin.y < 106:
                hit.origin.x += 44
                hit.origin.y = point.y
    hit.lost = hp
    hit.blocked = armor
    hit.lethal = lethal
    hit.critical = critical
    hit.lane = sequence % 3 - 1
    sequence += 1
    hits.append(hit)
    queue_redraw()


func beam(start: Vector2, end: Vector2, tint: Color) -> void:
    if traces.size() >= 64:
        traces.pop_front()
    var trace := Trace.new()
    trace.start = start
    trace.end = end
    trace.tint = tint
    traces.append(trace)


func advance(delta: float) -> void:
    if hits.is_empty() and traces.is_empty():
        return
    for i in range(hits.size() - 1, -1, -1):
        hits[i].age += delta
        if hits[i].age >= LIFETIME:
            hits.remove_at(i)
    for i in range(traces.size() - 1, -1, -1):
        traces[i].age += delta
        if traces[i].age >= 0.16:
            traces.remove_at(i)
    queue_redraw()


func _draw() -> void:
    for trace in traces:
        var alpha := 1.0 - trace.age / 0.16
        draw_line(trace.start, trace.end, Color(trace.tint, alpha * 0.25), 11, true)
        draw_line(trace.start, trace.end, Color(trace.tint, alpha), 4, true)
        draw_line(trace.start, trace.end, Color(Color.WHITE, alpha), 1.4, true)
    var font := ThemeDB.fallback_font
    # Keep the latest ordinary numbers readable under overlapping area attacks.
    var density: Dictionary[Vector2i, int] = {}
    for index in range(hits.size() - 1, -1, -1):
        var hit := hits[index]
        if hits.size() > 32 and not hit.critical and not hit.lethal:
            var count := int(density.get(hit.cluster, 0))
            if count >= 4:
                continue
            density[hit.cluster] = count + 1
        var t := hit.age / LIFETIME
        var fade := minf(1, (1.0 - t) * 3.2)
        var point := hit.origin + Vector2(hit.lane * (9 + 20 * t), -12 - 42 * t)
        var ceiling := 59.0
        if boss_visible and point.x >= 410 and point.x <= 860:
            ceiling = 95.0
        if point.x < 225 or point.x > 1055:
            ceiling = 151.0
        point.y = maxf(ceiling + 24, point.y)
        var tint := Color("ffce67") if hit.lethal else Color("fff6e3")
        var size := (24 if hit.lethal else 20) + int(6 * maxf(0, 1.0 - 6 * t))
        if hit.critical:
            tint = Color("ff5685")
            size += 8
            if t < 0.38:
                var ring := hit.origin + Vector2.DOWN*21
                draw_arc(ring,12+45*t,0,TAU,8,Color("ffe16d",1-t*2.5),3)
            point.y = maxf(point.y, ceiling + 17 + size)
            _number(font, point - Vector2(0, size), tr("КРИТ!"), tint, 15, fade)
        if t < 0.24:
            for i in 4:
                var d := Vector2.from_angle(PI * (0.25 + 0.5 * i))
                var center := hit.origin + Vector2(0, 23)
                draw_line(center + d * 6, center + d * 13, Color(tint, 1 - t * 4), 2.8, true)
        if hit.lost > 0:
            _number(font, point, str(hit.lost), tint, size, fade)
        if hit.blocked > 0:
            var offset := 39 if hit.lost > 0 else 0
            _number(font, point + Vector2(offset, 0), str(hit.blocked), Color("57deff"), size, fade)


func _number(font: Font, point: Vector2, text: String, tint: Color, size: int, alpha: float) -> void:
    var p := point - Vector2(40, 0)
    draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_CENTER, 80, size, 6, Color("170f23", alpha))
    draw_string(font, p, text, HORIZONTAL_ALIGNMENT_CENTER, 80, size, Color(tint, alpha))
