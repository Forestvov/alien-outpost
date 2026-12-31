extends RefCounted

const Geometry := preload("res://visuals/facets.gd")
const INK := Color("261935")
const BONE := Color("fff1c8")
const PAINT := Color("ff6245")
const BAND := Color("ffb52e")
const STEEL := Color("817c9c")
const LIGHT := Color("73fff0")

# A stranded heavy parcel carrier. Its long axis points along local +X.
static func build(rank: int = 0, plating: int = 0, field: bool = false, drones: bool = false) -> ArrayMesh:
    var g := Geometry.new()
    g.disk(Vector3(0, -0.5, 0), Vector2(114, 94), Color("623759"), 28)
    g.disk(Vector3(0, 0, 0), Vector2(98, 79), Color("402742"), 28)
    for side: int in [-1, 1]:
        _engine(g, side)
    g.orb(Vector3(5, 23, 0), Vector3(92, 33, 48), INK, 24)
    g.orb(Vector3(6, 30, 0), Vector3(93, 34, 48), PAINT, 24)
    g.orb(Vector3(9, 36, 0), Vector3(91, 29, 48), BONE, 24)
    # A wraparound pressure seal holds the big domed windscreen.
    g.orb(Vector3(51, 48, 0), Vector3(44, 27, 38), INK, 24)
    g.orb(Vector3(51, 52, 0), Vector3(41, 26, 35), Color("1e6688"), 24)
    g.orb(Vector3(51, 59, -1), Vector3(39, 21, 33), Color("32dfdc"), 24)
    g.orb(Vector3(45, 76, 8), Vector3(16, 5, 11), Color("baffee"), 16)
    g.orb(Vector3(64, 75, 4), Vector3(5, 4, 6), Color("effffc"), 12)
    # One smashed headlamp and a cluster of side windows.
    g.orb(Vector3(97, 30, 0), Vector3(8, 12, 16), INK, 14)
    g.orb(Vector3(101, 31, 0), Vector3(6, 9, 12), BAND, 14)
    for i in 3:
        var p := Vector3(21 + i * 14, 37, 46 - i * 2.8)
        g.orb(p, Vector3(7, 8, 4), INK, 12)
        g.orb(p + Vector3(1, 1, 2), Vector3(4, 5, 3), LIGHT, 10)
    # Copper fuel feed, inspection hatch and a mismatched emergency patch.
    for side: int in [-1,1]:
        g.tube(Vector3(-31,49,side*46),44,3.8,INK)
        g.tube(Vector3(-31,50,side*46),39,2.7,BAND)
        for i in 3:
            g.tube(Vector3(-48+i*17,50,side*46),3,4,STEEL)
        g.box(Vector3(-15,59,side*22),Vector3(27,4,15),INK)
        for i in 4:
            g.box(Vector3(-24+i*6,62,side*22),Vector3(3,3,12),STEEL)
    g.box(Vector3(61,44,33),Vector3(13,11,4),PAINT,-0.23)
    for i in [-1,1]:
        g.orb(Vector3(61+i*4,45,36),Vector3.ONE*1.6,BONE,6)
    # Clipped tail and emergency beacon.
    g.band(Vector3(-48, 47, 0), Vector2(29, 7), Vector2(13, 5), 43, PAINT, 12, true, Vector2(-23, 0))
    g.band(Vector3(-71, 90, 0), Vector2(14, 5), Vector2(12, 4), 7, BAND, 12, true, Vector2(-3, 0))
    g.box(Vector3(-62, 70, 6), Vector3(16, 6, 3), BONE)
    g.drum(Vector3(-42, 48, 19), 3, 2, 39, INK)
    g.orb(Vector3(-42, 88, 19), Vector3.ONE * 7, Color("ff3860"))
    g.orb(Vector3(-42, 92, 23), Vector3.ONE * 2.8, BONE)
    g.drum(Vector3(-5, 56, 0), 23, 21, 10, STEEL, 18)
    g.drum(Vector3(-5, 66, 0), 21, 21, 4, INK, 18)
    g.drum(Vector3(-5, 70, 0), 19, 17, 3, LIGHT, 18)
    for i in 10:
        var a := (i - 4.5) * 0.26
        var rock := Vector3(93 + 16 * cos(a) + 4 * sin(i * 5), 0, 58 * sin(a))
        var size := 6 + (i * 13) % 10
        g.drum(rock, size, size * 0.58, size * 0.87, Color("91597f"), 7)
    for side: int in [-1,1]:
        _refit(g,side,rank,plating,field,drones)
    return g.finish()


static func _refit(g: Geometry, side: int, rank: int, plating: int, field: bool, drones: bool) -> void:
    var engine := Vector3(-30,46,side*60)
    var gold := Color("ffcb41")
    for i in plating:
        var anchor := Vector3(21-i*17,41,side*73)
        g.box(anchor,Vector3(14,15,14),INK,0.12*side)
        g.box(anchor+Vector3.UP*4,Vector3(11,13,13),BONE,0.12*side)
        g.box(anchor+Vector3.UP*11,Vector3(8,2,9),PAINT)
    if field:
        g.drum(engine,12,10,8,INK)
        g.drum(engine+Vector3.UP*8,9,10,6,LIGHT)
        g.orb(engine+Vector3.UP*15,Vector3(8,6,8),Color("5188ed"))
    if drones:
        g.box(Vector3(29,31,side*74),Vector3(44,13,22),INK)
        for i in 3:
            g.tube(Vector3(18+10*i,38,side*75),9,5,LIGHT)
    if rank >= 1:
        g.drum(Vector3(-80,40,side*53),14,11,15,INK)
        g.drum(Vector3(-80,55,side*53),12,11,6,gold)
        g.drum(Vector3(-80,61,side*53),8,8,4,STEEL)
    if rank >= 2:
        var rail := Vector3(18,39,side*87)
        g.tube(rail,64,9,INK)
        g.tube(rail+Vector3.RIGHT*20,42,7,gold)
        g.tube(rail+Vector3.RIGHT*41,10,5,LIGHT)
    if rank >= 3:
        for i in 3:
            var pod := Vector3(-60+i*13,57,side*38)
            g.drum(pod,9,8,7,INK)
            g.orb(pod+Vector3.UP*9,Vector3(7,11,7),Color("b5ff48"))
    if rank >= 4:
        var wing := Vector3(-58,32,side*89)
        g.box(wing,Vector3(44,13,35),INK,0.5*side)
        g.box(wing+Vector3.UP*6,Vector3(38,8,33),gold,0.5*side)
        g.tube(wing+Vector3(-6,4,side*17),50,10,INK)
        g.tube(wing+Vector3(-31,4,side*17),9,8,LIGHT)
    if rank >= 5:
        var fin := Vector3(-75,47,side*85)
        g.band(fin,Vector2(12,9),Vector2(5,4),53,INK,7,true,Vector2(-20,side*8))
        g.band(fin+Vector3(3,5,side*3),Vector2(10,8),Vector2(4,4),46,gold,7,true,Vector2(-20,side*8))
        g.orb(fin+Vector3(-20,54,side*8),Vector3.ONE*7,LIGHT)


static func _engine(g: Geometry, side: int) -> void:
    var p := Vector3(-32, 23, side * 59)
    g.box(p + Vector3(1, -6, 0), Vector3(49, 9, 85), PAINT, -0.52 * side)
    g.orb(p + Vector3(-15, 2, side * 34), Vector3(26, 8, 8), BAND)
    g.orb(p, Vector3(59, 23, 23), INK, 18)
    g.orb(p + Vector3(1, 5, 0), Vector3(57, 21, 23), PAINT, 18)
    g.orb(p + Vector3(27, 5, 0), Vector3(34, 20, 21), BONE, 18)
    g.tube(p + Vector3.LEFT * 56, 23, 18, INK)
    g.tube(p + Vector3.LEFT * 65, 6, 20, STEEL)
    g.tube(p + Vector3.LEFT * 69, 3, 14, INK)
    g.tube(p + Vector3.LEFT * 71, 2, 10, LIGHT)
    for i in 3:
        g.box(p + Vector3(-23 + i * 7, 24, 0), Vector3(3.5, 4, 15), INK, 0.24)
    for i in 2:
        g.orb(p + Vector3(1 + i * 9, 9, side * 21), Vector3(3, 5, 3), BAND)


static func exhaust() -> ArrayMesh:
    var g := Geometry.new()
    g.orb(Vector3.ZERO, Vector3(11, 9, 8), Color("a289a9"))
    g.orb(Vector3(6, 5, 0), Vector3(7, 6, 7), Color("d2acbc"))
    return g.finish()
