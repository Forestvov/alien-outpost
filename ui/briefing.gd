extends Control

const UI := preload("res://ui/palette.gd")
const Inheritance := preload("res://ui/inheritance.gd")
const Prestige := Inheritance.Prestige
const Trials := Prestige.Trials
const Icons := preload("res://ui/tech_icons.gd")
const ACCENTS := [Color("adf951"),Color("6fe9ff"),Color("ffba6f")]
const GLYPHS := ["scope","drive","elite"]
var trial: Control
var wave := 0
var count: Label
var roster: Label
var warning: Label
var perk: Label
var effect: Label
var discovery: Label
var inheritance := Inheritance.new()
var cancel: Button
signal accepted
var title: Label
var copy: Label
var confirm: Button
var prestige := false


func _ready() -> void:
    size = Vector2(1280,720)
    title = UI.label(self,Rect2(255,108,780,54),"",27,UI.PAPER)
    trial = Control.new()
    add_child(trial)
    trial.size = size
    trial.mouse_filter = MOUSE_FILTER_IGNORE
    UI.label(trial,Rect2(205,78,418,34),"ИСПЫТАНИЯ   /   ОБОРОНА КОРАБЛЯ",15,UI.MINT)
    count = UI.label(trial,Rect2(229,211,352,38),"",21,UI.PAPER)
    roster = _paragraph(Rect2(229,263,350,68),17,Color("d4cce6"))
    warning = _paragraph(Rect2(229,339,350,114),16,Color("ffacb7"))
    copy = UI.label(trial,Rect2(648,211,410,38),"",19,UI.PAPER)
    perk = UI.label(trial,Rect2(725,264,346,45),"",20,Color.WHITE)
    effect = _paragraph(Rect2(648,327,404,120),17,UI.PAPER)
    UI.label(trial,Rect2(227,464,187,52),"ПОСЛЕ ПОБЕДЫ",15,UI.GOLD)
    discovery = UI.label(trial,Rect2(404,464,660,52),"",17,UI.PAPER)
    UI.label(trial,Rect2(205,520,871,38),"При поражении вернёшься на фарм. Покупки и добыча сохранятся.",16,Color("c9bedc"))
    add_child(inheritance)
    cancel = UI.button(self,Rect2(255,545,345,54),"Позже  [Esc]",UI.PAPER,hide)
    confirm = UI.button(self,Rect2(620,545,405,54),"",UI.MINT,accepted.emit)
    hide()


func _paragraph(rect: Rect2, font_size: int, color: Color) -> Label:
    var label := UI.label(trial,rect,"",font_size,color)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    return label


func open_trial(trials: Trials, tree: Prestige.Growth, skills: Array[String]) -> void:
    prestige = false
    inheritance.hide()
    trial.show()
    wave = trials.cleared
    title.position = Vector2(204,113)
    title.text = tr("Волна %d   /   %s") % [wave+1,tr(Trials.Data.TITLES[wave])]
    title.modulate = Color.WHITE
    count.text = tr("Целей в отряде   •   %d") % trials.count(tree.prestige)
    roster.text = trials.roster(tree)
    warning.text = trials.warning(tree)
    copy.text = tr("Награда   •   %d лома и модуль [M]") % trials.prize(tree.prestige,skills)
    perk.text = tr(Trials.Data.PERKS[wave])
    perk.modulate = ACCENTS[wave]
    effect.text = tr(Trials.Data.EFFECTS[wave])
    discovery.text = trials.discovery(tree)
    cancel.position = Vector2(205,574)
    cancel.size.x = 317
    confirm.position = Vector2(537,574)
    confirm.size.x = 538
    confirm.text = tr("Вызвать волну   •   отсчёт 3 с")
    UI.paint(confirm,ACCENTS[wave],true)
    queue_redraw()
    show()


func open_prestige(rules: Prestige, tree: Prestige.Growth, wallet: Prestige.Growth.Wallet) -> void:
    prestige = true
    trial.hide()
    title.modulate = UI.GOLD
    title.position = Vector2(66,29)
    title.text = tr("НАСЛЕДИЕ     /     Престиж %d   →   %d") % [tree.prestige,tree.prestige+1]
    cancel.position = Vector2(791,610)
    cancel.size.x = 161
    confirm.position = Vector2(964,610)
    confirm.size.x = 250
    confirm.text = tr("Подтвердить престиж")
    UI.paint(confirm,UI.MINT,true)
    inheritance.show()
    inheritance.open(rules,tree,wallet)
    queue_redraw()
    show()


func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("0f0923dd"))
    var bounds := Rect2(24,16,1232,674) if prestige else Rect2(166,54,948,610)
    draw_style_box(UI.panel(UI.INK,UI.GOLD,22),bounds)
    if prestige:
        return
    var tint: Color = ACCENTS[wave]
    draw_style_box(UI.panel(Color("19162d"),Color("645582"),15),Rect2(205,193,395,257))
    draw_style_box(UI.panel(Color("19162d").lerp(tint,0.04),tint,15),Rect2(619,193,456,257))
    draw_style_box(UI.panel(Color("36293c"),Color("716055"),12),Rect2(205,463,870,54))
    draw_line(Vector2(230,320),Vector2(571,320),Color("483752"),1.5)
    draw_line(Vector2(863,125),Vector2(1045,125),Color("625378"),3,true)
    for i in 3:
        var point := Vector2(865+i*90,125)
        var hue: Color = ACCENTS[i] if i <= wave else Color("9686b0")
        draw_circle(point,24,hue if i == wave else Color("1a162e"))
        draw_circle(point,24,hue,false,2,true)
        var text := "✓" if i < wave else str(i+1)
        draw_string(ThemeDB.fallback_font,point+Vector2(-20,7),text,HORIZONTAL_ALIGNMENT_CENTER,40,20,UI.INK if i == wave else hue)
    draw_set_transform(Vector2(676,287))
    draw_circle(Vector2.ZERO,30,Color("17132a"))
    draw_circle(Vector2.ZERO,30,tint,false,1.5,true)
    Icons.draw(self,GLYPHS[wave],tint)
    draw_set_transform(Vector2.ZERO)
