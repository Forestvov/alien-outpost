extends RefCounted

const Variants := preload("res://visuals/evolution_models.gd")
const Geometry := preload("res://visuals/facets.gd")
const SHIP_MOUNT := 77.0
const SHIP_BARREL := 6.0
const SKIN := [Color("b1fd43"), Color("ff5da8"), Color("ffaa37"), Color("f45372"), Color("40f4ad"), Color("b678fa"), Color("f4dd35"), Color("44aef6")]
const DARK := Color("281831")
const METAL := Color("8986a9")
const WHITE := Color("dae7fb")
const ORANGE := Color("ff7339")
const GLASS := Color("39efff")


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
    var h := 26.0 if kind >= 0 else SHIP_BARREL
    g.orb(Vector3(0, h, 0), Vector3(17, 12, 15), DARK, 14)
    g.orb(Vector3(-4, h + 6, 0), Vector3(13, 9, 14), tint, 14)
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
        g.tube(Vector3(18, h, side), 33, width * 0.65, METAL)
        g.tube(Vector3(30, h, side), 10, width * 0.65 + 2.5, tint)
        g.tube(Vector3(36, h, side), 3, width * 0.65, DARK)
    if kind == 2:
        for i in 3:
            g.drum(Vector3(-6 + i * 6, 34, 0), 3, 1, 12, GLASS, 6)
    return g.finish()
