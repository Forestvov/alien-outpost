extends Control

const Events := preload("res://run/transmissions.gd")
const UI := preload("res://ui/palette.gd")
const Deck := preload("res://ui/flight_deck.gd")
signal decided(accept: bool)
var title: Label
var copy: Label
var benefit: Label
var cost: Label
var duration: Label
var accept: Button
var decline: Button
var index := 0


func _ready() -> void:
    size = Vector2(1280, 720)
    UI.label(self, Rect2(255, 139, 640, 35), "ВХОДЯЩИЙ СИГНАЛ   /   КАНАЛ 06", 17, UI.GOLD)
    UI.button(self, Rect2(892, 132, 135, 38), "Позже  [Esc]", UI.PAPER, hide)
    title = UI.label(self, Rect2(483, 192, 560, 50), "", 29, UI.PAPER)
    copy = UI.label(self, Rect2(484, 248, 515, 68), "", 18, Color("d9cce6"))
    benefit = UI.label(self, Rect2(484, 315, 515, 57), "", 18, UI.MINT)
    cost = UI.label(self, Rect2(484, 373, 515, 57), "", 18, Color("ff9caa"))
    for label: Label in [copy, benefit, cost]:
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    duration = UI.label(self, Rect2(257, 453, 756, 30), "", 16, UI.GOLD)
    decline = UI.button(self, Rect2(255, 502, 358, 56), "Отказаться   •   +5 лома", UI.PAPER, decided.emit.bind(false))
    accept = UI.button(self, Rect2(642, 502, 385, 56), "", UI.MINT, decided.emit.bind(true))
    Deck.button(accept, Deck.LIME)
    hide()


func open(id: int, available: bool, hp: int, credits: int) -> void:
    index = id
    title.text = tr(Events.TITLES[id])
    copy.text = tr(Events.LINES[id])
    benefit.text = "+   " + tr(Events.BENEFITS[id])
    cost.text = "−   " + tr(Events.COSTS[id])
    duration.text = tr("До конца волны") if id < Events.LABELS.size() else tr("Разовая сделка")
    duration.text += tr("     •     Корпус %d     •     Лом %d     •     Сигнал исчезнет при смене волны") % [hp, credits]
    accept.text = tr("Принять условия") if available else tr("Условия не выполнены")
    accept.disabled = not available
    queue_redraw()
    show()


func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, size), Color("100a21d8"))
    draw_style_box(UI.panel(UI.INK, Color("ba9ae6"), 24), Rect2(220, 110, 840, 492))
    var c := Vector2(353, 312)
    var tint: Color = [Color("ff7096"), Color("d19aff"), Color("6dcfff"), UI.MINT, UI.GOLD,
        Color("ff91ec"), Color("c2ff42")][index]
    draw_circle(c, 97, Color(tint, 0.1))
    for i in 12:
        var a := TAU * i / 12
        draw_arc(c, 96, a, a + 0.28, 12, tint, 2, true)
    draw_set_transform(c, -0.3)
    if index < Events.LABELS.size():
        draw_circle(Vector2.ZERO, 56, tint, true, -1, true)
        draw_circle(Vector2(8, 6), 49, Color("48366a"), true, -1, true)
        for i in 4:
            draw_arc(Vector2.ZERO, 38 - 6 * i, i, 4.7 + i, 32, tint, 4, true)
        draw_set_transform(c, -0.3, Vector2(1, 0.34))
        draw_arc(Vector2.ZERO, 80, -0.4, PI + 0.4, 48, UI.PAPER, 7, true)
    else:
        draw_rect(Rect2(-51, -38, 102, 83), tint)
        draw_rect(Rect2(-14, -38, 28, 83), Color("3e25476b"))
        draw_rect(Rect2(-58, -51, 116, 22), UI.GOLD)
        for side in [-1, 1]:
            var eye := Vector2(side * 20, -9)
            draw_circle(eye, 23, UI.INK, true, -1, true)
            draw_circle(eye, 19, Deck.CREAM, true, -1, true)
            draw_circle(eye + Vector2(7, 1), 9, UI.INK, true, -1, true)
    draw_set_transform(Vector2.ZERO)
