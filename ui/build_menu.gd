extends Control

const UI := preload("res://ui/palette.gd")
const Defenses := preload("res://run/defenses.gd")

const Card := preload("res://ui/evolution_card.gd")

signal evolved(index: int, branch: int)
signal calibrated(index: int, mode: int)
signal requested(index: int, kind: int)

var cards: Array[Card] = []
var hint: Label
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
    heading = UI.label(menu, Rect2(24, 15, 735, 42), "", 21, UI.PAPER)
    UI.button(menu, Rect2(769, 16, 65, 38), "Esc", UI.PAPER, hide)
    for i in Defenses.OPTIONS.size():
        var spec: Defenses.Spec = Defenses.OPTIONS[i]
        choice.append(UI.button(menu, Rect2(24 + i % 2 * 411, 76 + int(i / 2) * 104, 399, 94), "", spec.tint, _request.bind(i)))
    upgrade = UI.button(menu, Rect2(24, 56, 810, 46), "", UI.MINT, _request.bind(-1))
    stats = UI.label(menu, Rect2(24, 178, 810, 36), "", 18, UI.PAPER)
    for i in 3:
        var text: String = ["Штатный режим", "Турбо\n+35% темпа  /  −35 радиуса", "Дальний бой\n+75 радиуса  /  −18% темпа"][i]
        modes.append(UI.button(menu, Rect2(24 + i * 273, 226, 261, 78), text, UI.MINT, _mode.bind(i)))
    hint = UI.label(menu, Rect2(24, 52, 810, 36), "", 16, UI.GOLD)
    for i in 2:
        var card := Card.new()
        menu.add_child(card)
        card.position = Vector2(24 + i * 411, 100)
        card.pressed.connect(_evolve.bind(i))
        cards.append(card)
    hide()


func _evolve(branch: int) -> void:
    evolved.emit(slot, branch)


func _mode(mode: int) -> void:
    calibrated.emit(slot, mode)


func open(index: int, sites: Defenses, credits: int, skills: Array[String], rate: float = 1.0) -> void:
    slot = index
    var turret := sites.slots[index]
    var built := turret != null
    heading.text = tr("Площадка %d   /   Лом %d") % [slot + 1, credits]
    for i in choice.size():
        var expanded := sites.grade_cap == sites.Turret.MAX_LEVEL
        choice[i].visible = not built and (expanded or i < 8)
        if expanded:
            choice[i].position.y = 68 + int(i/2)*83
            choice[i].add_theme_font_size_override("font_size",15)
            choice[i].size.y = 77
        if built:
            continue
        var spec: Defenses.Spec = Defenses.OPTIONS[i]
        var price := sites.price(slot, i, skills)
        choice[i].text = tr("%s    •    %s\n%s\nУрон %d    /    %.2f с    /    Радиус %d") % [tr(spec.title), tr("Бесплатно") if price == 0 else tr("%d лома") % price, tr(spec.description), spec.power, spec.interval / rate, spec.distance]
        choice[i].disabled = credits < price
    var evolving := built and turret.can_evolve()
    upgrade.visible = built and not evolving
    menu.size.y = 562 if built else (660 if sites.grade_cap == sites.Turret.MAX_LEVEL else 504)
    menu.position.y = (720.0 - menu.size.y) * 0.5
    hint.visible = evolving
    stats.visible = built
    stats.position.y = 421
    for i in cards.size():
        cards[i].visible = built
        cards[i].position = Vector2(24 + i * 411, 100 if evolving else 111)
        if evolving:
            cards[i].present(turret.spec.kind, i)
        elif built:
            var capped := not turret.can_upgrade(sites.grade_cap)
            cards[i].visible = not capped or i == 0
            if cards[i].visible:
                if capped:
                    cards[i].position.x = 229
                cards[i].preview(turret, turret.level + i, rate)
    for i in modes.size():
        modes[i].visible = built
        modes[i].position.y = 465
        if built:
            modes[i].disabled = turret.level < 2
            UI.paint(modes[i], turret.tint(), turret.calibration == i)
    if built:
        stats.text = tr("Калибровка доступна со второго уровня") if turret.level < 2 else tr("Калибровка   /   Радиус %d   •   Урон %d   •   %.2f с между выстрелами") % [turret.attack_range, turret.power(), turret.interval() / (turret.haste * rate)]
        var cost := sites.price(index, -1, skills)
        upgrade.disabled = cost < 0 or cost > credits
        if evolving:
            heading.text = tr("Эволюция   /   %s   •   Площадка %d") % [tr(turret.spec.title), index + 1]
            hint.text = tr("Выбор бесплатный. Сменить ветку до конца забега нельзя. Esc — отложить.")
        else:
            UI.paint(upgrade, turret.tint(), false)
            upgrade.add_theme_color_override("font_disabled_color", turret.tint())
            upgrade.tooltip_text = tr(turret.Evolution.DETAILS[turret.form]) if turret.form else ""
            if cost < 0:
                upgrade.text = tr("Максимальный уровень   •   %s") % turret.GRADES[turret.level]
            elif cost == 0:
                upgrade.text = tr("Комплект   •   Улучшить бесплатно до %s") % turret.GRADES[turret.level+1]
                if turret.level == 2:
                    upgrade.text += tr(" и выбрать эволюцию")
            elif turret.level == 2:
                upgrade.text = tr("Улучшить за %d лома и выбрать эволюцию") % cost
            else:
                upgrade.text = tr("Усилить урон и темп за %d лома") % cost
    show()


func _request(kind: int) -> void:
    requested.emit(slot, kind)


func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color("09051caa"))


func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and not menu.get_rect().has_point(event.position):
        hide()
