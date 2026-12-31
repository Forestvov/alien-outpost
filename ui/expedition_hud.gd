extends Control

const Hud := preload("res://ui/hud.gd")
const UI := preload("res://ui/palette.gd")
const Migration := preload("res://expedition/migration.gd")
const INK := Color("180f2b")
const NIGHT := Color("271d40")
const LIME := Color("caff58")
const PEACH := Color("ffbf64")
const ROSE := Color("ff7191")
const EDGE := Color("705587")

enum Icon { TREE, WAVE, TOOLS, SPEED, PULSE }
var drawer := Panel.new()
var dock := Control.new()
var tools: Button
var research: Button
var alert: Label
var notice: Label
var hull := Control.new()
var meter: ProgressBar
var toast_time := 0.0
var urgent := false
var module_count := 0
var pending: Button
var pulse: Button
var toggles: Array[Button] = []
var speed: Button
var wave: Button
var kit: Label
var cores: Button
var journal: Button
var bold := FontVariation.new()


func install(hud: Hud, challenge: Callable, cycle: Callable, book: Callable, permanent: Callable) -> void:
    hud.get_node("Layout").add_child(self)
    mouse_filter = MOUSE_FILTER_IGNORE
    size = Vector2(1280,720)
    bold.base_font = ThemeDB.fallback_font
    bold.variation_embolden = 0.85
    hud.get_node("Layout/Stats").hide()
    hud.get_node("Layout/Actions").hide()
    hud.expedition = true
    meter = hud.health_meter
    add_child(hull)
    hull.position = Vector2(20,18)
    hull.size = Vector2(166,50)
    hull.tooltip_text = tr("Прочность корпуса")
    hull.draw.connect(_hull)
    meter.value_changed.connect(func(_value: float) -> void: hull.queue_redraw())
    meter.changed.connect(hull.queue_redraw)
    speed = UI.button(self,Rect2(194,18,85,50),"×1",UI.MINT,cycle)
    _command(speed,Icon.SPEED,NIGHT,"")
    speed.tooltip_text = tr("Темп ×1   [F]")
    wave = UI.button(self,Rect2(1038,18,222,50),"",PEACH,challenge)
    _command(wave,Icon.WAVE,PEACH,"W")
    kit = _banner(Rect2(1054,77,206,32),UI.MINT)
    kit.text = tr("Улучшение   ×1")
    kit.tooltip_text = tr("Выбери турель. Следующее ручное улучшение бесплатно до конца цикла.")
    kit.mouse_filter = MOUSE_FILTER_STOP
    hud.boss_bar.position = Vector2(466,23)
    hud.telegraph.position = Vector2(360,73)
    alert = _banner(Rect2(309,21,662,42),PEACH)
    alert.hide()
    notice = _banner(Rect2(327,21,626,42),UI.PAPER)
    notice.hide()
    hud.status_requested.connect(_notify)
    add_child(dock)
    dock.mouse_filter = MOUSE_FILTER_IGNORE
    dock.size = size
    research = hud.get_node("%Research")
    _move(research,dock,Rect2(20,649,207,52))
    research.text = tr("Технологии")
    _command(research,Icon.TREE,LIME,"T")
    tools = UI.button(dock,Rect2(235,649,54,52),"",NIGHT,_toggle)
    tools.tooltip_text = tr("Системы корабля")
    _command(tools,Icon.TOOLS,NIGHT,"")
    _move(hud.lure,dock,Rect2(1176,649,84,52))
    hud.update_lure(0)
    _chip(hud.lure,ROSE)
    pulse = hud.get_node("%Pulse")
    _move(pulse,dock,Rect2(1085,649,83,52))
    _command(pulse,Icon.PULSE,UI.MINT,"")
    hud.display_pulse(0)
    pulse.tooltip_text = tr("Импульс [Q]")
    pending = UI.button(dock,Rect2(1085,649,83,52),"",PEACH,hud.modules_requested.emit)
    _chip(pending,PEACH)
    pending.tooltip_text = tr("Модули [M]")
    pending.draw.connect(Hud.Deck._symbol.bind(pending,Hud.Deck.Symbol.CHIP))
    pending.hide()
    dock.add_child(drawer)
    drawer.position = Vector2(20,343)
    drawer.size = Vector2(269,296)
    drawer.add_theme_stylebox_override("panel",_plate(NIGHT,EDGE))
    drawer.hide()
    hud.lab_button.set_meta("species_chart",true)
    hud.lab_button.text = tr("Виды   [B]")
    hud.lab_button.tooltip_text = tr("Открыть популяцию в дереве технологий")
    journal = UI.button(drawer,Rect2(),"Журнал  [J]",UI.PAPER,book)
    cores = UI.button(drawer,Rect2(),"Ядра  [K]",UI.MINT,permanent)
    var row := 0
    for button: Button in [hud.lab_button,hud.modules,hud.guide_button,journal,cores]:
        _move(button,drawer,Rect2(13,13+row*44,243,37))
        button.alignment = HORIZONTAL_ALIGNMENT_CENTER
        if button == journal or button == cores:
            Hud.Deck.button(button,UI.MINT if button == cores else UI.PAPER,false)
        row += 1
    toggles = [hud.sound,hud.motion]
    _move(hud.sound,drawer,Rect2(13,239,115,40))
    _move(hud.motion,drawer,Rect2(137,239,119,40))
    for i in hud.pads.size():
        var pad := hud.pads[i]
        _move(pad,self,Rect2(Hud.Defenses.PADS[i]-Vector2(39,44),Vector2(78,75)))
        for state: String in ["normal","hover","pressed","disabled"]:
            pad.add_theme_stylebox_override(state,StyleBoxEmpty.new())
        for state: String in ["font_color","font_hover_color","font_pressed_color"]:
            pad.add_theme_color_override(state,Color.TRANSPARENT)
        pad.draw.connect(_socket.bind(pad,i))
        pad.mouse_entered.connect(pad.queue_redraw)
        pad.mouse_exited.connect(pad.queue_redraw)
    dock.move_to_front()


func _move(item: Button, parent: Control, rect: Rect2) -> void:
    if item.get_parent() != parent:
        item.reparent(parent,false)
    item.clip_text = true
    item.custom_minimum_size = Vector2.ZERO
    item.focus_mode = FOCUS_NONE
    item.position = rect.position
    item.size = rect.size


func _plate(tint: Color, rim: Color) -> StyleBoxFlat:
    var box := UI.panel(tint,INK,16)
    box.set_border_width_all(3)
    box.shadow_size = 3
    box.shadow_offset = Vector2(0,3)
    box.shadow_color = Color(INK,0.78)
    box.border_color = rim
    return box


func _command(item: Button, icon: Icon, tint: Color, key: String) -> void:
    var dark := tint == NIGHT
    var colors := [tint,tint.lightened(0.18),tint.darkened(0.12),NIGHT]
    var i := 0
    for state: String in ["normal","hover","pressed","disabled"]:
        var box := _plate(colors[i],EDGE if dark or i == 3 else INK)
        box.content_margin_left = 4 if icon == Icon.TOOLS else 40
        box.content_margin_right = 10 if key.is_empty() or i == 3 else 40
        item.add_theme_stylebox_override(state,box)
        i += 1
    for state: String in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color"]:
        item.add_theme_color_override(state,UI.PAPER if dark else INK)
    item.add_theme_color_override("font_disabled_color",UI.PAPER)
    item.add_theme_font_override("font",bold)
    item.add_theme_font_size_override("font_size",17)
    item.clip_text = true
    item.draw.connect(_icon.bind(item,icon,key))


func _chip(button: Button, tint: Color) -> void:
    Hud.Deck.button(button,tint)
    button.alignment = HORIZONTAL_ALIGNMENT_CENTER
    button.add_theme_font_override("font",bold)
    button.add_theme_font_size_override("font_size",15)
    for state: String in ["normal","hover","pressed","disabled"]:
        var box := button.get_theme_stylebox(state) as StyleBoxFlat
        box.content_margin_left = 31
        box.content_margin_right = 4
        box.set_corner_radius_all(16)
        box.set_border_width_all(3)
        if state == "disabled":
            box.bg_color = Color("84648b")


func _icon(button: Button, icon: Icon, key: String) -> void:
    var ink := UI.MINT if icon in [Icon.TOOLS,Icon.SPEED] or button.disabled else INK
    var y := button.size.y*0.5
    if not key.is_empty() and not button.disabled:
        var x := button.size.x-38
        button.draw_style_box(UI.panel(Color(INK,0.13),Color(INK,0.4),7),Rect2(x,y-12,25,24))
        button.draw_string(bold,Vector2(x,y+5),key,HORIZONTAL_ALIGNMENT_CENTER,25,14,ink)
    button.draw_set_transform(Vector2(26,y))
    match icon:
        Icon.TREE:
            for p: Vector2 in [Vector2(-9,-7),Vector2(9,-7),Vector2(0,9)]:
                button.draw_line(Vector2.ZERO,p,ink,3,true)
                button.draw_circle(p,4.6,ink,true,-1,true)
                button.draw_circle(p,1.8,UI.PAPER)
        Icon.WAVE:
            for j in [-5,4]:
                button.draw_polyline([Vector2(j-4,-9),Vector2(j+4,0),Vector2(j-4,9)],ink,4,true)
        Icon.TOOLS:
            for i in 4:
                var p := Vector2(-11+(i%2)*13,-11+int(i/2)*13)
                button.draw_style_box(UI.panel(ink,ink,3),Rect2(p,Vector2(9,9)))
        Icon.SPEED:
            for i in 2:
                var p := Vector2(-11+i*10,0)
                button.draw_colored_polygon([p+Vector2(0,-8),p+Vector2(10,0),p+Vector2(0,8)],ink)
        Icon.PULSE:
            button.draw_arc(Vector2.ZERO,11,0,TAU,24,ink,2,true)
            button.draw_colored_polygon([Vector2(3,-9),Vector2(-6,2),Vector2(0,2),Vector2(-3,9),Vector2(6,-2),Vector2(1,-2)],ink)
    button.draw_set_transform(Vector2.ZERO)


func _hull() -> void:
    var tint := ROSE if meter.ratio <= 0.3 else UI.MINT
    hull.draw_style_box(_plate(NIGHT,EDGE),Rect2(Vector2.ZERO,hull.size))
    hull.draw_set_transform(Vector2(27,25))
    hull.draw_colored_polygon([Vector2(-13,-10),Vector2(0,-14),Vector2(13,-10),Vector2(11,5),Vector2(0,15),Vector2(-11,5)],tint)
    hull.draw_line(Vector2(-7,-1),Vector2(7,-1),INK,4)
    hull.draw_line(Vector2(0,-8),Vector2(0,6),INK,4)
    hull.draw_set_transform(Vector2.ZERO)
    hull.draw_string(bold,Vector2(49,33),str(int(meter.value)),HORIZONTAL_ALIGNMENT_RIGHT,45,22,tint)
    hull.draw_string(bold,Vector2(98,32),"/ %d" % int(meter.max_value),HORIZONTAL_ALIGNMENT_LEFT,61,17,Color("d8cde6"))


func _socket(pad: Button, index: int) -> void:
    var hot := pad.is_hovered()
    var empty := pad.text.begins_with("+")
    var ready := pad.text == "III +"
    var tint := PEACH if ready else UI.MINT
    var p := Vector2(39,36)
    if hot:
        pad.draw_set_transform(p,0,Vector2(1,0.52))
        pad.draw_arc(Vector2.ZERO,46,0,TAU,40,tint,3,true)
        pad.draw_set_transform(Vector2.ZERO)
    if empty:
        pad.draw_circle(p,15,INK,true,-1,true)
        pad.draw_circle(p,12,tint if hot else NIGHT,true,-1,true)
        var mark := INK if hot else tint
        pad.draw_line(p-Vector2(7,0),p+Vector2(7,0),mark,4)
        pad.draw_line(p-Vector2(0,7),p+Vector2(0,7),mark,4)
    if hot or ready:
        var title := str(index+1) if empty else pad.text.trim_prefix("↑ ")
        pad.draw_style_box(UI.panel(PEACH if ready else INK,INK,8),Rect2(19,57,40,20))
        pad.draw_string(bold,Vector2(19,72),title,HORIZONTAL_ALIGNMENT_CENTER,40,13,INK if ready else UI.PAPER)


func _banner(rect: Rect2, tint: Color) -> Label:
    var label := UI.label(self,rect,"",16,tint)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.mouse_filter = MOUSE_FILTER_IGNORE
    label.add_theme_stylebox_override("normal",_plate(NIGHT,INK))
    return label


func _notify(text: String, warning: bool) -> void:
    urgent = warning
    notice.text = text
    notice.add_theme_color_override("font_color",ROSE if warning else UI.PAPER)
    var pixels := 16
    while pixels > 11 and ThemeDB.fallback_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x > 598:
        pixels -= 1
    notice.add_theme_font_size_override("font_size",pixels)
    toast_time = 4.5
    notice.modulate.a = 1.0
    notice.show()


func advance(delta: float, migration: Migration, boss: bool) -> void:
    alert.visible = migration.current >= 0
    if alert.visible:
        var id := migration.current
        alert.text = "%s   •   %s   /   %d" % [tr(Migration.TITLES[id]),tr(Migration.HINTS[id]),ceili(migration.remaining)]
    if toast_time > 0:
        toast_time = maxf(0,toast_time-delta)
        notice.position.y = 76 if alert.visible else 21
        notice.visible = toast_time > 0 and not boss and (not alert.visible or urgent)
        notice.modulate.a = minf(1,toast_time*3)


func refresh(permanent: bool, count: int) -> void:
    if cores.visible != permanent:
        cores.visible = permanent
        drawer.size.y = 296 if permanent else 252
        drawer.position.y = 639-drawer.size.y
        for button in toggles:
            button.position.y = 239 if permanent else 195
    if count != module_count:
        module_count = count
        pending.visible = count > 0
        pulse.position.x = 994 if count else 1085
        pending.text = "+%d" % count
        pending.tooltip_text = tr("Модули  [M]   +%d") % count


func _toggle() -> void:
    drawer.visible = not drawer.visible


func _input(event: InputEvent) -> void:
    if not drawer.visible:
        return
    if event is InputEventMouseButton and event.pressed and not tools.get_global_rect().has_point(event.position):
        if not drawer.get_global_rect().has_point(event.position):
            drawer.hide()
    elif event is InputEventKey and event.pressed:
        drawer.hide()
        if event.physical_keycode == KEY_ESCAPE:
            get_viewport().set_input_as_handled()
