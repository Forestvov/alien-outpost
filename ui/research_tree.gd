extends Control

const Research := preload("res://progression/research.gd")
const UI := preload("res://ui/palette.gd")
const TINT := [Color("ffab6d"), Color("5aeed3"), Color("ffdc61"), Color("c29aff"), Color("67c8ff"), Color("cdff62")]

var profile: Research
var nodes: Array[Button] = []
var chosen := 0
var wallet: Label
var heading: Label
var detail: Label
var action: Button
var resume: Button
var ended := false


func _ready() -> void:
    size = Vector2(1280, 720)
    UI.label(self, Rect2(36, 16, 500, 48), "БОРТОВЫЕ ИССЛЕДОВАНИЯ", 27, UI.PAPER)
    UI.label(self, Rect2(36, 62, 1100, 28), "Эффекты действуют со следующего забега. В каждой паре работает один режим. Смена изученного режима бесплатна.", 16, Color("c2bddf"))
    wallet = UI.label(self, Rect2(780, 16, 250, 48), "", 21, UI.GOLD)
    resume = UI.button(self, Rect2(1050, 18, 194, 44), "К бою   [Esc]", UI.MINT, hide)
    for branch in 6:
        var x := 34 + branch * 204
        var title := UI.label(self, Rect2(x, 135, 192, 34), Research.BRANCHES[branch], 18, TINT[branch])
        title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        var rects := [Rect2(x, 188, 192, 66), Rect2(x, 304, 92, 75),
                      Rect2(x + 100, 304, 92, 75), Rect2(x, 429, 192, 68)]
        for row in 4:
            var i := branch * 4 + row
            var b := UI.button(self, rects[row], "", TINT[branch], select.bind(i))
            b.add_theme_font_size_override("font_size", 14 if row in [1, 2] else 15)
            nodes.append(b)
    heading = UI.label(self, Rect2(56, 548, 850, 44), "", 22, UI.PAPER)
    detail = UI.label(self, Rect2(56, 593, 878, 78), "", 17, UI.PAPER)
    detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    action = UI.button(self, Rect2(967, 579, 242, 56), "", UI.MINT, _buy)
    hide()


func open(data: Research, game_over: bool) -> void:
    profile = data
    ended = game_over
    resume.text = "К итогам   [Esc]" if ended else "К бою   [Esc]"
    show()
    select(chosen)


func _buy() -> void:
    profile.buy(Research.IDS[chosen])
    select(chosen)


func select(index: int) -> void:
    chosen = index
    wallet.text = "Очки доступа   %d" % profile.points
    for i in nodes.size():
        var key: String = Research.IDS[i]
        var active := profile.active(key)
        var available := profile.available(key)
        var hint := "%d очк." % Research.COSTS[i % 4]
        if active:
            hint = "Активно"
        elif key in profile.known:
            hint = "Изучено"
        elif not available:
            hint = "Закрыто"
        var color: Color = TINT[i / 4] if available else Color("908aa9")
        nodes[i].text = "%s\n%s" % [Research.NAMES[i], hint]
        UI.paint(nodes[i], color, active)
    var id: String = Research.IDS[index]
    var cost: int = 0 if id in profile.known else Research.COSTS[index % 4]
    heading.text = Research.NAMES[index]
    heading.add_theme_color_override("font_color", TINT[index / 4])
    detail.text = Research.DETAILS[index]
    action.disabled = true
    if not profile.writable:
        action.text = "Сохранение недоступно"
    elif profile.active(id):
        action.text = "Выбрано"
    elif not profile.available(id):
        action.text = "Открой узел выше"
    elif cost > profile.points:
        action.text = "Не хватает очков"
    else:
        action.text = "Изучить за %d" % cost if cost > 0 else "Включить режим"
        action.disabled = false
    queue_redraw()


func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color("0d0b1bf9"))
    if not profile:
        return
    draw_line(Vector2(130, 113), Vector2(1150, 113), Color("666080"), 2)
    for branch in 6:
        var x := 130 + branch * 204
        var color: Color = TINT[branch]
        draw_circle(Vector2(x, 113), 6, color)
        draw_line(Vector2(x, 119), Vector2(x, 132), color, 2)
        for side in 2:
            var lead := x + (side * 2 - 1) * 50
            var wire := color if profile.active(Research.IDS[branch * 4 + side + 1]) else Color("514966")
            draw_polyline(PackedVector2Array([Vector2(x, 254), Vector2(x, 263), Vector2(lead, 286),
                Vector2(lead, 396), Vector2(x, 419), Vector2(x, 429)]), wire, 3, true)
    var marker := nodes[chosen].get_rect().grow(4)
    draw_rect(marker, UI.PAPER, false, 2)
    draw_style_box(UI.panel(Color("1d1932"), Color("494367")), Rect2(34, 535, 1212, 150))
