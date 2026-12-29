extends RefCounted

const Geometry := preload("res://visuals/facets.gd")
const Kind := preload("res://data/enemies/spec.gd").Kind
const Models := preload("res://visuals/models.gd")
const INK := Color("20132e")
const BONE := Color("fff3cc")
const TONGUE := Color("ff4481")
const GOLD := Color("ffbf30")
const MINT := Color("92ffde")

var g := Geometry.new()
var skin: Color


func build(kind: Kind, variant: int = 0) -> ArrayMesh:
    skin = Models.SKIN[kind]
    if variant > 0:
        skin = Color("aeed46") if variant == 1 else Color("598ffe")
    var width := 13.0 if kind == Kind.RUNNER else 19.0
    var shell := kind in [Kind.SHELL, Kind.BOSS]
    if shell:
        width = 21.0
        g.orb(Vector3(0, 23, -5), Vector3(25, 21, 21), Color("7a478d"), 14)
    g.orb(Vector3(0, 17, 0), Vector3(width, 17, 16), skin, 14)
    for side: int in [-1, 1]:
        g.orb(Vector3(side * width * 0.6, 5, 6), Vector3(8, 5, 10), skin.darkened(0.18), 9)
        var hand := Vector3(side * width, 15, 5)
        g.orb(hand, Vector3(5, 9, 6), skin, 8)
        if shell:
            g.orb(hand + Vector3.UP * 8, Vector3(8, 10, 9), Color("a059cb"), 9)
            _horn(Vector3(side * 20, 29, 1), Vector2(side * 10, -5), 14, BONE)
        elif kind == Kind.RUNNER:
            _horn(Vector3(side * 7, 26, -3), Vector2(side * 10, -12), 20, skin)
        elif kind == Kind.BLINK:
            _horn(hand - Vector3.UP * 7, Vector2(side * 15, -9), 34, MINT)
            g.orb(hand + Vector3(side * 12, 9, -5), Vector3(5, 9, 5), skin)
    if kind == Kind.BROOD:
        for i in 7:
            var a := i * TAU / 7
            var bud := Vector3(21*cos(a), 10, 17*sin(a))
            g.orb(bud, Vector3(9, 10, 9), Color("ef7ce1"), 8)
            _eye(bud + Vector3(0, 6, 4), 4, 0.3)
    if kind == Kind.SPITTER:
        g.orb(Vector3(0, 16, 23), Vector3(12, 10, 15), skin)
        g.orb(Vector3(0, 19, 34), Vector3(9, 8, 6), INK)
        g.orb(Vector3(0, 20, 37), Vector3(6, 5, 6), Color("bcff5b"))
        g.orb(Vector3(3, 14, 39), Vector3(2, 6, 2), Color("bcff5b"))
    else:
        _mouth(kind)
    if kind in [Kind.CRAWLER, Kind.RUNNER]:
        _eye(Vector3(0, 31, 8), 13, 0.2)
        if kind == Kind.CRAWLER:
            for i in 3:
                g.orb(Vector3(-16 + i * 2, 18 + i * 3, 10), Vector3.ONE * (2 + i * 0.5), Color("65af40"), 7)
            g.band(Vector3(-7, 27, -2), Vector2.ONE * 3, Vector2.ONE * 2, 15, skin, 7, true, Vector2(-9, 0))
            g.orb(Vector3(-16, 42, -2), Vector3.ONE * 4, Color("f5ff69"))
    else:
        _eye(Vector3(-9, 32, 9), 11.6, 0.24, kind == Kind.BOSS and variant == 0)
        _eye(Vector3(10, 30, 11), 9.5, -0.07)
    if kind == Kind.MEDIC:
        # A stitched dressing identifies the healer.
        g.box(Vector3(0, 44, -3), Vector3(34, 9, 16), BONE)
        for i in 3:
            g.box(Vector3(-7 + 7 * i, 45, 0), Vector3(3, 10, 15), Color("257d77"), 0.26)
    elif kind == Kind.BOSS:
        match variant:
            1:
                for i in 5:
                    var x := (i - 2) * 11
                    var sac := Vector3(x, 41 - absf(x) * 0.35, -7)
                    g.orb(sac, Vector3(9, 14, 11), Color("4cb44b"), 12)
                    _eye(sac + Vector3(0, 10, 6), 7.5, 0.12)
                for side: int in [-1, 1]:
                    g.orb(Vector3(side * 28, 12, 12), Vector3(10, 9, 11), GOLD)
            2:
                g.drum(Vector3.UP * 38, 27, 21, 12, INK, 18)
                g.drum(Vector3.UP * 41, 28, 27, 4, MINT, 18)
                g.orb(Vector3.UP * 48, Vector3(20, 14, 20), Color("47c3ee"), 16)
                _eye(Vector3(0, 55, 13), 13, -0.1)
                for side: int in [-1, 1]:
                    var ear := Vector3(26 * side, 26, 0)
                    g.drum(ear, 6, 2, 33, INK)
                    g.orb(ear + Vector3.UP * 33, Vector3.ONE * 6, TONGUE)
            _:
                _director()
    return g.finish()


func _mouth(kind: Kind) -> void:
    var jaw := Vector3(0, 14, 15)
    g.orb(jaw, Vector3(12, 8, 4), INK, 12)
    g.orb(jaw + Vector3(2, -2, 4), Vector3(7, 3.5, 2.5), TONGUE)
    if kind in [Kind.RUNNER, Kind.CRAWLER]:
        g.orb(jaw + Vector3(6, -4, 6), Vector3(4, 5, 4), TONGUE)
    for i in (4 if kind == Kind.SHELL else 2):
        var tooth := jaw + Vector3(-7 + 5 * i, 6, 4)
        g.band(tooth, Vector2(2.6, 2), Vector2(1.3, 1.3), -5 - (i % 2) * 2, BONE, 6)


func _eye(p: Vector3, r: float, glance: float, monocle: bool = false) -> void:
    if monocle:
        g.orb(p - Vector3(0, 2, 3), Vector3.ONE * (r + 2.3), GOLD, 15)
    g.orb(p, Vector3.ONE * r, INK, 14)
    g.orb(p + Vector3(0, 0.16, 0.25) * r, Vector3.ONE * r * 0.91, BONE, 14)
    var pupil := p + Vector3(glance, 0.63, 1.0) * r
    g.orb(pupil, Vector3.ONE * r * 0.38, INK, 10)
    if r > 6:
        g.orb(pupil + Vector3(-0.15, 0.24, 0.24) * r, Vector3.ONE * r * 0.13, Color.WHITE, 7)


func _horn(p: Vector3, lean: Vector2, height: float, color: Color) -> void:
    g.band(p, Vector2(7, 9), Vector2.ZERO, height, color, 9, true, lean)


func _director() -> void:
    g.drum(Vector3(0, 43, -4), 25, 25, 4, INK, 22)
    g.drum(Vector3(0, 47, -4), 15, 18, 19, Color("392453"), 20)
    g.drum(Vector3(0, 48, -4), 16, 17, 6, GOLD, 20)
    g.orb(Vector3(3, 52, 12), Vector3(5, 5, 3), TONGUE)
    for side: int in [-1, 1]:
        g.orb(Vector3(7 * side, 21, 22), Vector3(9, 4, 4), INK, 12)
        g.orb(Vector3(16 * side, 23, 21), Vector3(3, 4, 3), INK, 9)
