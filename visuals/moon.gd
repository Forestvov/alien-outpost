extends RefCounted

const Geometry := preload("res://visuals/facets.gd")

var rng := RandomNumberGenerator.new()
var geo := Geometry.new()


func build(pads: Array) -> ArrayMesh:
    rng.seed = 612401
    var grid: Array[Vector3] = []
    for z in 23:
        for x in 23:
            grid.append(Vector3((x - 11) * 70 + rng.randf_range(-18, 18), -2, (z - 11) * 82 + rng.randf_range(-26, 26)))
    for z in 22:
        for x in 22:
            var i := z * 23 + x
            var a := grid[i]
            var tint := Color("40335d").lerp(Color("191730"), clampf(a.length() / 890, 0, 1))
            geo.triangle(a, grid[i + 1], grid[i + 24], tint, rng.randf_range(0.94, 1.06))
            geo.triangle(a, grid[i + 23], grid[i + 24], tint, rng.randf_range(0.92, 1.08))
    for point in [Vector3(-494, 0, -301), Vector3(410, 0, -435), Vector3(520, 0, 240),
            Vector3(-381, 0, 391), Vector3(84, 0, 530), Vector3(-112, 0, -535)]:
        _crater(point, rng.randf_range(67, 125))
    for i in 45:
        var p := Vector3(rng.randf_range(-640, 640), -0.7, rng.randf_range(-700, 700))
        if p.length() > 265:
            _crater(p, rng.randf_range(10, 43))
    for i in 520:
        var p := Vector3(rng.randf_range(-650, 650), -1.6, rng.randf_range(-705, 705))
        var r := rng.randf_range(1.4, 6.5)
        if p.length() < 260:
            r *= 0.5
        geo.drum(p, r, r * 0.56, r * 0.87, Color("665589") if i % 4 == 0 else Color("443967"), 5)
    for i in 76:
        var p := Vector3(rng.randf_range(-640, 640), 0.0, rng.randf_range(-690, 690))
        if absf(p.x) < 465 and absf(p.z) < 472:
            continue
        if i % 3 == 0:
            _flora(p, i % 2 == 0)
        else:
            for j in 4:
                var r := rng.randf_range(6, 32)
                var base := p + Vector3(rng.randf_range(-32, 32), 0, rng.randf_range(-28, 28))
                geo.disk(base, Vector2(r * 1.4, r), Color("171429"))
                geo.drum(base, r, 0.6 * r, rng.randf_range(0.6, 1.6) * r, Color("50476f"), 6)
    # The wreck carved two grooves through the dust.
    for sign_x in [-1, 1]:
        geo.box(Vector3(-149, -0.7, -114 + sign_x * 36), Vector3(318, 0.65, 31), Color("221c35"), -0.67)
        for i in 14:
            geo.box(Vector3(-274 + i * 18, 0, -211 + i * 14 + sign_x * 35), Vector3(10, 2, 6), Color("604a68"), -0.67)
    for i in 32:
        var a := TAU * i / 32
        var p := Vector3(cos(a) * 142, 0.9, sin(a) * 142 + 10)
        geo.box(p, Vector3(3.0, 0.8, 17), Color("84638b") if i % 4 else Color("ffc479"), -a)
    for pad: Vector2 in pads:
        var point := Vector3(pad.x - 640, 0, (pad.y - 360) * 2)
        geo.disk(point + Vector3.UP * 0.5, Vector2(59, 49), Color("241e32"), 12)
        for i in 8:
            var angle := i * TAU / 8.0
            geo.box(point + Vector3(44*cos(angle), 1.7, 44*sin(angle)), Vector3(8, 2, 9), Color("d09b64"), -angle)
        geo.drum(point, 43, 39, 5, Color("151629"), 8)
        geo.drum(point + Vector3.UP * 5, 37, 32, 4, Color("575886"), 8)
        geo.disk(point + Vector3.UP * 9.5, Vector2.ONE * 27, Color("272640"), 8)
        for j in 4:
            var a := j * PI * 0.5
            geo.box(point + Vector3(32 * cos(a), 10, 32 * sin(a)), Vector3(4, 2, 12), Color("66fbee"), -a)
    for i in 25:
        var a := rng.randf_range(0, TAU)
        var v := Vector3(cos(a), 0, sin(a))
        var p := v * rng.randf_range(270, 640)
        for j in 9:
            var turn := a + rng.randf_range(-0.88, 0.88)
            var length := rng.randf_range(8, 32)
            var step := Vector3(cos(turn), 0, sin(turn)) * length
            geo.box(p + step / 2.0, Vector3(length + 2, 0.4, 2.8), Color("171126"), -turn)
            if i % 4 == 0:
                geo.box(p + step / 2.0 + Vector3.UP, Vector3(length, 0.25, 1.2), Color("f2579a"), -turn)
            p += step
    return geo.finish(true)


func _crater(p: Vector3, r: float) -> void:
    var size := Vector2.ONE * r
    geo.band(p, size * 1.15, size * 0.88, r * 0.1, Color("544773"), 14)
    geo.band(p + Vector3.UP * 0.1 * r, size * 0.88, size * 0.64, -0.1 * r, Color("262139"), 14)
    geo.disk(p, size * 0.65, Color("171526"), 14)


func _flora(p: Vector3, pink: bool) -> void:
    var color := Color("ff48cb") if pink else Color("62f7d8")
    geo.disk(p, Vector2(38, 29), Color("19182f"))
    for j in 6:
        var offset := Vector2.from_angle(j * 1.047) * rng.randf_range(12, 31)
        var h := rng.randf_range(16, 51)
        geo.band(p, Vector2.ONE * 5, Vector2.ONE * 3, h, color.darkened(0.49), 5, true, offset)
        var end := p + Vector3(offset.x, h, offset.y)
        geo.orb(end, Vector3(7, 9, 7), color, 6)
        geo.orb(end + Vector3.UP * 6, Vector3(4, 4, 4), Color("fff7a4"), 5)
