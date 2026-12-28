extends Control

const Icon := preload("res://ui/specimen.gd")
const UI := preload("res://ui/palette.gd")
const Fauna := preload("res://progression/fauna.gd")
const COLORS := [Color("caff53"), Color("ff75bc"), Color("ffbe5a"), Color("54f7c4"),
    Color("c095ff"), Color("f4ed75"), Color("6dcfff")]

signal edited

var fauna: Fauna
var samples: Label
var info: Array[Label] = []
var down: Array[Button] = []
var up: Array[Button] = []
var density: Array[Button] = []


func _ready() -> void:
    size = Vector2(1280, 720)
    UI.label(self, Rect2(46, 22, 420, 40), "КСЕНОЛАБОРАТОРИЯ", 27, UI.PAPER)
    samples = UI.label(self, Rect2(698, 20, 320, 40), "", 20, UI.GOLD)
    UI.button(self, Rect2(1045, 20, 186, 42), "Назад   [Esc]", UI.MINT, hide)
    UI.label(self, Rect2(46, 67, 1150, 30), "За каждую взрослую особь даётся образец. Изменения сохраняются и действуют на следующих врагов.", 17, UI.PAPER)
    UI.label(self, Rect2(46, 100, 1160, 28), "Каждая мутация даёт +20% к размеру, +50% к здоровью и +3 лома за цель. Мутации можно убрать бесплатно.", 16, Color("b4adce"))
    for i in Fauna.SPECIES.size():
        var y := 144 + i * 61
        var row := Panel.new()
        add_child(row)
        row.position = Vector2(44, y)
        row.size = Vector2(1192, 55)
        row.add_theme_stylebox_override("panel", UI.panel(Color("201e34"), Color("39354b")))
        var icon := Icon.new()
        icon.kind = i
        icon.pigment = COLORS[i]
        icon.position = Vector2(5, 0)
        row.add_child(icon)
        UI.label(row, Rect2(66, 0, 122, 55), Fauna.SPECIES[i].title, 19, COLORS[i])
        UI.label(row, Rect2(188, 0, 314, 55), Fauna.TRAITS[i], 16, UI.PAPER)
        info.append(UI.label(row, Rect2(502, 0, 388, 55), "", 16, UI.GOLD))
        down.append(UI.button(row, Rect2(886, 8, 92, 39), "−", UI.PAPER, _change.bind(i, -1)))
        up.append(UI.button(row, Rect2(988, 8, 190, 39), "", COLORS[i], _change.bind(i, 1)))
    UI.label(self, Rect2(46, 585, 232, 46), "Плотность роя", 20, UI.MINT)
    for i in 3:
        var title: String = ["Обычная", "+1 на каждых троих", "+1 на каждых двоих"][i]
        density.append(UI.button(self, Rect2(300 + i * 310, 585, 294, 46), title, UI.MINT, _density.bind(i)))
    UI.label(self, Rect2(46, 650, 1188, 38), "Каждый третий противник приводит одну особь из добавленных видов. Приманка [R] вызывает стаю сразу.", 16, Color("c0bdd4"))
    hide()


func open(data: Fauna) -> void:
    fauna = data
    _refresh()
    show()


func _density(value: int) -> void:
    fauna.density = value
    _refresh()
    edited.emit()


func _change(index: int, step: int) -> void:
    if fauna.adjust(index, step):
        _refresh()
        edited.emit()


func _refresh() -> void:
    samples.text = "Образцы   %d" % fauna.samples
    for i in info.size():
        var rank := fauna.ranks[i]
        info[i].text = "Вне волны" if rank < 0 else "Ранг %d   /   %d%% ОЗ   /   %d лома" % [rank, 100 + rank * 50, 5 + fauna.bonus(i)]
        if rank == -1:
            info[i].text = "Вид доступен" if fauna.limit(i) >= 0 else "Не изучен"
        down[i].disabled = rank <= fauna.minimum(i)
        down[i].text = "Убрать" if rank == 0 and i >= 3 else "−"
        up[i].disabled = rank >= fauna.limit(i)
        if rank == Fauna.MAX_RANK:
            up[i].text = "Максимум"
        elif up[i].disabled:
            up[i].text = "Ещё %d обр." % (fauna.threshold(i, rank + 1) - fauna.samples)
        else:
            up[i].text = "Добавить вид" if rank < 0 else "Мутация +1"
    for i in 3:
        UI.paint(density[i], UI.MINT, i == fauna.density)


func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color("0d0b1bf9"))
