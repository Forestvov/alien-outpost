extends Node2D

const Audio := preload("res://audio/combat_audio.gd")
const Species := preload("res://data/enemies/spec.gd").Kind
const Kind := preload("res://data/defenses/spec.gd").Kind
const Chain := preload("res://combat/chain.gd")
const Models := preload("res://visuals/models.gd")
const INK := Color("231732")
const ACID := Color("b5ff3e")
const GOLD := Color("ffd051")
const MAX_BURSTS := 48
const MAX_SHOTS := 48
const MAX_SCRAP := 48
const MAX_BLASTS := 24
const MAX_IMPACTS := 16

class Impact:
    var center: Vector2
    var radius: float
    var tint: Color
    var age := 0.0

class Burst:
    var kind: int
    var origin: Vector2
    var tint: Color
    var scale: float
    var phase: float
    var age := 0.0

class Shot:
    var origin: Vector2
    var direction: Vector2
    var tint: Color
    var eject: bool
    var grade: int
    var form: int
    var age := 0.0

class Scrap:
    var start: Vector2
    var bend: Vector2
    var age := 0.0

class Explosion:
    var center: Vector2
    var radius: float
    var depth: int
    var age := 0.0

var scars: Array[Vector2] = []
var flare_points := PackedVector2Array()
var impacts: Array[Impact] = []
var ripple := 0.0
var shielded := false
var bursts: Array[Burst] = []
var shots: Array[Shot] = []
var scrap: Array[Scrap] = []
var blasts: Array[Explosion] = []
var collector: Vector2
var shake := 0.0
var offset := Vector2.ZERO
var motion := true
var phase := 0.0
var glint := 0.0
@onready var sound: Audio = $Audio


func _ready() -> void:
    for i in 16:
        var length := 0.39 if i % 2 else (1.2 if i % 4 == 0 else 0.74)
        flare_points.append(Vector2.from_angle(TAU * i / 16) * length)


func clear() -> void:
    scars.clear()
    impacts.clear()
    ripple = 0.0
    shielded = false
    bursts.clear()
    shots.clear()
    scrap.clear()
    blasts.clear()
    phase = 0.0
    glint = 0.0
    shake = 0.0
    offset = Vector2.ZERO
    sound.clear()
    queue_redraw()


func kick(power: float) -> void:
    if motion:
        shake = maxf(shake, power)


func set_motion(enabled: bool) -> void:
    motion = enabled
    shake = 0.0
    offset = Vector2.ZERO


func muzzle(origin: Vector2, axis: Vector2, kind: int, color: Color, critical: bool,
        grade: int = 1, form: int = 0) -> void:
    if shots.size() >= MAX_SHOTS:
        shots.pop_front()
    var shot := Shot.new()
    shot.origin = origin
    shot.grade = grade
    shot.form = form
    shot.direction = axis.normalized()
    shot.tint = Color("ff497e") if critical else color
    shot.eject = kind in [-1, Kind.GUN, Kind.MORTAR, Kind.SNIPER]
    shots.append(shot)
    sound.play(kind + 1 if kind < 8 else [Audio.Cue.MORTAR,Audio.Cue.FIRE,Audio.Cue.RAIL,Audio.Cue.DISC,Audio.Cue.CRYO,Audio.Cue.ARC][kind-8])
    if kind in [Kind.RAIL, Kind.SNIPER]:
        kick(1.7)
    queue_redraw()


func explode(point: Vector2, depth: int = 0, radius: float = Chain.RADIUS) -> void:
    if scars.size() >= 16:
        scars.pop_front()
    scars.append(point)
    if blasts.size() >= MAX_BLASTS:
        blasts.pop_front()
    var blast := Explosion.new()
    blast.center = point + Vector2.UP * 14
    blast.radius = radius
    blast.depth = depth
    blasts.append(blast)
    sound.play(Audio.Cue.BLAST)
    kick(3.2 if depth > 0 else 2.4)
    queue_redraw()


func shatter(point: Vector2, kind: int, factor: float) -> void:
    if bursts.size() >= MAX_BURSTS:
        bursts.pop_front()
    var burst := Burst.new()
    burst.kind = kind
    burst.origin = point
    burst.scale = clampf(factor, 0.6, 1.8)
    burst.tint = Models.SKIN[kind]
    burst.phase = fmod(point.x * 0.163 + point.y, TAU)
    bursts.append(burst)
    sound.play(Audio.Cue.SPLAT)
    if scrap.size() >= MAX_SCRAP:
        scrap.pop_front()
    var chip := Scrap.new()
    chip.start = point
    chip.bend = Vector2(cos(burst.phase) * 55, -66)
    scrap.append(chip)
    queue_redraw()


func hull_hit(blocked: bool) -> void:
    ripple = 0.38
    shielded = blocked
    sound.emphasize(Audio.Cue.CRYO if blocked else Audio.Cue.HIT, 2)
    if not blocked:
        kick(2.2)
    queue_redraw()


func impact(point: Vector2, tint: Color, radius: float) -> void:
    if impacts.size() >= MAX_IMPACTS:
        impacts.pop_front()
    var spark := Impact.new()
    spark.center = point + Vector2.UP * 21
    spark.tint = tint
    spark.radius = radius
    impacts.append(spark)
    queue_redraw()


func advance(delta: float) -> void:
    sound.advance(delta)
    phase += delta
    shake = maxf(0, shake - 18.0 * delta)
    offset = Vector2(sin(phase * 115), cos(phase * 93)) * shake
    if impacts.is_empty() and ripple <= 0 and bursts.is_empty() and shots.is_empty() \
            and scrap.is_empty() and blasts.is_empty() and glint <= 0:
        return
    ripple = maxf(0, ripple - delta)
    for i in range(impacts.size() - 1, -1, -1):
        impacts[i].age += delta
        if impacts[i].age >= 0.19:
            impacts.remove_at(i)
    glint = maxf(0, glint - delta)
    for i in range(shots.size() - 1, -1, -1):
        shots[i].age += delta
        if shots[i].age >= 0.48:
            shots.remove_at(i)
    for i in range(bursts.size() - 1, -1, -1):
        bursts[i].age += delta
        if bursts[i].age >= 2.8:
            bursts.remove_at(i)
    for i in range(blasts.size() - 1, -1, -1):
        blasts[i].age += delta
        if blasts[i].age >= 0.44:
            blasts.remove_at(i)
    for i in range(scrap.size() - 1, -1, -1):
        scrap[i].age += delta
        if scrap[i].age >= 0.70:
            scrap.remove_at(i)
            sound.play(Audio.Cue.SALVAGE)
            glint = 0.16
    queue_redraw()


func _draw() -> void:
    for p in scars:
        draw_set_transform(p,0,Vector2(1,0.48))
        draw_circle(Vector2.ZERO,24,Color("3c203646"))
        draw_arc(Vector2.ZERO,23,0.2,2.4,12,Color("ee9c7652"),2)
        for i in 4:
            var axis := Vector2.from_angle(i*1.7+p.x)
            var bend := axis*22+axis.orthogonal()*4
            draw_polyline([axis*8,bend,axis*32],Color("40163991"),2)
            draw_circle(bend+axis*16,2+i%3,Color("40163987"))
    draw_set_transform(Vector2.ZERO)
    # Keep fresh effects detailed. Older marks use fewer primitives during a mass kill.
    for i in bursts.size():
        var burst := bursts[i]
        if i >= bursts.size() - 9:
            _shatter(burst)
        else:
            var fade := minf(1, (2.8 - burst.age) / 1.4)
            draw_circle(burst.origin, 9 * burst.scale, Color(ACID, 0.44 * fade))
    for shot in shots:
        _report(shot)
    for i in blasts.size():
        if i >= blasts.size() - 6:
            _blast(blasts[i])
        else:
            var blast := blasts[i]
            var t := blast.age / 0.44
            draw_arc(blast.center, blast.radius * (1 - pow(1 - t, 3)), 0, TAU, 22, Color("ff9362", 1 - t), 2)
    for spark in impacts:
        var t := spark.age / 0.19
        var scale := spark.radius * (0.65 + sin(t * PI) * 0.6)
        _flare(spark.center, scale, spark.center.x, spark.tint, 1.0 - t * t)
    if ripple > 0:
        _shield()
    for chip in scrap:
        _collect(chip)
    if glint > 0:
        draw_arc(collector, 9 + 19 * glint / 0.16, 0, TAU, 22, Color(GOLD, glint / 0.16), 2.5)


func _shatter(b: Burst) -> void:
    var t := minf(1, b.age / 0.54)
    var spread := b.scale * (1 - pow(1 - t, 4))
    var alpha := minf(1, (2.8 - b.age) / 1.4)
    # Ground splashes remain after the airborne pieces have fallen.
    draw_set_transform(b.origin, 0, Vector2(1.0, 0.48))
    draw_circle(Vector2.ZERO, 17 * spread, Color("6bba15", 0.44 * alpha))
    for j in 10:
        var d := Vector2.from_angle(b.phase + 2.4 * j)
        var r := spread * (11 + (j * 17) % 38)
        draw_circle(d * r, (2 + j % 6) * spread, Color(ACID, alpha * 0.75))
    draw_set_transform(Vector2.ZERO)
    if motion and b.age < 1.65:
        # Caustic bubbles rise after the debris lands.
        for j in 3:
            var u := (b.age-0.18*j)/1.2
            if u <= 0 or u >= 1:
                continue
            var p := b.origin + Vector2(14*sin(b.phase+j*4+u*3),-32*u*u)*b.scale
            var r := (2.5+j)*sin(PI*u)
            draw_circle(p,r+1,Color("3c541c",0.76*alpha))
            draw_circle(p,r,Color(ACID,alpha))
            draw_circle(p-Vector2.ONE*r*0.3,r*0.36,Color(Color.WHITE,alpha))
    if t >= 1:
        if b.kind in [Species.SHELL,Species.SPITTER]:
            draw_arc(b.origin,10*b.scale,0.5,4.4,8,Color(b.tint,alpha),5)
        return
    if b.kind == Species.BLINK:
        draw_arc(b.origin, 20 + 43 * t, 0, TAU, 30, Color(b.tint, 1 - t), 4, true)
    for j in 8:
        var d := Vector2.from_angle(b.phase + j * 2.4)
        var p := b.origin + d * Vector2(1, 0.54) * (26 + (j * 17) % 44) * t * b.scale
        var lift := (1 - t) * (20 + (105 + 23 * (j % 4)) * t) * b.scale
        var center := p + Vector2.UP * lift
        var size := b.scale * (1 - t * t) * (7.5 if j < 3 else 3.5)
        if j > 0 and j < 4 and b.kind in [Species.SHELL, Species.BOSS]:
            draw_set_transform(center, b.phase + t * (8 + j))
            draw_rect(Rect2(-size, -size, 2 * size, 1.6 * size), INK)
            draw_rect(Rect2(-size, -size, 1.7 * size, size), b.tint)
            draw_set_transform(Vector2.ZERO)
            continue
        if b.kind in [Species.SPITTER, Species.BROOD]:
            draw_line(center, center - d * size * 2.8, ACID, maxf(1, size), true)
        draw_circle(center, size + 1, INK)
        draw_circle(center, size, Color("fff7d4") if j == 0 else (b.tint if j < 3 else ACID))
        if j == 0:
            draw_circle(center + Vector2.from_angle(15 * t) * size * 0.4, size * 0.45, INK)
        else:
            draw_circle(center - Vector2.ONE * size * 0.3, size * 0.32, Color.WHITE)


func _report(shot: Shot) -> void:
    var t := shot.age / 0.48
    var axis := shot.direction
    var side := axis.orthogonal()
    var point := shot.origin
    if t < 0.23:
        var flash := 1 - t / 0.23
        if flash > 0.2:
            _flare(point + axis * 10, 18 * flash, axis.angle(), shot.tint, flash)
        draw_circle(point, 19 * flash, Color(shot.tint, 0.36))
        draw_line(point - axis * 5, point + axis * 30 * flash, shot.tint, 9 * flash)
        draw_line(point, point + axis * 26 * flash, Color.WHITE, 4 * flash)
        draw_line(point - side * 13 * flash, point + side * 13 * flash, Color.WHITE, 2 * flash)
    if shot.grade >= 4 and t < 0.42:
        var fade := 1.0 - t / 0.42
        for sign_x: int in [-1, 1]:
            var jet := point + side * sign_x * (7 + 19 * t)
            draw_line(jet, jet + axis * 25 * fade, Color(shot.tint, fade), 3 * fade, true)
        if shot.grade == 5:
            var center := point + axis * t * 76
            if shot.form % 2:
                draw_arc(center, 8 + 50 * t, 0, TAU, 20, Color(shot.tint, fade), 3, true)
            else:
                _flare(center, 25 * fade, axis.angle() + 5 * t, shot.tint, fade)
    if shot.grade == 5 and motion and t < 0.55:
        for i in 5:
            var v := Vector2.from_angle(1.2566*i+t*5)
            draw_line(point+v*18,point+v*(22+55*t),Color(shot.tint,1-t/0.55),2.5)
    if shot.eject:
        for i in 3:
            var puff := point + axis * (8 + 14 * t) + Vector2(6 * sin(t * 3 + i * 2), -(16 + 9 * i) * t)
            draw_circle(puff, 3 + 9 * t, Color("c9bed3", 0.21 * (1 - t)))
        var shell := point - axis * 30 + side * 38 * t + Vector2.DOWN * (78 * t * t - 51 * t)
        var spin := Vector2.from_angle(19 * t) * 3.8
        draw_line(shell - spin, shell + spin, Color(GOLD, 1 - t * t), 2.6)


func _blast(b: Explosion) -> void:
    var t := b.age / 0.44
    var radius := b.radius * (1 - pow(1 - t, 3))
    var color := Color("ff426e") if b.depth else Color("ff7326")
    draw_circle(b.center, radius, Color(color, 0.14 * (1 - t)))
    draw_arc(b.center, radius, 0, TAU, 40, Color(color, 1 - t), 6 * (1 - t))
    draw_arc(b.center, radius * 0.94, 0, TAU, 40, Color("fff7aa", 1 - t), 2)
    if motion and t < 0.45:
        draw_arc(b.center,radius*1.32,0,TAU,28,Color("fff0b6",0.55-t),4)
    var heat := maxf(0, 1 - t * 1.65)
    draw_circle(b.center, b.radius * 0.34 * heat, Color("fff7a4", heat))
    for j in 13:
        var axis := Vector2.from_angle(j * 2.4 + b.center.x)
        var core := b.center + axis * radius * (0.48 + (j % 4) * 0.16)
        var end := core + axis * (8 + 23 * (1 - t))
        var middle := core.lerp(end, 0.32)
        draw_line(core, end, Color(color, 1 - t), 6 * (1 - t))
        draw_line(middle, end, Color("fffbc4", 1 - t), 2.0)
        if heat > 0.0:
            draw_line(b.center, core, Color("ffae39", heat), heat * (11 + (j % 3) * 4))
            draw_line(b.center, core * 0.7 + b.center * 0.3, Color("fffac7", heat), heat * 6)
    if motion:
        for i in 5:
            var drift := Vector2.from_angle(i*2.4+b.center.y)*radius*0.68
            var ember := b.center+drift+Vector2.UP*(t*t*62)
            draw_line(ember,ember+Vector2.DOWN*8,Color(color,1-t),3)
            draw_circle(ember,2.5*(1-t),Color("fff5a2"))
        _cloud(b.center, minf(96.0, b.radius), t, color)


func _collect(chip: Scrap) -> void:
    var t := chip.age / 0.70
    var p := chip.start.lerp(collector, t * t) + chip.bend * (4 * t * (1 - t))
    var tail := p.direction_to(collector) * (32 * t)
    draw_line(p - tail, p, Color(GOLD, 0.52), 3)
    if scrap.size() > 18:
        draw_circle(p, 4.5, GOLD)
        return
    draw_set_transform(p, 0.78 + t * TAU)
    draw_rect(Rect2(-6, -6, 12, 12), INK)
    draw_rect(Rect2(-5, -5, 10, 10), GOLD)
    draw_rect(Rect2(-3, -3, 5, 5), Color("fff9b1"))
    draw_set_transform(Vector2.ZERO)


# Ink silhouette, colored rim and a shorter hot core share the same points.
func _flare(center: Vector2, radius: float, angle: float, tint: Color, alpha: float) -> void:
    draw_set_transform(center, angle, Vector2.ONE * (radius + 2.5))
    draw_colored_polygon(flare_points, Color(INK, alpha))
    draw_set_transform(center, angle, Vector2.ONE * radius)
    draw_colored_polygon(flare_points, Color(tint, alpha))
    draw_set_transform(center, angle, Vector2.ONE * radius * 0.64)
    draw_colored_polygon(flare_points, Color("fff7d6", alpha))
    draw_set_transform(Vector2.ZERO)


func _cloud(center: Vector2, radius: float, t: float, tint: Color) -> void:
    var opacity := minf(1, (1 - t) * 2.1)
    var scale := radius * (0.25 + 0.75 * sin(PI * t))
    # Lift the smoke after the flash. Keep the annulus clear for targeting.
    for i in 7:
        var d := Vector2.from_angle(0.7 + TAU * i / 7)
        var p := center + d * radius * (0.12 + t * 0.39) + Vector2.UP * (radius * t * t * 0.64)
        var r := scale * (0.11 + 0.045 * (i % 3))
        var smoke := tint.lerp(Color("683a71"), smoothstep(0.22, 0.66, t))
        draw_circle(p, r + 2, Color(INK, opacity), true, -1, true)
        draw_circle(p, r, Color(smoke, opacity), true, -1, true)
        var light := Color("ffe069").lerp(Color("ac7bb3"), smoothstep(0.25, 0.7, t))
        draw_circle(p - Vector2.ONE * r * 0.28, r * 0.55, Color(light, opacity), true, -1, true)
    if t < 0.46:
        _flare(center, scale * 0.78, center.y, tint, 1.0 - t / 0.46)


func _shield() -> void:
    var t := 1.0 - ripple / 0.38
    var radius := 85.0 + 34.0 * t if motion else 94.0
    var tint := Color("72faff") if shielded else Color("ff526e")
    draw_set_transform(collector, 0, Vector2(1.0, 0.67))
    for j in 10:
        var angle := TAU * j / 10
        draw_arc(Vector2.ZERO, radius, angle, angle + 0.5, 10, Color(INK, 1 - t), 9, true)
        draw_arc(Vector2.ZERO, radius, angle, angle + 0.5, 10, Color(tint, 1 - t), 5, true)
        if shielded:
            draw_arc(Vector2.ZERO, radius - 7, angle, angle + 0.5, 10, Color(Color.WHITE, 1 - t), 2)
    draw_set_transform(Vector2.ZERO)
