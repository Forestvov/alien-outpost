extends Control

const UI := preload("res://ui/palette.gd")
const Defenses := preload("res://run/defenses.gd")

signal calibrated(index: int, mode: int)
signal requested(index: int, kind: int)

var slot := -1
var menu: Panel
var heading: Label
var choice: Array[Button] = []
var upgrade: Button
var modes: Array[Button] = []
var stats: Label


func _ready() -> void:
    size = Vector2(1280, 720)
    menu = Panel.new()
    add_child(menu)
    menu.position = Vector2(211, 110)
    menu.size = Vector2(858, 500)
    menu.add_theme_stylebox_override("panel", UI.panel(UI.INK, Color("777090"), 16))
    heading = UI.label(menu, Rect2(24, 15, 390, 42), "", 21, UI.PAPER)
    UI.button(menu, Rect2(769, 16, 65, 38), "Esc", UI.PAPER, hide)
    for i in Defenses.OPTIONS.size():
        var spec: Defenses.Spec = Defenses.OPTIONS[i]
        choice.append(UI.button(menu, Rect2(24 + i % 2 * 411, 76 + int(i / 2) * 104, 399, 94), "", spec.tint, _request.bind(i)))
    upgrade = UI.button(menu, Rect2(24, 78, 810, 84), "", UI.MINT, _request.bind(-1))
    stats = UI.label(menu, Rect2(24, 178, 810, 36), "", 18, UI.PAPER)
    for i in 3:
        var text: String = ["Штатный режим", "Турбо\n+35% темпа  /  −35 радиуса", "Дальний бой\n+75 радиуса  /  −18% темпа"][i]
        modes.append(UI.button(menu, Rect2(24 + i * 273, 226, 261, 78), text, UI.MINT, _mode.bind(i)))
    hide()


func _mode(mode: int) -> void:
    calibrated.emit(slot, mode)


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
        choice[i].text = "%s    •    %s\n%s\nУрон %d    /    %.2f с    /    Радиус %d" % [spec.title, "Бесплатно" if price == 0 else "%d лома" % price, spec.description, spec.power, spec.interval, spec.distance]
        choice[i].disabled = credits < price
    upgrade.visible = built
    menu.size.y = 329 if built else 504
    menu.position.y = (720.0 - menu.size.y) * 0.5
    stats.visible = built
    for i in modes.size():
        modes[i].visible = built
        if built:
            modes[i].disabled = turret.level < 2
            UI.paint(modes[i], turret.spec.tint, turret.calibration == i)
    if built:
        stats.text = "Калибровка доступна со второго уровня" if turret.level < 2 else "Калибровка   /   Радиус %d   •   Урон %d   •   %.2f с между выстрелами" % [turret.attack_range, turret.spec.power + turret.level - 1, turret.spec.interval / (turret.haste * (1.0 + 0.2 * (turret.level - 1)))]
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
