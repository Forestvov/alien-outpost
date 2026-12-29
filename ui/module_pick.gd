extends Control

const UI := preload("res://ui/palette.gd")
const Modules := preload("res://run/modules.gd")
const Run := preload("res://run/run_state.gd")
const Badge := preload("res://ui/module_badge.gd")
signal picked(index: int)
signal refresh_requested
signal trade_requested(upgrade: Run.Upgrade)
var cards: Array[Button] = []
var badges: Array[Badge] = []
var inventory: Label
var notice: Label
var info: Label
var refresh: Button
var market: Array[Button] = []
var modules: Modules
var motion := true
var reveal: Tween


func _ready() -> void:
    hide()
    size = Vector2(1280, 720)
    UI.label(self, Rect2(86, 27, 540, 46), "БОРТОВЫЕ МОДУЛИ", 28, UI.PAPER)
    info = UI.label(self, Rect2(86, 78, 1112, 36), "", 17, UI.PAPER)
    refresh = UI.button(self, Rect2(735, 26, 277, 47), "", UI.GOLD, refresh_requested.emit)
    UI.button(self, Rect2(1030, 26, 164, 47), "Назад   [Esc]", UI.PAPER, hide)
    for i in 3:
        var card := UI.button(self, Rect2(86 + i * 376, 132, 356, 346), "", UI.MINT, _choose.bind(i))
        cards.append(card)
        var badge := Badge.new()
        card.add_child(badge)
        badges.append(badge)
    notice = UI.label(self, Rect2(86, 208, 1108, 102), "", 24, UI.GOLD)
    inventory = UI.label(self, Rect2(86, 493, 1108, 135), "", 16, UI.MINT)
    inventory.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    inventory.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    for i in 2:
        market.append(UI.button(self, Rect2(86 + i * 560, 635, 546, 47), "", Color("ff899a"),
            trade_requested.emit.bind(i)))


func open(data: Modules, hp: int = 0) -> void:
    modules = data
    var premium := data.pending > 0 and data.awards[0]
    info.text = tr("Награда за босса   •   Выборов осталось %d") % data.pending if premium else tr(
        "Выборов осталось %d   •   Первый модуль за 4 убийства, затем по одному за волну. Модули действуют до конца забега.") % data.pending
    notice.visible = data.choices.is_empty()
    notice.text = tr("Все модули установлены.") if data.owned.size() == Modules.IDS.size() else tr("Пока нет карт. Отбей следующую волну.")
    refresh.text = tr("Сменить карты    × %d") % data.rerolls
    refresh.disabled = data.rerolls == 0 or data.pending == 0 or Modules.IDS.size() - data.owned.size() <= 3
    if reveal and reveal.is_valid():
        reveal.kill()
    if motion and data.pending > 0:
        reveal = create_tween().set_parallel()
    for i in cards.size():
        var card := cards[i]
        card.visible = i < data.choices.size()
        if not card.visible:
            continue
        var id := data.choices[i]
        var tint: Color = Modules.TINTS[Modules.RARITY[id]]
        badges[i].present(id)
        card.add_theme_stylebox_override("normal", UI.panel(UI.INK.lerp(tint, 0.09), tint, 19))
        card.add_theme_stylebox_override("hover", UI.panel(UI.INK.lerp(tint, 0.25), tint, 19))
        card.add_theme_stylebox_override("pressed", UI.panel(UI.INK.lerp(tint, 0.34), UI.PAPER, 19))
        card.position.y = 132
        card.modulate.a = 1
        if motion:
            reveal.tween_property(card, "position:y", 132.0, 0.23).from(156.0).set_delay(i * 0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
            reveal.tween_property(card, "modulate:a", 1.0, 0.17).from(0.28).set_delay(i * 0.06)
    var names := PackedStringArray()
    for key in data.owned:
        names.append(tr(Modules.TITLES[Modules.IDS.find(key)]))
    inventory.text = tr("Установлено   •   ") + (", ".join(names) if not names.is_empty() else tr("Пока нет модулей"))
    for i in 2:
        market[i].visible = "market" in data.owned
        market[i].text = tr("Чёрный рынок   •   %s за 12 ОЗ   /   Корпус %d") % [tr("+1 урон") if i == 0 else tr("+35 дальности"), hp]
        market[i].disabled = hp <= 12
    show()


func _choose(i: int) -> void:
    if visible and modules and i < modules.choices.size():
        picked.emit(modules.choices[i])


func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color("100a21ef"))
