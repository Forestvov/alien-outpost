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
    var tint: Color = [GLASS, Color("6cfeb4"), ORANGE, Color("79baff"), Color("c584ff"), GLASS, Color("ff5638"), Color("caff48"), Color("ff89b4"),Color("bb89ff"), Color("baff48"), Color("69faff"), Color("ffbe44"), Color("ff75aa"), Color("858cff")][kind + 1]
    if form != Variants.Form.NONE:
        tint = Variants.Evolution.COLORS[form]
        if not base and kind < 8:
            Variants.build(g, form, tint)
            if level >= 4:
                Variants.reinforce(g, form, tint, level == 5)
            return g.finish()
    if base:
        g.drum(Vector3.ZERO,26,23,5,DARK,12)
        g.drum(Vector3.ZERO, 21, 16, 20, METAL, 8)
        for i in 4:
            var a := PI*0.5*i+PI/4
            var foot := Vector3(22*cos(a),5,22*sin(a))
            g.box(foot,Vector3(12,9,10),DARK,-a)
            g.box(foot+Vector3.UP*5,Vector3(8,3,7),tint,-a)
        for i in level:
            g.drum(Vector3.UP * (4 + 5 * i), 20 - i, 20 - i, 2.5, tint, 8)
        return g.finish()
    var h := 26.0 if kind >= 0 else SHIP_BARREL
    g.orb(Vector3(0, h, 0), Vector3(17, 12, 15), DARK, 14)
    g.orb(Vector3(-4, h + 6, 0), Vector3(13, 9, 14), tint, 14)
    if kind >= 0 and level >= 2:
        for side: int in [-1, 1]:
            g.box(Vector3(-10, 30, side * 16), Vector3(22, 16, 8), METAL)
            g.box(Vector3(-10, 39, side * 16), Vector3(18, 4, 9), tint)
        g.tube(Vector3(-18, 29, 0), 10, 10, DARK)
        if level == 3:
            g.drum(Vector3(-14, 37, 0), 9, 6, 8, WHITE, 6)
    if kind >= 8:
        _advanced(g,kind,level,form,tint)
        return g.finish()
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


static func _advanced(g: Geometry, kind: int, grade: int, form: Variants.Form, tint: Color) -> void:
    var core := Vector3(5, 37, 0)
    match kind:
        8:
            g.orb(core,Vector3.ONE*12,Color("3f1555"))
            for i in 3:
                g.drum(core+Vector3.UP*(i*6-7),21-i*2,20-i*2,3,tint)
        9, 12:
            for side: int in [-1,1]:
                var cell := Vector3(-3,24,side*13)
                g.drum(cell,8,7,23,DARK)
                g.drum(cell+Vector3.UP*2,9,8,16,tint)
                if kind == 12:
                    g.orb(cell+Vector3.UP*21,Vector3(8,12,8),WHITE)
                    g.orb(cell+Vector3(5,21,0),Vector3.ONE*5,DARK)
        10:
            g.drum(core,9,22,10,WHITE)
            g.drum(core+Vector3.UP*10,22,18,4,tint)
            g.drum(core+Vector3.UP*14,3,1,13,DARK)
        11:
            for i in 3:
                var socket := core + Vector3(-6,4,i*13-13)
                g.tube(socket,21,7,DARK)
                g.tube(socket+Vector3.RIGHT*10,4,5,tint)
        13:
            for i in 4:
                g.box(core+Vector3.UP*i*4,Vector3(24,3,24),tint if i%2 else DARK,i*0.4)
            g.orb(core+Vector3.UP*20,Vector3.ONE*7,WHITE)
    var fork: bool = form != Variants.Form.NONE and form == Variants.Evolution.PAIRS[kind][1]
    for i in (2 if fork else 1):
        var tip := Vector3(24,29,14*i-7 if fork else 0)
        g.tube(tip,26,6,DARK)
        g.tube(tip+Vector3.RIGHT*9,8,7,tint)
    if form != Variants.Form.NONE:
        for side: int in [-1,1]:
            var fin := Vector3(-9,33,side*21)
            g.box(fin,Vector3(12,21 if fork else 11,6),tint,0.2*side)
            if grade >= 4:
                g.tube(fin+Vector3.UP*7,28,5,METAL)
            if grade >= 5:
                g.orb(fin+Vector3(15,7,0),Vector3.ONE*7,tint)
                g.drum(fin+Vector3.UP*12,4,1,15,WHITE)
