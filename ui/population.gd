extends Control

# Embedded navigation and lure controls for the ordinary technology chart.
const UI := preload("res://ui/palette.gd")
const Population := preload("res://expedition/population.gd")
const Growth := Population.Growth
signal selected(id: String)
signal lure_changed(step: int)
var tempo: Button
var info: Label
var bait: Control
var species: Label
var previous: Button
var hunt: Button
var shortcuts: Array[Button] = []


func _ready() -> void:
    mouse_filter = MOUSE_FILTER_IGNORE
    tempo = UI.button(self,Rect2(396,86,174,36),"Частота и стая",UI.MINT,selected.emit.bind("pace"))
    info = UI.label(self,Rect2(29,673,520,42),"",16,UI.MINT)
    info.tooltip_text = tr("Обычные стаи до заполнения поля. При налёте приходят дополнительные цели. Ранги действуют весь цикл.")
    bait = Control.new()
    add_child(bait)
    bait.position = Vector2(561,676)
    bait.size = Vector2(686,38)
    UI.label(bait,Rect2(0,0,139,38),"Приманка [R]",16,UI.GOLD)
    previous = UI.button(bait,Rect2(137,0,44,38),"‹",UI.GOLD,lure_changed.emit.bind(-1))
    species = UI.label(bait,Rect2(182,0,155,38),"",16,UI.PAPER)
    species.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    species.tooltip_text = tr("Приманка вызывает выбранный вид при любом весе.")
    UI.button(bait,Rect2(339,0,44,38),"›",UI.GOLD,lure_changed.emit.bind(1))
    hunt = UI.button(bait,Rect2(401,0,285,38),"",UI.MINT,lure_changed.emit.bind(0))
    hunt.tooltip_text = tr("Первый враг на приманке лечит стаю и даёт тройную добычу.")
    for id: String in Population.IDS:
        var button := UI.button(self,Rect2(0,624,110,36),"",UI.MINT,selected.emit.bind(id))
        button.add_theme_font_size_override("font_size",14)
        shortcuts.append(button)


func refresh(tree: Growth, pop: Population, wave: int, focus: String) -> void:
    var group := Population.total_size(tree)
    var interval := Population.interval(tree)
    UI.paint(tempo,UI.MINT,focus in ["pace","group","limit"])
    info.text = tr("Стая  %d   /   %.2f с     •     до %.0f/мин     •     Лимит %d") % [
        group,interval,60*group/interval,pop.cap(tree)]
    bait.visible = wave >= 1
    species.text = pop.lure_name(tree)
    hunt.visible = wave == 3
    hunt.text = tr("Охота  •  ×3  •  вкл.") if pop.hunt else tr("Охота  •  ×3  •  выкл.")
    UI.paint(hunt, UI.MINT, pop.hunt)
    var x := 40
    for i in Population.IDS.size():
        var id: String = Population.IDS[i]
        var button := shortcuts[i]
        button.visible = tree.limit(id) > 0
        if not button.visible:
            continue
        button.position.x = x
        x += 116
        button.text = tr(tree.book.plans[id].title)
        var share := Population.share(id,tree,tree.active(id))
        button.tooltip_text = tr("Доля %.1f%%   •   Вес %d") % [100*share,tree.active(id)]
        UI.paint(button, UI.MINT if share else Color("b2a1c9"),focus == id)
