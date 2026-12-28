extends Control

const UI := preload("res://ui/palette.gd")
const Defenses := preload("res://run/defenses.gd")

signal requested(index: int, kind: int)

var slot := -1
var menu: Panel
var heading: Label
var choice: Array[Button] = []
var upgrade: Button


func _ready() -> void:
    size = Vector2(1280, 720)
    menu = Panel.new()
    add_child(menu)
    menu.position = Vector2(378, 155)
    menu.size = Vector2(524, 395)
    menu.add_theme_stylebox_override("panel", UI.panel(UI.INK, Color("777090"), 16))
    heading = UI.label(menu, Rect2(24, 15, 390, 42), "", 21, UI.PAPER)
    UI.button(menu, Rect2(435, 16, 65, 38), "Esc", UI.PAPER, hide)
    for i in Defenses.OPTIONS.size():
        var spec: Defenses.Spec = Defenses.OPTIONS[i]
        choice.append(UI.button(menu, Rect2(24, 76 + i * 95, 476, 80), "", spec.tint, _request.bind(i)))
    upgrade = UI.button(menu, Rect2(24, 78, 476, 84), "", UI.MINT, _request.bind(-1))
    hide()


func open(index: int, sites: Defenses, credits: int, skills: Array[String]) -> void:
    slot = index
    var turret := sites.slots[index]
    var built := turret != null
    heading.text = "Площадка %d   /   Лом %d" % [slot + 1, credits]
    for i in choice.size():
        choice[i].visible = not built
        if built:
            continue
        var spec: Defenses.Spec = Defenses.OPTIONS[i]
        var price := sites.price(slot, i, skills)
        choice[i].text = "%s    •    %s\n%s" % [spec.title, "Бесплатно" if price == 0 else "%d лома" % price, spec.description]
        choice[i].disabled = credits < price
    upgrade.visible = built
    menu.size.y = 190 if built else 376
    menu.position.y = (720.0 - menu.size.y) * 0.5
    if built:
        var cost := sites.price(index, -1, skills)
        upgrade.disabled = cost < 0 or cost > credits
        var hint := "Максимальный уровень" if cost < 0 else "Усилить урон и темп за %d лома" % cost
        upgrade.text = "%s   •   Уровень %d\n%s" % [turret.spec.title, turret.level, hint]
    show()


func _request(kind: int) -> void:
    requested.emit(slot, kind)


func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color("09051caa"))


func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and not menu.get_rect().has_point(event.position):
        hide()
