extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Evolution := preload("res://data/defenses/evolution.gd")
const Form := Evolution.Form
signal bomb_exploded(center: Vector2, radius: float)

class Zone:
    var slot := -1
    var owner_id := 0
    var spent := false
    var form: Form
    var center: Vector2
    var end: Vector2
    var radius: float
    var lifetime: float
    var age := 0.0
    var period := 0.0
    var ticks := 0
    var damage := 0

var zones: Array[Zone] = []


func clear() -> void:
    zones.clear()
    queue_redraw()


func add(form: Form, point: Vector2, radius: float, lifetime: float, period: float = 0.0,
        damage: int = 0, end: Vector2 = Vector2.ZERO, owner_id: int = 0, slot: int = -1) -> void:
    var zone := Zone.new()
    zone.slot = slot
    zone.owner_id = owner_id
    zone.form = form
    zone.center = point
    zone.radius = radius
    zone.lifetime = lifetime
    zone.period = period
    zone.damage = damage
    zone.end = end
    zones.append(zone)
    queue_redraw()


func advance(delta: float, enemies: Array[Enemy], hull: Vector2) -> void:
    if zones.is_empty():
        return
    for i in range(zones.size() - 1, -1, -1):
        var zone := zones[i]
        if zone.spent:
            zones.remove_at(i)
            continue
        var elapsed := minf(delta, zone.lifetime - zone.age)
        zone.age = minf(zone.lifetime, zone.age + delta)
        if zone.form == Form.GRAVITY:
            for enemy in enemies:
                if enemy.position.distance_squared_to(zone.center) <= zone.radius * zone.radius:
                    enemy.pull_toward(zone.center, 105.0 * elapsed, hull)
        elif zone.form == Form.CLUSTER:
            if zone.age >= zone.lifetime:
                bomb_exploded.emit(zone.center, zone.radius)
                _tick(zone, enemies)
        else:
            while zone.period > 0.0 and zone.age + 0.00001 >= (zone.ticks + 1) * zone.period:
                zone.ticks += 1
                _tick(zone, enemies)
        if zone.age >= zone.lifetime:
            zones.remove_at(i)
    queue_redraw()


func _tick(zone: Zone, enemies: Array[Enemy]) -> void:
    for i in range(enemies.size() - 1, -1, -1):
        var enemy := enemies[i]
        var center := zone.center
        if zone.form == Form.LASER:
            center = Geometry2D.get_closest_point_to_segment(enemy.position, zone.center, zone.end)
        if center.distance_squared_to(enemy.position) > zone.radius * zone.radius:
            continue
        if zone.form == Form.NAPALM:
            enemy.ignite(1.5, zone.damage, zone.slot)
        else:
            if zone.form == Form.SLUDGE and zone.owner_id:
                enemy.slow = maxf(enemy.slow,0.65)
            if zone.form == Form.FIELD:
                enemy.contact.emit(Enemy.Element.ARC)
            elif zone.form == Form.LASER:
                enemy.contact.emit(Enemy.Element.RAIL)
            enemy.take_damage(zone.damage, false, 0, zone.slot)


func _draw() -> void:
    for zone in zones:
        if zone.spent:
            continue
        var c := zone.center
        var r := zone.radius
        var t := zone.age / zone.lifetime
        var tint: Color = Evolution.COLORS[zone.form]
        if zone.form == Form.LASER:
            var offset := Vector2.UP * 18
            var start := c + offset
            var end := zone.end + offset
            draw_line(start, end, Color(tint, 0.18), r * 2)
            draw_line(start, end, Color(tint, 0.85), 7 - 4 * t)
            draw_line(start, end, Color.WHITE, 2)
            continue
        draw_circle(c, r, Color(tint, 0.12))
        draw_arc(c, r, 0, TAU, 40, Color(tint, 0.6), 1.6)
        match zone.form:
            Form.GRAVITY:
                draw_circle(c, 21, Color("170e31"))
                draw_arc(c, 22, 0, TAU, 32, tint, 3)
                for i in 4:
                    var angle := t * 9 + i * PI * 0.5
                    for j in 6:
                        var a := angle + j * 0.24
                        draw_arc(c, 26 + j * 0.12 * r, a, a + 0.31, 5, Color(tint, 0.9 - j * 0.12), 4)
            Form.CLUSTER:
                draw_line(c + Vector2.UP * (1 - t) * 92, c, Color(tint, 0.5), 2)
                draw_circle(c + Vector2.UP * (1 - t) * 92, 6, tint)
                draw_arc(c, r * (1 - t), 0, TAU, 20, tint, 2)
            Form.NAPALM:
                for i in 13:
                    var base := c + Vector2.from_angle(2.4 * i) * r * sqrt(i / 14.0)
                    var flame := 10 + 5 * sin(i + zone.age * 20)
                    draw_circle(base, flame, Color("ff481c88"))
                    draw_line(base, base - Vector2(3, flame), Color("ffcb51"), 4)
            Form.FIELD:
                for i in 6:
                    var axis := Vector2.from_angle(i * TAU / 6 + t * 2)
                    var elbow := c + axis.rotated(sin(zone.age * 24 + i) * 0.41) * r * 0.52
                    draw_line(c, elbow, tint, 2)
                    draw_line(elbow, c + axis * r, tint, 2)
                draw_arc(c, fmod(zone.age / zone.period, 1) * r, 0, TAU, 28, Color.WHITE, 1.7)
            Form.SLUDGE, Form.SOLVENT:
                for i in 12:
                    var bubble := fmod(t*3 + i*0.17,1.0)
                    var p := c + Vector2.from_angle(i*2.39)*r*sqrt(i/13.0)
                    draw_circle(p,12,Color(tint,0.17))
                    draw_arc(p+Vector2.UP*bubble*18,6*(1-bubble),0,TAU,10,Color(tint,1-bubble),2)
            Form.SAW:
                draw_arc(c, r * 0.73, 0, TAU, 20, Color("dee4ef"), 4)
                for i in 14:
                    var dir := Vector2.from_angle(i * TAU / 14 + zone.age * 11)
                    draw_line(c + dir * r * 0.73, c + dir.rotated(0.18) * r, tint, 5)
