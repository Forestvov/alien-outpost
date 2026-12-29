extends Control

const UI := preload("res://ui/palette.gd")
const Materials := preload("res://data/expedition/materials.gd")
var keys: Array[String] = []
var amounts: Array[int] = []


func _ready() -> void:
    position = Vector2(163,632)
    size = Vector2(954,40)
    mouse_filter = MOUSE_FILTER_IGNORE


func refresh(wallet: Dictionary) -> void:
    keys.clear()
    amounts.clear()
    for id: String in Materials.TYPES:
        if wallet.has(id):
            keys.append(id)
            amounts.append(wallet[id])
    queue_redraw()


func _draw() -> void:
    var width := minf(188, size.x / maxi(1,keys.size()))
    var start := (size.x-width*keys.size())/2
    for i in keys.size():
        var material_info: Dictionary = Materials.TYPES[keys[i]]
        var hue := Color(material_info.tint)
        var x := start + width*i
        draw_style_box(UI.panel(UI.INK,hue.darkened(0.35),12),Rect2(x+2,1,width-4,38))
        var p := Vector2(x+23,20)
        var sides := 4+i
        var gem := PackedVector2Array()
        for j in sides:
            gem.append(p + Vector2.from_angle(j*TAU/sides-PI/2)*10)
        draw_colored_polygon(gem,hue)
        draw_line(p+Vector2(-4,0),p+Vector2(0,-5),UI.PAPER,2,true)
        var text := "%s  %d" % [tr(material_info.title),amounts[i]]
        var font := ThemeDB.fallback_font
        var pixels := 16
        while pixels > 11 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x > width-46:
            pixels -= 1
        draw_string(font,Vector2(x+40,26),text,HORIZONTAL_ALIGNMENT_LEFT,width-45,pixels,hue)
