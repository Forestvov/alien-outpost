extends RefCounted

const Geometry := preload("res://visuals/facets.gd")
const INK := Color("261935")
const BONE := Color("fff1c8")
const PAINT := Color("ff6245")
const BAND := Color("ffb52e")
const STEEL := Color("817c9c")
const LIGHT := Color("73fff0")

# A stranded heavy parcel carrier. Its long axis points along local +X.
static func build() -> ArrayMesh:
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
    return g.finish()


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
