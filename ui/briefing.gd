extends Control

const UI := preload("res://ui/palette.gd")
signal accepted
var title: Label
var copy: Label
var confirm: Button
var prestige := false


func _ready() -> void:
    size = Vector2(1280,720)
    title = UI.label(self,Rect2(255,108,780,54),"",27,UI.GOLD)
    copy = UI.label(self,Rect2(255,186,770,330),"",18,UI.PAPER)
    copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    copy.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    UI.button(self,Rect2(255,545,345,54),"Позже  [Esc]",UI.PAPER,hide)
    confirm = UI.button(self,Rect2(620,545,405,54),"",UI.MINT,accepted.emit)
    hide()


func open(heading: String, text: String, reset: bool = false) -> void:
    prestige = reset
    title.text = heading
    copy.text = text
    confirm.text = tr("Подтвердить престиж") if reset else tr("Начать  •  отсчёт 3 с")
    show()


func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("0f0923dd"))
    draw_style_box(UI.panel(UI.INK,UI.GOLD,22),Rect2(215,78,850,562))
