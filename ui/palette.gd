extends RefCounted

const MINT := Color("78ffe1")
const GOLD := Color("ffcd75")
const INK := Color("241a35")
const PAPER := Color("fff3e5")


static func panel(fill: Color, edge: Color, radius: int = 9) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = fill
    box.border_color = edge
    box.set_border_width_all(1)
    box.set_corner_radius_all(radius)
    return box


static func button(parent: Control, rect: Rect2, title: String, tint: Color, action: Callable) -> Button:
    var item := Button.new()
    parent.add_child(item)
    item.position = rect.position
    item.size = rect.size
    item.text = TranslationServer.translate(title)
    item.focus_mode = Control.FOCUS_NONE
    item.add_theme_font_size_override("font_size", 16)
    item.pressed.connect(action)
    paint(item, tint, false)
    return item


static func paint(item: Button, tint: Color, selected: bool) -> void:
    item.add_theme_stylebox_override("normal", panel(tint if selected else INK.lerp(tint, 0.14), tint))
    item.add_theme_stylebox_override("hover", panel(tint.lightened(0.15), PAPER))
    item.add_theme_stylebox_override("pressed", panel(tint, PAPER))
    item.add_theme_stylebox_override("disabled", panel(Color("242138"), Color("494660")))
    item.add_theme_color_override("font_color", INK if selected else tint)
    item.add_theme_color_override("font_hover_color", INK)
    item.add_theme_color_override("font_pressed_color", INK)


static func label(parent: Control, rect: Rect2, text: String, font_size: int, color: Color) -> Label:
    var item := Label.new()
    parent.add_child(item)
    item.position = rect.position
    item.size = rect.size
    item.text = TranslationServer.translate(text)
    item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    item.add_theme_font_size_override("font_size", font_size)
    item.add_theme_color_override("font_color", color)
    return item
