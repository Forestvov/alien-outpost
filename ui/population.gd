extends Control

const Materials := preload("res://data/expedition/materials.gd")
const UI := preload("res://ui/palette.gd")
const Population := preload("res://expedition/population.gd")
const Growth := preload("res://expedition/growth.gd")
const IDS := ["crawler", "runner", "shell", "medic", "brood", "spitter", "blink",
    "pace", "group", "limit", "bulk", "elite"]
signal buy(id: String)
signal adjusted(id: String, delta: int)
var labels: Array[Label] = []
var orders: Array[Button] = []
var minus: Array[Button] = []
var plus: Array[Button] = []
var info: Label


func _ready() -> void:
    size = Vector2(1280,720)
    UI.label(self, Rect2(86,45,700,45), "ЛАБОРАТОРИЯ   /   ПОПУЛЯЦИЯ", 25, UI.MINT)
    UI.button(self, Rect2(1030,47,164,42), "Назад  [Esc]", UI.PAPER, hide)
    info = UI.label(self, Rect2(86,95,1110,40), "", 17, UI.GOLD)
    for i in IDS.size():
        var x := 86 + int(i / 7) * 562
        var y := 148 + (i % 7) * 68
        labels.append(UI.label(self, Rect2(x,y,270,60), "", 16, UI.PAPER))
        minus.append(UI.button(self, Rect2(x+265,y+9,37,42), "−", UI.PAPER, adjusted.emit.bind(IDS[i],-1)))
        plus.append(UI.button(self, Rect2(x+306,y+9,37,42), "+", UI.MINT, adjusted.emit.bind(IDS[i],1)))
        orders.append(UI.button(self, Rect2(x+350,y+9,188,42), "", UI.GOLD, buy.emit.bind(IDS[i])))
    UI.label(self, Rect2(650,520,540,95), "− / +   Меняют вес вида и силу мутаций бесплатно.\nЕсли все веса равны нулю, появляется Лупоглаз.\nОткрытия и добыча — в дереве [T].", 16, UI.MINT)
    hide()


func open(tree: Growth, pop: Population, wallet: Growth.Wallet, wave: int) -> void:
    info.text = tr("%s    /    Группа %d    •    %.2f с    •    Лимит %d") % [
        Materials.format_cost(wallet.balances).replace("  +  ","   •   "), tree.active("group")+1, pop.interval(tree), pop.cap(tree)]
    var total := 0.0
    for i in Population.IDS.size():
        total += pop.weight(i,tree)
    for i in IDS.size():
        var id: String = IDS[i]
        var plan := tree.book.plans.get(id) as Growth.Book.Plan
        var active := tree.active(id)
        var known := tree.limit(id) > 0
        minus[i].disabled = active <= 0
        plus[i].disabled = active >= tree.limit(id)
        var title: String = Population.Fauna.SPECIES[i].title if i < 7 else plan.title
        labels[i].text = tr("%s    %d/%d") % [tr(title), active, tree.limit(id)]
        if i < 7:
            var chance := pop.weight(i, tree) / total if total else (1.0 if i == 0 else 0.0)
            labels[i].text += "\n" + (tr("Доля %.1f%%") % (chance*100) if known else tr("Закрыто"))
        labels[i].mouse_filter = MOUSE_FILTER_PASS
        labels[i].tooltip_text = tr(Population.Fauna.TRAITS[i]) if i < 7 else tr(plan.effect)
        orders[i].visible = plan != null
        if not plan:
            continue
        var price := plan.cost(tree.level(id))
        var lock := tree.lock(plan, wave)
        var cost := Materials.format_cost(price, wallet.balances)
        orders[i].text = lock if lock else (cost if cost.length() < 18 else tr("Купить  +1"))
        orders[i].clip_text = true
        if known and i < 7:
            var output := PackedStringArray()
            var table: Dictionary = Materials.DROPS[Population.Fauna.SPECIES[i].drop_table]
            for key: String in table:
                if key in wallet.balances:
                    var line: Array = table[key]
                    var count: int = line[0] + tree.level(Materials.TYPES[key].extract)
                    output.append(tr(Materials.TYPES[key].title))
                    labels[i].tooltip_text += "\n%s  ×%d  •  %d%%" % [tr(Materials.TYPES[key].title),count,line[1]*100]
            labels[i].text += "   " + " / ".join(output.slice(1))
            labels[i].add_theme_font_size_override("font_size", 14)
        orders[i].disabled = not lock.is_empty() or not wallet.covers(price)
        orders[i].tooltip_text = tr(plan.effect) + "\n" + cost
    show()


func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, size), Color("100a21eb"))
    draw_style_box(UI.panel(UI.INK, UI.MINT, 20), Rect2(54,24,1172,654))
