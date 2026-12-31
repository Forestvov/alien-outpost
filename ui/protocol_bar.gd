extends Control

const UI := preload("res://ui/palette.gd")
const Protocols := preload("res://expedition/protocols.gd")
const Materials := preload("res://data/expedition/materials.gd")
signal requested(action: String)
var buttons: Dictionary[String,Button] = {}
var hint: Label


func _ready() -> void:
    mouse_filter = MOUSE_FILTER_IGNORE
    hint = UI.label(self,Rect2(32,623,820,38),"",16,UI.GOLD)
    for i in 3:
        var id: String = Protocols.EXCHANGE.keys()[i]
        buttons[id] = UI.button(self,Rect2(32+i*270,670,261,40),"",UI.GOLD,requested.emit.bind(id))
    for i in 4:
        var id: String = ["primary","secondary","builder","heat"][i]
        buttons[id] = UI.button(self,Rect2(32+i*204,623,195,38),"",UI.MINT,requested.emit.bind(id))


func refresh(tree: Protocols.Growth, wallet: Protocols.Growth.Wallet, service: Protocols) -> void:
    buttons.builder.tooltip_text = tr("Каждые %d с ставит пулемёт или улучшает слабую турель. Оставляет 150 лома и ручной комплект. Первую турель поставь сам.") % (3 if tree.level("foundry") else 6)
    buttons.heat.tooltip_text = tr("Залпов эволюции до стихийного заряда — %d. Выбери холод или огонь.") % (3 if tree.level("fusion") else 5)
    for id in buttons:
        buttons[id].hide()
    hint.visible = tree.prestige == 1
    hint.text = tr("Обмен • изучи Шмыга в дереве [T]") if not wallet.balances.has("bio") else tr("Обмен • нажми, чтобы купить материалы за лом")
    for id: String in Protocols.EXCHANGE:
        if wallet.balances.has(id):
            var cost := Protocols.price(tree,id)
            buttons[id].show()
            buttons[id].text = tr("%d лома   →   %s ×%d") % [cost,tr(Materials.TYPES[id].title),5+2*tree.level("mint")]
            buttons[id].disabled = wallet.amount("scrap") < cost
    if tree.prestige >= 2:
        buttons.primary.show()
        buttons.secondary.visible = tree.level("socket") > 0
        for id: String in ["primary","secondary"]:
            var index := service.primary if id == "primary" else service.secondary
            var value := (1+tree.level("flux"))
            var extra := ["+%d%%" % (15*value),"+%d%%" % (8*value),"+%d" % (3*value)]
            buttons[id].text = "%s   %s %s" % ["I" if id == "primary" else "II",tr(Protocols.MODS[index]),extra[index]]
            buttons[id].tooltip_text = tr("Нажми для смены. Темп огня, шанс крита или добавочный урон крита.")
    buttons.builder.visible = tree.prestige >= 4
    buttons.builder.text = tr("Сборка • вкл.") if service.builder else tr("Сборка • выкл.")
    buttons.heat.visible = tree.prestige >= 5
    buttons.heat.text = tr("Гибрид • огонь") if service.heat else tr("Гибрид • холод")
