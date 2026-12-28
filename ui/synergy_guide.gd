extends Control

const UI := preload("res://ui/palette.gd")
const Synergies := preload("res://combat/synergies.gd")
const Tower := preload("res://combat/turret.gd")
const Reaction := Synergies.Reaction
const RECIPES := [
    "Огнемёт + охлаждение",
    "Охлаждение → катушка",
    "Чёрная дыра (мортира B) → вторая мортира",
    "Абсолютный ноль (криопушка B) → рельсотрон",
    "Напалм (огнемёт A) → катушка"
]
const DETAILS := [
    "Совмести горение и холод в любом порядке. Взрыв наносит 4 урона в радиусе 86.",
    "Разряд наносит 3 урона охлаждённой цели и ещё трём ближайшим врагам.",
    "Вторая мортира схлопывает воронку и наносит 7 урона в радиусе 130.",
    "Пробей замороженную цель. Она получит 6 урона, до четырёх соседей — по 5.",
    "Ударь током врага в луже напалма. Лужа взорвётся на 6 урона в радиусе 110."
]
var overview: Label
var statuses: Array[Label] = []
var scores: Array[Label] = []
var rows: Array[Panel] = []
var back: Button


func _ready() -> void:
    size = Vector2(1280, 720)
    UI.label(self, Rect2(54, 25, 452, 44), "СИНЕРГИИ ОРУЖИЯ", 29, UI.PAPER)
    overview = UI.label(self, Rect2(490, 26, 550, 44), "", 19, UI.GOLD)
    overview.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    back = UI.button(self, Rect2(1062, 26, 164, 44), "Назад   [Esc]", UI.MINT, hide)
    UI.label(self, Rect2(54, 78, 1180, 28), "Слева показаны пары с наибольшим перекрытием зон огня. Размещай башни так, чтобы они били по одной группе.", 17, UI.PAPER)
    for i in Synergies.NAMES.size():
        var row := Panel.new()
        add_child(row)
        row.position = Vector2(54, 124 + i * 102)
        row.size = Vector2(1172, 94)
        rows.append(row)
        var tint: Color = Synergies.COLORS[i]
        UI.label(row, Rect2(84, 9, 241, 36), Synergies.NAMES[i], 21, tint)
        statuses.append(UI.label(row, Rect2(84, 47, 241, 30), "", 16, UI.MINT))
        UI.label(row, Rect2(312, 9, 695, 36), RECIPES[i], 18, UI.PAPER)
        var detail := UI.label(row, Rect2(312, 40, 690, 47), DETAILS[i], 16, Color("c2bbd4"))
        detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        var score := UI.label(row, Rect2(1007, 9, 140, 74), "", 17, UI.GOLD)
        score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        scores.append(score)
        row.draw.connect(_emblem.bind(row, i, tint))
    UI.label(self, Rect2(54, 641, 1180, 28), "Охлаждение дают криопушка и ледяной импульс. Плазма не поджигает. Если дальности не хватает, включи «Дальний бой».", 16, UI.PAPER)
    UI.label(self, Rect2(54, 671, 1180, 28), "Повтор одной реакции рядом с предыдущей — через 0,8 с. Счётчики учитывают урон по броне и здоровью за этот забег.", 16, Color("b1aac8"))
    hide()


func open(data: Synergies, slots: Array[Tower], programs: Array[String], ship: Vector2) -> void:
    var pairs := Synergies.loadout(slots, programs, ship)
    var built := 0
    var total := 0
    var count := 0
    for i in rows.size():
        var tint: Color = Synergies.COLORS[i]
        var pair := pairs[i]
        var edge := Color("423958")
        var label := statuses[i]
        label.text = tr("Нужна пара")
        label.add_theme_color_override("font_color", Color("aaa2be"))
        if pair.second >= 0:
            built += 1
            if pair.overlap <= 0.0:
                edge = UI.GOLD
                label.text = tr("Не хватает дальности")
                label.add_theme_color_override("font_color", UI.GOLD)
            else:
                edge = tint
                label.text = tr("Площадки %d + %d") % [pair.first + 1, pair.second + 1]
                if pair.first == -2:
                    label.text = tr("Импульс + площадка %d") % (pair.second + 1)
                label.add_theme_color_override("font_color", UI.MINT)
        var fill := UI.INK.lerp(tint, 0.11 if pair.second >= 0 else 0.045)
        rows[i].add_theme_stylebox_override("panel", UI.panel(fill, edge, 12))
        total += data.totals[i]
        count += data.counts[i]
        scores[i].text = tr("Сработало  %d\nУрон  %d") % [data.counts[i], data.totals[i]]
    overview.text = tr("Собрано  %d / %d     •     Реакций  %d     •     Урон  %d") % [built, rows.size(), count, total]
    show()


func _emblem(row: Panel, kind: int, color: Color) -> void:
    var c := Vector2(43, 47)
    row.draw_circle(c, 27, Color(color, 0.12))
    row.draw_arc(c, 27, 0, TAU, 40, Color(color, 0.48), 1.5, true)
    match kind:
        Reaction.THERMAL:
            for i in 2:
                var a := i * PI - 0.28
                var tint := color if i == 0 else Color("69ecff")
                row.draw_arc(c, 14, a, a + PI, 20, tint, 4, true)
                row.draw_circle(c + Vector2.from_angle(a + PI) * 14, 5, tint)
        Reaction.CONDUCTION:
            var points := PackedVector2Array([c + Vector2(8,-18), c + Vector2(-10,1),
                c + Vector2(7,-1), c + Vector2(-6,18)])
            row.draw_polyline(points, color, 4, true)
        Reaction.COLLAPSE:
            for i in 3:
                var a := i * TAU / 3
                row.draw_arc(c + Vector2.from_angle(a) * 6, 12, a, a + 2.4, 18, color, 3, true)
            row.draw_circle(c, 7, color)
        Reaction.SHATTER:
            for i in 6:
                var axis := Vector2.from_angle(i * TAU / 6)
                row.draw_line(c + axis * 5, c + axis * 18, color, 3, true)
                row.draw_line(c + axis * 10, c + axis.rotated(0.42) * 15, color, 2, true)
        Reaction.DETONATION:
            for i in 8:
                var axis := Vector2.from_angle(i * TAU / 8)
                row.draw_line(c + axis * 9, c + axis * (19 if i % 2 == 0 else 14), color, 3, true)
            row.draw_circle(c, 5, UI.GOLD)


func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, size), Color("0d0b1bf9"))
