extends RefCounted

const Geometry := preload("res://visuals/facets.gd")
const Evolution := preload("res://data/defenses/evolution.gd")
const Form := Evolution.Form
const STEEL := Color("7785ad")
const DARK := Color("211b3c")
const LIGHT := Color("e6eeff")


static func build(g: Geometry, form: Form, tint: Color) -> void:
    var pivot := Vector3(0, 27, 0)
    g.box(pivot, Vector3(28, 17, 26), DARK)
    g.box(pivot + Vector3(-5, 9, 0), Vector3(18, 3, 25), tint)
    for side in [-1, 1]:
        g.box(pivot + Vector3(-4, 1, side * 14), Vector3(22, 14, 4), STEEL)
        g.box(pivot + Vector3(-6, 9, side * 14), Vector3(12, 3, 4), LIGHT)
    match form:
        Form.MINIGUN:
            for i in 6:
                var a := TAU * i / 6
                _tube(g, Vector3(23, 28 + sin(a) * 8, cos(a) * 8), 37, 4.5, tint)
            for x in [14, 32]:
                g.box(Vector3(x, 28, 0), Vector3(4, 21, 21), STEEL)
            g.drum(Vector3(-12, 22, 0), 13, 13, 23, DARK)
            g.drum(Vector3(-12, 45, 0), 12, 10, 4, tint)
        Form.BURST:
            _tube(g, Vector3(23, 28, 0), 34, 15, tint)
            for i in 4:
                g.drum(Vector3(-13 + i * 7, 32, -11), 3, 3, 12, tint, 6)
                g.drum(Vector3(-13 + i * 7, 44, -11), 3, 0, 5, LIGHT, 6)
        Form.CLUSTER:
            for i in 3:
                _tube(g, Vector3(20, 27, (i - 1) * 12), 32, 10, tint)
            _tube(g, Vector3(13, 39, 0), 33, 12, LIGHT)
        Form.GRAVITY:
            g.orb(Vector3(11, 40, 0), Vector3.ONE * 17, Color("130d26"))
            for h in [32, 47]:
                for i in 12:
                    var a := i * TAU / 12
                    g.box(Vector3(11 + 20 * cos(a), h, 20 * sin(a)), Vector3(3, 3, 11), tint, -a)
            _tube(g, Vector3(26, 26, 0), 28, 10, tint)
        Form.SHARDS, Form.ZERO:
            var count := 3 if form == Form.SHARDS else 6
            for i in count:
                var a := i * TAU / count
                var axis := Vector2.from_angle(a)
                g.band(Vector3(axis.x * 11, 34, axis.y * 11), Vector2.ONE * 7, Vector2.ZERO,
                    24 if count == 3 else 15, tint, 5, true, axis * 10)
            if form == Form.ZERO:
                g.orb(Vector3(0, 49, 0), Vector3.ONE * 10, LIGHT)
            _tube(g, Vector3(22, 27, 0), 34, 8 if count == 3 else 16, tint)
        Form.LIGHTNING:
            for side in [-1, 1]:
                var root := Vector3(1, 34, side * 12)
                g.drum(root, 5, 5, 20, STEEL)
                for j in 3:
                    g.drum(root + Vector3.UP * j * 6, 9, 9, 3, tint)
                g.orb(root + Vector3.UP * 21, Vector3.ONE * 6, LIGHT)
        Form.FIELD:
            g.drum(Vector3.UP * 36, 8, 24, 12, STEEL)
            g.drum(Vector3.UP * 48, 24, 24, 3, tint)
            g.drum(Vector3.UP * 51, 19, 13, 3, DARK)
            g.orb(Vector3.UP * 56, Vector3.ONE * 7, LIGHT)
        Form.LASER:
            for side in [-1, 1]:
                _tube(g, Vector3(24, 31, side * 10), 43, 6, LIGHT)
            g.orb(Vector3(26, 31, 0), Vector3(18, 8, 8), tint)
            g.box(Vector3(-8, 43, 0), Vector3(13, 14, 12), STEEL)
            g.box(Vector3(-8, 50, 0), Vector3(13, 3, 12), tint)
        Form.TRIPLE:
            for j in range(-1, 2):
                var a := j * 0.34
                var p := Vector3(25 * cos(a), 29, 25 * sin(a))
                g.box(p, Vector3(41, 8, 7), STEEL, -a)
                g.box(p + Vector3.UP * 5, Vector3(40, 3, 4), tint, -a)
        Form.NAPALM:
            for side in [-1, 1]:
                var tank := Vector3(-9, 18, side * 15)
                g.drum(tank, 9, 9, 25, tint)
                g.drum(tank + Vector3.UP * 25, 9, 5, 5, DARK)
                g.drum(tank + Vector3.UP * 12, 10, 10, 3, LIGHT)
            _tube(g, Vector3(20, 27, 0), 36, 14, tint)
        Form.PLASMA:
            g.orb(Vector3(16, 30, 0), Vector3.ONE * 15, tint)
            for i in 4:
                var a := i * PI * 0.5
                _tube(g, Vector3(23, 30 + 13 * sin(a), 13 * cos(a)), 30, 6, LIGHT)
        Form.SEEKER, Form.SAW:
            var layers := 3 if form == Form.SEEKER else 1
            var radius := 14 if layers == 3 else 21
            for i in layers:
                var center := Vector3(17, 35 + i * 6, 0)
                g.drum(center, radius, radius, 4, tint)
                g.drum(center + Vector3.UP * 4, radius * 0.6, radius * 0.6, 2, DARK)
                if layers == 1:
                    for j in 12:
                        var a := TAU * j / 12
                        g.box(center + Vector3(22 * cos(a), 2, 22 * sin(a)), Vector3(11, 4, 6), LIGHT, -a + 0.47)
        Form.WINCH:
            g.drum(Vector3.UP * 36, 11, 11, 12, STEEL)
            for j in 3:
                g.drum(Vector3.UP * (36 + j * 4), 12, 12, 2, tint)
            _tube(g, Vector3(22, 27, 0), 38, 6, tint)
            for side in [-1, 1]:
                g.box(Vector3(34, 27, side * 7), Vector3(19, 6, 5), LIGHT, side * 0.7)
        Form.WARHEAD:
            for side in [-1, 1]:
                g.box(Vector3(17, 27, side * 11), Vector3(45, 6, 5), STEEL)
            _tube(g, Vector3(18, 32, 0), 36, 10, LIGHT)
            g.orb(Vector3(36, 32, 0), Vector3(12, 9, 9), tint)


static func _tube(g: Geometry, center: Vector3, length: float, width: float, color: Color) -> void:
    g.tube(center, length, width * 0.61, STEEL)
    var tip := center + Vector3.RIGHT * (length / 2)
    g.tube(tip - Vector3.RIGHT * 5, 8, width * 0.61 + 2.0, color)
    g.tube(tip, 3, width * 0.55, DARK)


# Keep the muzzle fixed. Side assemblies leave the central weapon readable.
static func reinforce(g: Geometry, form: Form, tint: Color, final_grade: bool) -> void:
    for side: int in [-1, 1]:
        var root := Vector3(-5, 28, side * 21)
        g.box(root, Vector3(19, 9, 15), DARK)
        match form:
            Form.MINIGUN, Form.BURST, Form.LASER, Form.TRIPLE:
                var length := 41 if form in [Form.MINIGUN, Form.LASER] else 26
                _tube(g, root + Vector3.RIGHT * 10, length, 8, tint)
                if final_grade:
                    g.box(root + Vector3(-5, 10, 0), Vector3(26, 13, 9), STEEL, side * 0.3)
                    g.box(root + Vector3(-5, 18, 0), Vector3(29, 4, 10), tint, side * 0.3)
            Form.SHARDS, Form.ZERO, Form.LIGHTNING, Form.FIELD:
                var height := 20 if form in [Form.ZERO, Form.FIELD] else 31
                g.band(root, Vector2.ONE * 7, Vector2.ONE * 3, height, tint, 6, true, Vector2(-9,side * 6))
                if final_grade:
                    g.orb(root + Vector3(-9, height, side * 6), Vector3.ONE * 7, LIGHT)
                    g.band(root, Vector2.ONE * 6, Vector2.ZERO, 22, LIGHT, 5, true, Vector2(18,side * 7))
            Form.SEEKER, Form.SAW, Form.WINCH, Form.GRAVITY:
                var radius := 13 if form in [Form.SAW, Form.GRAVITY] else 9
                g.drum(root, radius, radius, 6, STEEL)
                g.drum(root + Vector3.UP * 6, radius, radius, 4, tint)
                if final_grade:
                    for j in 3:
                        g.drum(root + Vector3.UP * (10 + 5*j), radius-j*2, radius-j*2, 4, LIGHT if j == 2 else tint)
            _:
                var height := 23 if form in [Form.NAPALM, Form.CLUSTER] else 16
                g.drum(root, 7, 7, height, tint, 8)
                g.drum(root + Vector3.UP * height, 8, 3, 5, DARK, 8)
                if final_grade:
                    _tube(g,root + Vector3(20, 6, 0),30,11,LIGHT)
                    g.orb(root + Vector3(34, 6, 0),Vector3(10,6,6),tint)
    if final_grade:
        g.box(Vector3(-20, 34, 0), Vector3(16, 16, 28), STEEL)
        g.drum(Vector3(-20, 42, 0), 11, 6, 10, tint, 6)
        g.drum(Vector3(-20, 52, 0), 5, 5, 3, LIGHT, 6)
