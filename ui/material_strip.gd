extends Control

const UI := preload("res://ui/palette.gd")
const Materials := preload("res://data/expedition/materials.gd")
var keys: Array[String] = []
var amounts: Array[int] = []
var pulse: Dictionary[String,float] = {}
var previous: Dictionary = {}
var rates: Dictionary[String,float] = {}


func _process(delta: float) -> void:
    if pulse.is_empty():
        return
    for id: String in pulse.keys():
        pulse[id] -= delta
        if pulse[id] <= 0:
            pulse.erase(id)
    queue_redraw()


func _ready() -> void:
    position = Vector2(330,649)
    size = Vector2(620,52)
    mouse_filter = MOUSE_FILTER_PASS
    tooltip_text = " "


func _width() -> float:
    return minf(170.0,size.x/maxi(1,keys.size()))


func _get_tooltip(at: Vector2) -> String:
    var i := floori((at.x-size.x*0.5)/_width()+keys.size()*0.5)
    if i < 0 or i >= keys.size():
        return ""
    var id := keys[i]
    var label := "%s   %d" % [tr(Materials.TYPES[id].title),amounts[i]]
    if rates.has(id):
        label += tr("   •   +%d/мин") % rates[id]
    return label


func refresh(wallet: Dictionary) -> void:
    if wallet == previous:
        return
    keys.clear()
    amounts.clear()
    for id: String in Materials.TYPES:
        if wallet.has(id):
            keys.append(id)
            amounts.append(wallet[id])
            if wallet[id] > previous.get(id,0):
                pulse[id] = 0.32
    previous = wallet.duplicate()
    queue_redraw()


func _draw() -> void:
    if keys.is_empty():
        return
    var width := _width()
    var start := (size.x-width*keys.size())/2
    var rail := UI.panel(Color("221831"),Color("705587"),16)
    rail.set_border_width_all(3)
    rail.shadow_color = Color("180f2bc7")
    rail.shadow_offset = Vector2(0,3)
    rail.shadow_size = 3
    draw_style_box(rail,Rect2(start,0,width*keys.size(),size.y))
    for i in keys.size():
        var info: Dictionary = Materials.TYPES[keys[i]]
        var hue := Color(info.tint)
        var x := start + width*i
        if i:
            draw_line(Vector2(x,13),Vector2(x,39),Color("5a446d"),2)
        var font := ThemeDB.fallback_font
        var value := str(amounts[i])
        if keys.size() <= 3:
            var named := "%s  %s" % [tr(info.title),value]
            if font.get_string_size(named,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x <= width-52:
                value = named
        var pixels := 18
        while pixels > 11 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x > width-46:
            pixels -= 1
        var length := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
        var p := Vector2(roundf(x+(width-length)*0.5-11),26)
        var flash: float = pulse.get(keys[i],0.0)*3
        if flash > 0:
            draw_arc(p,10+9*(1-flash),0,TAU,16,Color(hue,flash),2)
        draw_set_transform(p,0,Vector2.ONE*(1.0+flash*0.15))
        _icon(keys[i],hue)
        draw_set_transform(Vector2.ZERO)
        draw_string(font,p+Vector2(22,6),value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,hue)


func _icon(id: String, tint: Color) -> void:
    match id:
        "scrap":
            draw_arc(Vector2.ZERO,7,0,TAU,6,tint,6)
            draw_line(Vector2(-6,6),Vector2(6,-6),UI.PAPER,2)
        "bio":
            draw_circle(Vector2.ZERO,9,tint)
            draw_circle(Vector2(2,1),5,UI.INK)
            draw_circle(Vector2(4,-2),2,UI.PAPER)
        "shell":
            for j in 3:
                var y := -8+6*j
                draw_polyline([Vector2(-9,y),Vector2(0,y+5),Vector2(9,y)],tint,3)
        "ion":
            draw_colored_polygon([Vector2(6,-12),Vector2(-9,2),Vector2(-1,2),Vector2(-4,12),Vector2(9,-3),Vector2(2,-3)],tint)
        "core":
            draw_arc(Vector2.ZERO,10,0,TAU,8,tint,2)
            draw_circle(Vector2.ZERO,6,UI.PAPER)
