extends Control

const UI := preload("res://ui/palette.gd")
const Icons := preload("res://ui/tech_icons.gd")
const Defenses := preload("res://run/defenses.gd")
const Prestige := preload("res://expedition/prestige.gd")
const Growth := Prestige.Growth
const CYAN := Color("78dfff")
const MUTED := Color("c2b9db")
const ROSE := Color("ff9ba7")
var rules: Prestige
var tree: Growth
var wallet: Growth.Wallet
var transfer: Prestige.Transfer
var choices: Dictionary[String, Button] = {}
var empty_tech: Label
var empty_weapon: Label
var cores: Label
var start: Label
var selected: Label
var effects: Label
var permanent: Label
var changes: Label
var losses: Label


func _ready() -> void:
    size = Vector2(1280,720)
    mouse_filter = MOUSE_FILTER_IGNORE
    cores = UI.label(self,Rect2(700,32,507,49),"",22,UI.MINT)
    cores.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    UI.label(self,Rect2(74,101,560,32),"01    ТЕХНОЛОГИЯ     /     ВЫБЕРИ ОДНУ",17,UI.GOLD)
    UI.label(self,Rect2(74,394,560,32),"02    ЧЕРТЁЖ ТУРЕЛИ     /     ВЫБЕРИ ОДИН",17,CYAN)
    empty_tech = _note(Rect2(74,159,500,110),18,MUTED)
    empty_tech.text = tr("Пока нечего переносить. Можно отложить престиж и изучить технологию [T].")
    empty_weapon = _note(Rect2(74,450,524,96),17,MUTED)
    empty_weapon.text = tr("Открыт только пулемёт. Он доступен в каждом цикле. Можно вернуться за чертежом [T].")
    UI.label(self,Rect2(74,545,562,37),"На один цикл бесплатно. Нажми ещё раз, чтобы снять выбор.",15,MUTED)
    UI.label(self,Rect2(672,101,524,32),"НА СТАРТЕ СЛЕДУЮЩЕГО ЦИКЛА",17,UI.MINT)
    selected = _note(Rect2(672,139,532,38),21,UI.PAPER)
    effects = _note(Rect2(672,178,532,68),16,CYAN)
    start = _note(Rect2(672,244,532,53),16,UI.PAPER)
    changes = _note(Rect2(672,306,538,135),16,UI.MINT)
    permanent = _note(Rect2(672,447,538,109),15,MUTED)
    losses = _note(Rect2(74,600,710,84),15,ROSE)
    for id: String in Prestige.TECHNOLOGIES + Prestige.Systems.TOWERS:
        if id:
            var button := UI.button(self,Rect2(),"",UI.MINT,_select.bind(id))
            choices[id] = button
            button.draw.connect(_symbol.bind(id,button))
            button.hide()


func _note(rect: Rect2, font_size: int, tint: Color) -> Label:
    var label := UI.label(self,rect,"",font_size,tint)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    return label


func open(service: Prestige, data: Growth, funds: Growth.Wallet) -> void:
    rules = service
    tree = data
    wallet = funds
    for button in choices.values():
        button.hide()
    var techs := rules.choices(tree,false)
    var weapons := rules.choices(tree,true)
    empty_tech.visible = techs.is_empty()
    empty_weapon.visible = weapons.is_empty()
    _layout(techs,false)
    _layout(weapons,true)
    _update(techs[0] if techs else "",weapons[0] if weapons else "")


func _layout(ids: Array[String], weapons: bool) -> void:
    var columns := 4 if weapons else 2
    var spacing := 139 if weapons else 278
    for i in ids.size():
        var id := ids[i]
        var button := choices[id]
        var plan := tree.book.plans[id]
        button.position = Vector2(74 + i % columns * spacing,(428 if weapons else 142) + int(i/columns) * (30 if weapons else 49))
        button.size = Vector2(spacing-9,28 if weapons else 42)
        button.add_theme_font_size_override("font_size",14 if weapons else 16)
        button.text = tr(plan.title) if weapons else tr("   %s   •   %d → I") % [tr(plan.title),tree.level(id)]
        button.tooltip_text = tr(plan.effect)
        button.show()


func _select(id: String) -> void:
    if id in Prestige.Systems.TOWERS:
        _update(transfer.technology,"" if transfer.blueprint == id else id)
    else:
        _update("" if transfer.technology == id else id,transfer.blueprint)


func _update(technology: String, blueprint: String) -> void:
    transfer = rules.preview(tree,wallet,technology,blueprint)
    for id in choices:
        var button := choices[id]
        if button.visible:
            var tint := CYAN if id in Prestige.Systems.TOWERS else UI.GOLD
            UI.paint(button,tint,id == technology or id == blueprint)
            button.queue_redraw()
    cores.text = tr("Квантовые ядра     %d   +   %d   →   %d") % [wallet.amount("core"),transfer.award,transfer.cores]
    var names := PackedStringArray()
    for id: String in [technology,blueprint]:
        if id:
            names.append(tr(tree.book.plans[id].title) + " I")
    selected.text = "     /     ".join(names) if names else tr("Без переноса")
    effects.text = tr(tree.book.plans[technology].effect) if technology else tr("Без обычной технологии")
    if blueprint:
        var kind := Prestige.Systems.TOWERS.find(blueprint)
        var weapon: String = Defenses.OPTIONS[kind].title
        effects.text += "\n" + tr("Доступно сразу • %s. Первая установка бесплатна.") % tr(weapon)
    else:
        effects.text += "\n" + tr("На старте доступен бесплатный пулемёт.")
    start.text = tr("Лом %d     •     Корпус %d     •     Площадки %d\nУрон корабля %d     •     Дальность %d") % [
        transfer.scrap(),transfer.hull(),transfer.sites(),transfer.damage(),transfer.reach()]
    var features := PackedStringArray()
    for rank in range(transfer.rank,0,-1):
        features.append(("★  " if rank == transfer.rank else "✓  ") + tr(Prestige.FEATURES[rank]))
    changes.text = "\n".join(features)
    names.clear()
    for id in transfer.levels:
        var plan := tree.book.plans[id]
        if plan.branch == 5:
            names.append("%s ×%d" % [tr(plan.title),transfer.levels[id]])
    permanent.text = tr("Постоянные [K]   •   %s") % (", ".join(names) if names else tr("дерево доступно за ядра"))
    permanent.tooltip_text = "\n".join(names)
    permanent.mouse_filter = Control.MOUSE_FILTER_STOP
    if names.size() > 9:
        permanent.text = tr("Постоянные [K]   •   %d улучшений. Наведи для списка.") % names.size()
    permanent.text += "\n" + tr("Сохранятся карта открытий, журнал, статистика и достижения.")
    var spent := PackedStringArray()
    for key in wallet.balances:
        var material: Dictionary = Prestige.Materials.TYPES[key]
        if not material.permanent and wallet.amount(key):
            spent.append("%s ×%d" % [tr(material.title),wallet.amount(key)])
    losses.text = tr("Сброс ресурсов   •   %s") % ("   /   ".join(spent) if spent else tr("запасов нет"))
    losses.text += "\n" + tr("Сбросятся прочие технологии, модули, турели, приманка и бонусы испытаний. Новые испытания станут сложнее.")


func _symbol(id: String, button: Button) -> void:
    if not transfer or id in Prestige.Systems.TOWERS:
        return
    var hue: Color = Growth.Book.COLORS[tree.book.plans[id].branch]
    button.draw_set_transform(Vector2(24,21),0,Vector2.ONE*0.68)
    button.draw_circle(Vector2.ZERO,25,Color("141229"))
    Icons.draw(button,id,hue)
    button.draw_set_transform(Vector2.ZERO)


func _draw() -> void:
    draw_style_box(UI.panel(Color("19162c"),Color("665383"),18),Rect2(44,91,600,501))
    draw_style_box(UI.panel(Color("19162c"),Color("467573"),18),Rect2(654,91,582,501))
    for y in [235,292,436]:
        draw_line(Vector2(673,y),Vector2(1214,y),Color("423a59"),1.5)
