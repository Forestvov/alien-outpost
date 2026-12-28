extends RefCounted

const Variants := preload("res://visuals/evolution_models.gd")
const Geometry := preload("res://visuals/facets.gd")
const SKIN := [Color("b1fd43"), Color("ff5da8"), Color("ffaa37"), Color("f45372"), Color("40f4ad"), Color("b678fa"), Color("f4dd35"), Color("44aef6")]
const DARK := Color("1b1933")
const METAL := Color("656790")
const WHITE := Color("dae7fb")
const ORANGE := Color("ff7339")
const GLASS := Color("39efff")


static func wreck() -> ArrayMesh:
    var g := Geometry.new()
    g.disk(Vector3(0, 0.6, 0), Vector2(119, 88), Color("171327"), 18)
    for side in [-1, 1]:
        # Swept wings with raised tips and exposed engine pods.
        var root := Vector3(6, 11, side * 23)
        g.box(root + Vector3(-23, 0, side * 40), Vector3(50, 9, 88), WHITE, -side * 0.55)
        g.box(Vector3(-33, 17, side * 81), Vector3(48, 4, 17), ORANGE, -side * 0.55)
        g.box(Vector3(-44, 21, side * 93), Vector3(41, 12, 6), METAL, -side * 0.55)
        g.box(Vector3(-27, 24, side * 42), Vector3(91, 24, 28), METAL)
        g.box(Vector3(-23, 35, side * 42), Vector3(72, 10, 29), WHITE)
        g.box(Vector3(-37, 41, side * 42), Vector3(14, 3, 29), ORANGE)
        g.box(Vector3(-71, 23, side * 42), Vector3(23, 25, 30), DARK)
        g.box(Vector3(-83, 23, side * 42), Vector3(4, 15, 21), GLASS)
        for i in 4:
            g.box(Vector3(-12 + i * 6, 41, side * 42), Vector3(3, 3, 17), DARK)
        g.box(Vector3(-60, 49, side * 34), Vector3(20, 32, 6), ORANGE, side * 0.35)
        g.box(Vector3(-60, 65, side * 34), Vector3(21, 4, 7), WHITE, side * 0.35)
    g.box(Vector3(-17, 26, 0), Vector3(105, 50, 64), DARK)
    g.box(Vector3(-13, 31, 0), Vector3(110, 39, 61), WHITE)
    g.box(Vector3(-37, 35, 0), Vector3(20, 38, 64), ORANGE)
    g.band(Vector3(42, 4, 0), Vector2(60, 37), Vector2(33, 27), 41, WHITE, 10, true, Vector2(-13, 0))
    g.orb(Vector3(43, 42, 0), Vector3(38, 22, 27), DARK)
    g.orb(Vector3(45, 45, 0), Vector3(34, 20, 25), GLASS)
    g.orb(Vector3(48, 61, 4), Vector3(19, 5, 11), Color("dffffa"))
    g.box(Vector3(6, 33, 32), Vector3(30, 8, 3), DARK)
    for i in 3:
        g.box(Vector3(-2 + i * 8, 33, 34), Vector3(5, 4, 2), GLASS)
    for i in 6:
        g.box(Vector3(-46 + i * 7, 51, -14), Vector3(4, 1.2, 13), METAL)
    for side in [-1, 1]:
        g.box(Vector3(-17, 41, side * 50), Vector3(65, 1, 2), DARK)
        for j in 4:
            g.box(Vector3(-53 + j * 7, 42, side * 43), Vector3(3, 1, 9), DARK, 0.4)
    g.box(Vector3(-63, 53, -7), Vector3(3, 52, 3), DARK)
    g.orb(Vector3(-63, 80, -7), Vector3.ONE * 5, Color("ff407a"))
    g.drum(Vector3(-6, 50, 0), 23, 19, 10, METAL)
    g.drum(Vector3(-6, 60, 0), 18, 18, 3, GLASS)
    for i in 8:
        g.box(Vector3(81 + i * 5, 6, -21 + (i % 3) * 21), Vector3(15, 13, 16), Color("574164"), i * 0.73)
    return g.finish()


static func alien(kind: int) -> ArrayMesh:
    var g := Geometry.new()
    var skin: Color = SKIN[kind]
    var body := Vector3(18, 16, 15) if kind != 1 else Vector3(12, 16, 10)
    g.orb(Vector3(0, 18, 0), body, skin)
    for side in [-1, 1]:
        g.orb(Vector3(side * 10, 5, 4), Vector3(7, 5, 8), skin.darkened(0.25), 6)
        g.orb(Vector3(side * body.x, 16, 4), Vector3(5, 9, 6), skin, 7)
        if kind == 2 or kind == 3:
            g.orb(Vector3(side * 15, 25, -2), Vector3(11, 12, 16), Color("9753c7"), 7)
            g.band(Vector3(side * 14, 30, -1), Vector2.ONE * 7, Vector2.ZERO, 15, WHITE, 6, true, Vector2(side * 10, 0))
        elif kind == 1:
            g.band(Vector3(side * 6, 29, 0), Vector2.ONE * 5, Vector2.ZERO, 21, skin, 6, true, Vector2(side * 7, -9))
    g.orb(Vector3(0, 15, body.z - 1), Vector3(9, 5, 4), DARK)
    g.box(Vector3(3, 17, body.z + 3), Vector3(4, 5, 2), WHITE)
    var eyes := 1 if kind in [0, 1] else 2
    for i in eyes:
        var eye := Vector3(0 if eyes == 1 else i * 16 - 8, 33, 7)
        g.orb(eye, Vector3.ONE * 12, DARK)
        g.orb(eye + Vector3(0, 3, 5), Vector3.ONE * 10.5, Color("fffad8"))
        g.orb(eye + Vector3(1, 7, 13), Vector3.ONE * 5.2, DARK, 8)
        g.orb(eye + Vector3(-1, 10, 16), Vector3.ONE * 2.2, WHITE, 6)
    if kind == 4:
        g.box(Vector3(0, 44, -3), Vector3(34, 9, 17), WHITE)
        g.box(Vector3(0, 50, 0), Vector3(13, 3, 5), Color("ff394e"))
        g.box(Vector3(0, 50, 0), Vector3(5, 3, 13), Color("ff394e"))
    elif kind == 5:
        for i in 6:
            var angle := i * TAU / 6
            g.orb(Vector3(21*cos(angle), 13, 17*sin(angle)), Vector3(9, 12, 9), Color("ea7bee"), 7)
    elif kind == 6:
        g.orb(Vector3(0, 17, 24), Vector3(10, 9, 14), skin)
        g.orb(Vector3(0, 19, 34), Vector3(8, 7, 6), DARK)
        g.orb(Vector3(1, 19, 37), Vector3(5, 5, 6), Color("bcff5b"))
    elif kind == 7:
        for side in [-1, 1]:
            g.band(Vector3(14*side, 8, 1), Vector2(6, 11), Vector2.ZERO, 34, GLASS, 6, true, Vector2(18*side, -8))
    if kind == 3:
        g.box(Vector3(0, 45, 0), Vector3(45, 6, 27), DARK)
        g.box(Vector3(0, 54, 0), Vector3(30, 18, 22), DARK)
        g.box(Vector3(0, 50, 0), Vector3(32, 5, 24), ORANGE)
    return g.finish()


static func gun(kind: int, level: int, base: bool = false, form: Variants.Form = Variants.Form.NONE) -> ArrayMesh:
    var g := Geometry.new()
    var tint: Color = [GLASS, Color("6cfeb4"), ORANGE, Color("79baff"), Color("c584ff"), GLASS, Color("ff5638"), Color("caff48"), Color("ff89b4")][kind + 1]
    if form != Variants.Form.NONE:
        tint = Variants.Evolution.COLORS[form]
        if not base:
            Variants.build(g, form, tint)
            return g.finish()
    if base:
        g.drum(Vector3.ZERO, 21, 16, 20, METAL, 8)
        for i in level:
            g.drum(Vector3.UP * (4 + 5 * i), 20 - i, 20 - i, 2.5, tint, 8)
        return g.finish()
    var h := 26 if kind >= 0 else 6
    g.box(Vector3(0, h, 0), Vector3(24, 16, 26), DARK)
    g.box(Vector3(-4, h + 8, 0), Vector3(20, 4, 22), tint)
    if kind == 3:
        for i in 4:
            g.drum(Vector3.UP * (36 + 5 * i), 14-i, 14-i, 2, tint, 10)
        g.orb(Vector3.UP * 58, Vector3.ONE * 7, WHITE)
    if kind == 4 or kind == 7:
        for side in [-1, 1]:
            g.box(Vector3(23, h + 3, side * 8), Vector3(47, 5, 4), tint)
        g.box(Vector3(-2, h + 15, 0), Vector3(24, 7, 8), METAL)
        g.box(Vector3(11, h + 15, 0), Vector3(2, 5, 6), tint)
    if kind == 5:
        for side in [-1, 1]:
            g.drum(Vector3(-12, h - 9, side * 14), 7, 7, 24, ORANGE, 9)
            g.drum(Vector3(-12, h + 3, side * 14), 8, 8, 4, DARK, 9)
    if kind == 6:
        g.drum(Vector3(19, h + 4, 0), 21, 21, 4, tint, 12)
        g.drum(Vector3(19, h + 9, 0), 11, 8, 4, DARK, 10)
    for i in (2 if kind == 0 else 1):
        var side := i * 14 - 7 if kind == 0 else 0
        var width := 15 if kind == 1 else 7
        g.box(Vector3(18, h, side), Vector3(33, width, width), METAL)
        g.box(Vector3(31, h, side), Vector3(9, width + 3, width + 3), tint)
        g.box(Vector3(36, h, side), Vector3(3, width, width), DARK)
    if kind == 2:
        for i in 3:
            g.drum(Vector3(-6 + i * 6, 34, 0), 3, 1, 12, GLASS, 6)
    return g.finish()
