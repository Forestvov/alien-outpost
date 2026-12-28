extends Control

const UI := preload("res://ui/palette.gd")
const Modules := preload("res://run/modules.gd")
signal picked(index: int)
var cards: Array[Button] = []
var titles: Array[Label] = []
var details: Array[Label] = []
var inventory: Label
var notice: Label
var modules: Modules


func _ready() -> void:
    size = Vector2(1280, 720)
    UI.label(self, Rect2(102, 110, 880, 48), "БОРТОВЫЕ МОДУЛИ", 28, UI.PAPER)
    UI.label(self, Rect2(102, 158, 1000, 38), "Выбери одно усиление до конца забега. Первый выбор — за 4 убийства, следующий — после каждой волны.", 17, UI.PAPER)
    UI.button(self, Rect2(1002, 110, 170, 44), "Назад   [Esc]", UI.PAPER, hide)
    for i in 3:
        var tint: Color = [UI.MINT, UI.GOLD, Color("d9a1ff")][i]
        var card := UI.button(self, Rect2(102 + i * 364, 226, 344, 230), "", tint, _choose.bind(i))
        cards.append(card)
        var title := UI.label(card, Rect2(20, 16, 300, 41), "", 23, UI.PAPER)
        var detail := UI.label(card, Rect2(20, 62, 300, 113), "", 17, UI.PAPER)
        detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        titles.append(title)
        details.append(detail)
        var foot := UI.label(card, Rect2(20, 177, 298, 36), "УСТАНОВИТЬ   +", 16, tint)
        for item: Label in [title, detail, foot]:
            item.mouse_filter = Control.MOUSE_FILTER_IGNORE
        card.add_theme_stylebox_override("hover", UI.panel(UI.INK.lerp(tint, 0.32), tint))
    notice = UI.label(self, Rect2(102, 250, 1072, 102), "", 24, UI.GOLD)
    inventory = UI.label(self, Rect2(102, 472, 1072, 112), "", 18, UI.MINT)
    inventory.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hide()


func open(data: Modules) -> void:
    modules = data
    notice.visible = data.choices.is_empty()
    notice.text = "Все модули установлены." if data.owned.size() == Modules.IDS.size() else "Нет доступных карт. Продолжай отбивать волны."
    for i in cards.size():
        cards[i].visible = i < data.choices.size()
        if cards[i].visible:
            var id := data.choices[i]
            titles[i].text = Modules.TITLES[id]
            details[i].text = Modules.TEXT[id]
    var names := PackedStringArray()
    for key in data.owned:
        names.append(Modules.TITLES[Modules.IDS.find(key)])
    inventory.text = "Установлено   /   " + (", ".join(names) if names.size() else "Пока нет модулей")
    show()


func _choose(i: int) -> void:
    picked.emit(modules.choices[i])


func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color("0d0b1beb"))
