extends RefCounted

const UI := preload("res://ui/palette.gd")
const INK := Color("20152f")
const LIME := Color("ccff60")
const CREAM := Color("fff3d4")
const CORAL := Color("ff7595")
enum Symbol { FLASK, CHIP, LINK, BAIT }


static func panel() -> StyleBoxFlat:
    var box := UI.panel(Color("2c1f40"), INK, 15)
    box.set_border_width_all(3)
    box.content_margin_left = 15
    box.content_margin_right = 10
    box.content_margin_top = 3
    box.content_margin_bottom = 3
    box.shadow_color = Color("1e102fa0")
    box.shadow_offset = Vector2(0, 3)
    box.shadow_size = 1
    return box


static func button(item: Button, color: Color, framed: bool = true) -> void:
    var normal := UI.panel(color, INK, 12)
    normal.set_border_width_all(2)
    if framed:
        normal.shadow_color = INK
        normal.shadow_offset = Vector2(0, 2)
        normal.shadow_size = 1
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = color.lightened(0.5)
    var down := UI.panel(color.darkened(0.14), INK, 12)
    down.set_border_width_all(2)
    item.add_theme_stylebox_override("normal", normal)
    item.add_theme_stylebox_override("hover", hover)
    item.add_theme_stylebox_override("pressed", down)
    item.add_theme_stylebox_override("disabled", UI.panel(Color("4c395d"), INK, 12))
    item.add_theme_color_override("font_disabled_color", Color("d8c5da"))
    for state: String in ["font_color", "font_hover_color", "font_pressed_color"]:
        item.add_theme_color_override(state, INK)


static func shortcut(item: Button, color: Color, symbol: Symbol) -> void:
    button(item, color)
    item.add_theme_font_size_override("font_size", 15)
    item.alignment = HORIZONTAL_ALIGNMENT_RIGHT
    for name: String in ["normal", "hover", "pressed", "disabled"]:
        var box := item.get_theme_stylebox(name) as StyleBoxFlat
        box.content_margin_right = 12.0
    item.draw.connect(_symbol.bind(item, symbol))


static func _symbol(item: Button, symbol: Symbol) -> void:
    item.draw_set_transform(Vector2(21, item.size.y*0.5), -0.22)
    if symbol == Symbol.FLASK and item.has_meta("species_chart"):
        for side: int in [-1,1]:
            item.draw_line(Vector2(0,-2), Vector2(side*8,-10),INK,2.4,true)
            item.draw_circle(Vector2(side*8,-10),2.5,INK)
        item.draw_circle(Vector2.ZERO,10,INK)
        item.draw_circle(Vector2.ZERO,7,LIME)
        item.draw_circle(Vector2(2,-1),5,CREAM)
        item.draw_circle(Vector2(3,-2),3,INK)
        item.draw_set_transform(Vector2.ZERO)
        return
    match symbol:
        Symbol.FLASK:
            var neck := PackedVector2Array([Vector2(-3, -9), Vector2(-3, -2), Vector2(-10, 8),
                Vector2(10, 8), Vector2(3, -2), Vector2(3, -9), Vector2(-3, -9)])
            item.draw_colored_polygon(neck, CREAM)
            item.draw_colored_polygon(PackedVector2Array([Vector2(-5, 1), Vector2(5, 1),
                Vector2(9, 8), Vector2(-9, 8)]), Color("a3ed27"))
            item.draw_polyline(neck, INK, 2.2, true)
            item.draw_line(Vector2(-6, -9), Vector2(6, -9), INK, 3.0, true)
            item.draw_circle(Vector2(1, 4), 1.5, INK)
        Symbol.CHIP:
            for i in range(-1, 2):
                item.draw_line(Vector2(-11, i * 6), Vector2(11, i * 6), INK, 2.5, true)
                item.draw_line(Vector2(i * 6, -11), Vector2(i * 6, 11), INK, 2.5, true)
            item.draw_rect(Rect2(-8, -8, 16, 16), INK)
            item.draw_rect(Rect2(-5, -5, 10, 10), CREAM)
            item.draw_rect(Rect2(-3, -3, 6, 6), CORAL)
        Symbol.LINK:
            var nodes := PackedVector2Array([Vector2(-8, 5), Vector2(0, -8), Vector2(8, 5)])
            for j in 3:
                item.draw_line(nodes[j], nodes[(j + 1) % 3], INK, 2.5, true)
            for point in nodes:
                item.draw_circle(point, 5, INK, true, -1, true)
                item.draw_circle(point, 3, LIME, true, -1, true)
        Symbol.BAIT:
            item.draw_line(Vector2(2, 0), Vector2(9, -6), INK, 6, true)
            item.draw_circle(Vector2(10, -6), 4, INK, true, -1, true)
            item.draw_circle(Vector2(10, -6), 2, CREAM)
            item.draw_circle(Vector2(-2, 2), 10, INK, true, -1, true)
            item.draw_circle(Vector2(-2, 2), 7.5, CREAM, true, -1, true)
            item.draw_circle(Vector2(-4, 2), 4.5, Color("f03971"), true, -1, true)
            item.draw_circle(Vector2(-5, 1), 1.7, CREAM)
    item.draw_set_transform(Vector2.ZERO)


static func emblem(title: Control) -> void:
    # Winged parcel with a live specimen looking out of the box.
    title.draw_set_transform(Vector2(21, 20), -0.14)
    for side: int in [-1, 1]:
        for i in 3:
            title.draw_line(Vector2(6 * side, 5 * i - 4), Vector2((21 - 3 * i) * side, 6 * i - 9), UI.MINT, 3, true)
    title.draw_rect(Rect2(-11, -7, 22, 19), UI.GOLD)
    title.draw_rect(Rect2(-4, -7, 8, 19), Color("e78345"))
    for i in 2:
        var p := Vector2(-5 + 11 * i, -3 + 2 * i)
        title.draw_circle(p, 9 - i, INK, true, -1, true)
        title.draw_circle(p, 7 - i, CREAM, true, -1, true)
        title.draw_circle(p + Vector2(2, 0), 3, INK)
    title.draw_set_transform(Vector2.ZERO)
