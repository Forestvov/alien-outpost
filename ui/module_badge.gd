extends Control

const UI := preload("res://ui/palette.gd")
const Modules := preload("res://run/modules.gd")
# Hand-drawn stroke coordinates in the same order as the stable module IDs.
const GLYPHS := [
    "173553 184554", "413143536363554535233141 535162", "13435573 3175 7135 2456", "5114442763354575",
    "234152637463524123 5366", "116533116174", "155526414352614563554515", "214163655741231521 2363 4147",
    "313324253537575554655351", "1444 3461 3467 3474", "2442664624 1444 4147", "16225366 24634227",
    "166411 617367", "1242536676 7261432616 2252 2656", "136312 3353543676 4147", "1131537311 443664 6446",
    "144176 246464 3516", "14412365673614 4147", "2262662622 4174 1741", "134771 4177 143471",
    "176441 215161 716153", "1133611535531737", "262345415474554626", "126234527262 1464 1666",
    "2143624621 4347", "14744114 3575", "1241716557462412 244556", "17676654721317 3435",
    "1262662612 4147 2464", "147453 7452 672721 2745"
]
var level: Label
var title: Label
var detail: Label
var hint: Label
var foot: Label
var index := 0
var tint: Color


func _ready() -> void:
    mouse_filter = MOUSE_FILTER_IGNORE
    level = UI.label(self, Rect2(8, 11, 340, 26), "", 16, UI.PAPER)
    title = UI.label(self, Rect2(7, 138, 342, 34), "", 21, UI.PAPER)
    detail = UI.label(self, Rect2(22, 177, 312, 81), "", 16, UI.PAPER)
    detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint = UI.label(self, Rect2(8, 261, 340, 30), "", 15, UI.MINT)
    foot = UI.label(self, Rect2(8, 298, 340, 34), "УСТАНОВИТЬ   +", 16, UI.PAPER)
    for label: Label in [level, title, detail, hint, foot]:
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        label.mouse_filter = MOUSE_FILTER_IGNORE


func present(id: int) -> void:
    index = id
    var rarity: int = Modules.RARITY[id]
    tint = Modules.TINTS[rarity]
    level.text = tr(Modules.LEVELS[rarity]).to_upper()
    title.text = tr(Modules.TITLES[id])
    detail.text = tr(Modules.TEXT[id])
    hint.text = tr(Modules.HINTS[id])
    for label: Label in [level, foot]:
        label.add_theme_color_override("font_color", tint)
    queue_redraw()


func _draw() -> void:
    var origin := Vector2(178, 87)
    for i in 12:
        var axis := Vector2.from_angle(i * TAU / 12)
        draw_line(origin + axis * 42, origin + axis * (67 if i % 2 else 55), Color(tint, 0.24), 3, true)
    draw_circle(origin, 44, UI.INK, true, -1, true)
    draw_arc(origin, 44, 0, TAU, 48, tint, 2.5, true)
    match Modules.IDS[index]:
        "orbit":
            draw_set_transform(origin, -0.65)
            draw_line(Vector2(-28, 0), Vector2(28, 0), UI.PAPER, 4)
            for x: int in [-29, 11]:
                draw_rect(Rect2(x, -10, 18, 20), Color("4994bf"))
                draw_rect(Rect2(x, -10, 18, 20), tint, false, 2)
                draw_line(Vector2(x + 9, -10), Vector2(x + 9, 10), tint, 2)
            draw_rect(Rect2(-8, -16, 16, 29), tint)
            draw_arc(Vector2(0, 12), 14, 0, PI, 22, UI.PAPER, 5, true)
            draw_circle(Vector2(0, 18), 4, Color("ff636b"))
        "genes":
            draw_set_transform(origin, 0.45)
            for i in range(-3, 4):
                var y := i * 9
                var x := 16 * cos(y * 0.14)
                draw_line(Vector2(-x, y), Vector2(x, y), UI.PAPER, 3, true)
            for side: int in [-1, 1]:
                var chain := PackedVector2Array()
                for y in range(-29, 30):
                    chain.append(Vector2(side * 16 * cos(y * 0.14), y))
                draw_polyline(chain, tint if side > 0 else UI.MINT, 5, true)
        "smelter", "ember":
            draw_set_transform(origin)
            draw_colored_polygon(PackedVector2Array([Vector2(-19, 12), Vector2(-14, -12),
                Vector2(-7, -3), Vector2(2, -33), Vector2(21, 6), Vector2(14, 23), Vector2(-7, 26)]), Color("ff7653"))
            draw_colored_polygon(PackedVector2Array([Vector2(-9, 16), Vector2(2,-7), Vector2(10,17), Vector2(2,26)]), UI.GOLD)
        _:
            _stroke(origin)
    draw_set_transform(Vector2.ZERO)
    draw_line(Vector2(24, 295), Vector2(332, 295), Color(tint, 0.35), 1.5)


func _stroke(origin: Vector2) -> void:
    for stroke: String in GLYPHS[index].split(" "):
        var points := PackedVector2Array()
        for i in range(0, stroke.length(), 2):
            var p := Vector2(int(stroke[i]), int(stroke[i + 1])) - Vector2(4, 4)
            points.append(origin + p * 8)
        draw_polyline(points, tint, 6, true)
        draw_circle(points[0], 4, UI.PAPER, true, -1, true)
