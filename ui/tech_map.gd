extends Control

const UI := preload("res://ui/palette.gd")
const Growth := preload("res://expedition/growth.gd")
const Book := Growth.Book
const Materials := preload("res://data/expedition/materials.gd")
const CENTERS := [Vector2(0,-730), Vector2(940,-312), Vector2(570,450),
    Vector2(-570,450), Vector2(-940,-312), Vector2(0,1120)]
const AREA := Rect2(27,128,834,547)
signal buy(id: String)
signal adjusted(id: String, delta: int)
const Population := preload("res://expedition/population.gd")
var lower: Button
var raise: Button
var setting: Label
var tree: Growth
var wallet: Growth.Wallet
var cleared := 0
var permanent := false
var focus := ""
var branch := 0
var zoom := 1.0
var pan := Vector2.ZERO
var positions: Dictionary[String,Vector2] = {}
var tabs: Array[Button] = []
var details: Label
var heading: Label
var price: Label
var order: Button
var stock: Label
var sheet: Control
var drag := false
var origin := Vector2.ZERO
var moved := false
var need: Button


func _ready() -> void:
    size = Vector2(1280,720)
    UI.label(self,Rect2(32,14,350,48),"КАРТА ТЕХНОЛОГИЙ",24,UI.PAPER)
    stock = UI.label(self,Rect2(342,14,775,48),"",16,UI.GOLD)
    UI.button(self,Rect2(1112,16,136,42),"Назад  [Esc]",UI.PAPER,hide)
    for i in Book.BRANCHES.size():
        tabs.append(UI.button(self,Rect2(29+i*174,74,164,40),Book.BRANCHES[i],Book.COLORS[i],_center.bind(i)))
    UI.button(self,Rect2(1072,74,53,40),"−",UI.PAPER,_zoom.bind(0.8, AREA.size/2))
    UI.button(self,Rect2(1130,74,53,40),"+",UI.PAPER,_zoom.bind(1.25, AREA.size/2))
    UI.button(self,Rect2(1188,74,60,40),"Все",UI.GOLD,_overview)
    sheet = Control.new()
    sheet.position = AREA.position
    sheet.size = AREA.size
    sheet.clip_contents = true
    add_child(sheet)
    sheet.draw.connect(_map)
    sheet.gui_input.connect(_input_map)
    heading = UI.label(self,Rect2(907,156,314,52),"",24,UI.PAPER)
    details = UI.label(self,Rect2(907,217,310,175),"",18,UI.PAPER)
    price = UI.label(self,Rect2(907,395,314,102),"",17,UI.GOLD)
    for label: Label in [details,price]:
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    details.add_theme_font_size_override("font_size",16)
    price.add_theme_font_size_override("font_size",15)
    lower = UI.button(self,Rect2(907,507,55,44),"−",UI.PAPER,_adjust.bind(-1))
    raise = UI.button(self,Rect2(1163,507,55,44),"+",UI.MINT,_adjust.bind(1))
    setting = UI.label(self,Rect2(964,507,197,44),"",16,UI.MINT)
    setting.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    need = UI.button(self,Rect2(907,507,311,45),"",UI.PAPER,_jump)
    order = UI.button(self,Rect2(907,568,311,65),"",UI.MINT,_purchase)
    UI.label(self,Rect2(29,678,1100,32),"Колесо • масштаб     /     Перетаскивание • обзор     /     Выбери узел для изучения",15,UI.PAPER)
    hide()


func open(data: Growth, funds: Growth.Wallet, wave: int, cores: bool = false) -> void:
    tree = data
    wallet = funds
    cleared = wave
    permanent = cores
    if positions.is_empty():
        var counts := [0,0,0,0,0,0]
        for plan: Book.Plan in tree.book.plans.values():
            var j: int = counts[plan.branch]
            counts[plan.branch] += 1
            positions[plan.id] = CENTERS[plan.branch] + Vector2((j%4-1.5)*191,(int(j/4)-1.5)*113+19)
    for i in tabs.size():
        tabs[i].visible = (i == 5) == permanent
    drag = false
    show()
    _center(5 if permanent else 0)


func _center(index: int) -> void:
    branch = index
    zoom = 1.0
    pan = -CENTERS[index]
    for plan: Book.Plan in tree.book.plans.values():
        if plan.branch == index and (index != 0 or plan.id == "runner"):
            focus = plan.id
            break
    refresh()


func _overview() -> void:
    zoom = 0.26 if not permanent else 0.83
    pan = Vector2(0,36) if not permanent else -CENTERS[5]*zoom
    sheet.queue_redraw()


func _zoom(factor: float, point: Vector2) -> void:
    var previous := zoom
    zoom = clampf(zoom*factor,0.22,1.65)
    var delta := point - AREA.size/2
    pan = delta - (delta-pan)*zoom/previous
    sheet.queue_redraw()


func _jump() -> void:
    var id := focus
    for parent in tree.book.plans[id].needs:
        if tree.level(parent) == 0:
            _center(tree.book.plans[parent].branch)
            focus = parent
            refresh()
            return


func _adjust(step: int) -> void:
    adjusted.emit(focus,step)


func _purchase() -> void:
    buy.emit(focus)


func refresh() -> void:
    var plan := tree.book.plans[focus]
    branch = plan.branch
    for i in tabs.size():
        UI.paint(tabs[i],Book.COLORS[i],i == branch)
    stock.text = Materials.format_cost(wallet.balances).replace("  +  ","    •    ")
    var n := tree.level(focus)
    var lock := tree.lock(plan,cleared)
    var cost := plan.cost(n)
    heading.text = tr(plan.title)
    heading.modulate = Book.COLORS[branch]
    var stage := tr("Уровень %d / %d") % [n,plan.cap]
    if n < plan.cap:
        stage += tr("    →    %d") % (n+1)
    details.text = stage + "\n\n" + tr(plan.effect)
    if n < plan.cap:
        var effect := _value(focus,n)
        if effect:
            details.text += "\n" + tr("Эффект   %s  →  %s") % [effect,_value(focus,n+1)]
    var deps := PackedStringArray()
    for parent in plan.needs:
        deps.append(("✓ " if tree.level(parent) else "○ ") + tr(tree.book.plans[parent].title))
    if plan.wave:
        deps.append(tr("Волна %d") % plan.wave)
    price.text = ("  •  ".join(deps) + "\n\n" if deps else "") + (Materials.format_cost(cost, wallet.balances) if n < plan.cap else "")
    need.visible = n < plan.cap and plan.needs.size() > 0 and not lock.is_empty() and plan.wave <= cleared and plan.prestige <= tree.prestige
    need.text = tr("Перейти к условию   →")
    var control := branch == 0 and tree.limit(focus) > 0 and focus != "rare"
    lower.visible = control
    raise.visible = control
    setting.visible = control
    if control:
        var active := tree.active(focus)
        var prefix := tr("Вес") if focus in Population.IDS else tr("Активно")
        setting.text = "%s   %d / %d" % [prefix,active,tree.limit(focus)]
        lower.disabled = active == 0
        raise.disabled = active == tree.limit(focus)
    order.text = lock if lock else (tr("Изучить   +") if wallet.covers(cost) else tr("Нужно больше ресурсов"))
    order.disabled = not lock.is_empty() or not wallet.covers(cost)
    sheet.queue_redraw()


func _input_map(event: InputEvent) -> void:
    if event is InputEventMouseMotion and drag:
        pan += event.relative
        moved = moved or event.position.distance_to(origin) > 5
        sheet.queue_redraw()
    elif event is InputEventMouseButton:
        if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            _zoom(1.14 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1/1.14,event.position)
        if event.button_index == MOUSE_BUTTON_LEFT:
            drag = event.pressed
            if drag:
                moved = false
                origin = event.position
            elif not moved:
                var pos: Vector2 = (event.position - AREA.size/2 - pan)/zoom
                for id in positions:
                    var plan := tree.book.plans[id]
                    if (plan.branch == 5) != permanent:
                        continue
                    if Rect2(positions[id]-Vector2(86,36),Vector2(172,88)).has_point(pos):
                        focus = id
                        if zoom < 0.61:
                            _center(plan.branch)
                            focus = id
                        refresh()
                        return


func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("100c20fa"))
    draw_style_box(UI.panel(Color("191528"),Color("614578"),16),AREA.grow(2))
    draw_style_box(UI.panel(UI.INK,Color("947ead"),18),Rect2(878,126,370,552))


func _map() -> void:
    if not tree:
        return
    var font := ThemeDB.fallback_font
    var mid := AREA.size/2 + pan
    sheet.draw_set_transform(mid,0,Vector2.ONE*zoom)
    if not permanent:
        sheet.draw_circle(Vector2.ZERO,62,UI.GOLD)
        sheet.draw_circle(Vector2.ZERO,51,UI.INK)
        sheet.draw_string(font,Vector2(-55,9),"ЯДРО",HORIZONTAL_ALIGNMENT_CENTER,110,24,UI.GOLD)
    for i in CENTERS.size():
        if (i == 5) != permanent:
            continue
        var hub: Vector2 = CENTERS[i] + Vector2(0,-235)
        var hue: Color = Book.COLORS[i]
        if not permanent:
            sheet.draw_line(Vector2.ZERO,hub,Color(hue,0.32 if zoom < 0.65 else 0.09),4,true)
        sheet.draw_string(font,hub+Vector2(-176,0),tr(Book.BRANCHES[i]).to_upper(),HORIZONTAL_ALIGNMENT_CENTER,352,20,hue)
    for id in positions:
        var plan := tree.book.plans[id]
        if (plan.branch == 5) != permanent:
            continue
        var hue: Color = Book.COLORS[plan.branch]
        var start := positions[id]
        var alpha := 0.9 if focus == id else 0.24
        if plan.needs.is_empty():
            sheet.draw_line(start,CENTERS[plan.branch]+Vector2(0,-229),Color(hue,alpha),2,true)
        for parent in plan.needs:
            if tree.book.plans[parent].branch == plan.branch or focus == id or zoom < 0.45:
                sheet.draw_line(start,positions[parent],Color(hue,alpha),3,true)
    for id in positions:
        var plan := tree.book.plans[id]
        if (plan.branch == 5) != permanent:
            continue
        var p := positions[id]
        var n := tree.level(id)
        var hue: Color = Book.COLORS[plan.branch]
        var eligible := tree.lock(plan,cleared).is_empty()
        var tint := hue if eligible or n else Color("968aaa")
        if zoom < 0.61:
            sheet.draw_circle(p,30,tint)
            continue
        var box := Rect2(p-Vector2(85,33),Vector2(170,75))
        sheet.draw_style_box(UI.panel(UI.INK.lerp(hue,0.19 if n else 0.04),tint,14),box)
        if focus == id:
            sheet.draw_style_box(UI.panel(Color.TRANSPARENT,UI.PAPER,17),box.grow(4))
        sheet.draw_string(font,p+Vector2(-81,-6),tr(plan.title),HORIZONTAL_ALIGNMENT_CENTER,162,16,tint)
        sheet.draw_string(font,p+Vector2(-40,25),"%d / %d" % [n,plan.cap],HORIZONTAL_ALIGNMENT_CENTER,80,15,UI.PAPER)
        var badge := p+Vector2(-55,18)
        var sides := 3 + plan.branch
        for j in sides:
            var a := Vector2.from_angle(TAU*j/sides-PI/2)
            var b := Vector2.from_angle(TAU*(j+1)/sides-PI/2)
            sheet.draw_line(badge+9*a,badge+9*b,tint,2,true)
        if eligible and wallet.covers(plan.cost(n)):
            sheet.draw_circle(p+Vector2(56,18),5,UI.MINT)
    sheet.draw_set_transform(Vector2.ZERO)


func _value(id: String, n: int) -> String:
    if id in ["runner","medic","shell","brood","blink","spitter","crawler"]:
        return tr("вес %d") % (n + int(id == "crawler"))
    match id:
        "pace": return "%.2f с" % (3.0 / (1 + 0.24*n))
        "limit": return str(12+12*n)
        "group": return str(1+n)
        "plating": return "%d ОЗ" % (100+20*n)
        "scope": return "+%d" % (35*n)
        "slots": return str(mini(12,6+2*n+tree.level("dock")))
        "salvage","culture","mill","coil","recycle","cannon","lethal","resonance","forge","reactor_gun","wing","dock":
            return "+%d" % n
        "elite","double": return "%d%%" % (4*n)
        "drive": return "+%d%%" % (10*n)
        "keen": return "+%d%%" % (5*n)
        "yield": return "+%d%%" % (12*n)
        "bonus": return "+%d%%" % (6*n)
        "rare": return "+%d%%" % (30*n)
        "engine": return "+%d%%" % (8*n)
        "repair_drone": return "+%d ОЗ" % (3*n)
        "bulk": return "+%d%% ОЗ" % (50*n)
        "chainpay": return "+%d" % (8*n)
        "cargo_hold": return "+%d" % (60*n)
    return ""
