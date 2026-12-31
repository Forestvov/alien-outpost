extends Control

const UI := preload("res://ui/palette.gd")
const Growth := preload("res://expedition/growth.gd")
const Book := Growth.Book
const Economy := preload("res://expedition/economy.gd")
const Materials := Economy.Materials
const Icons := preload("res://ui/tech_icons.gd")
const AREA := Rect2(27,132,834,484)
static var frame_shape := PackedVector2Array([Vector2(-24,-34),Vector2(24,-34),Vector2(35,-23),Vector2(35,23),
    Vector2(24,34),Vector2(-24,34),Vector2(-35,23),Vector2(-35,-23),Vector2(-24,-34)])
signal buy(id: String, count: int)
const Population := preload("res://expedition/population.gd")
var population := Population.new()
const Protocols := preload("res://expedition/protocols.gd")
var protocols: Protocols
var bar := preload("res://ui/protocol_bar.gd").new()
var controls := preload("res://ui/population.gd").new()
var amounts: Array[Button] = []
var quantity := 1
var previous_focus := ""
var quoted := 0
var tree: Growth
var wallet: Growth.Wallet
var cleared := 0
var permanent := false
var focus := ""
var branch := 0
var zoom := 1.0
var pan := Vector2.ZERO
var positions: Dictionary[String,Vector2] = {}
var motion := true
var fresh: Array[String] = []
var progress := 1.0
var category: Label
var count: Label
var title: Label
var preview: Label
var details: Label
var heading: Label
var price: Label
var order: Button
var stock: Label
var income: Label
var rates: Dictionary[String,float] = {}
var sheet: Control
var drag := false
var origin := Vector2.ZERO
var moved := false
var need: Button


func _ready() -> void:
    size = Vector2(1280,720)
    title = UI.label(self,Rect2(32,14,310,48),"",24,UI.PAPER)
    stock = UI.label(self,Rect2(352,7,741,32),"",16,UI.GOLD)
    income = UI.label(self,Rect2(352,39,741,31),"",15,UI.MINT)
    UI.button(self,Rect2(1112,16,136,42),"Назад  [Esc]",UI.PAPER,hide)
    sheet = Control.new()
    sheet.position = AREA.position
    sheet.size = AREA.size
    sheet.clip_contents = true
    add_child(sheet)
    sheet.draw.connect(_map)
    sheet.gui_input.connect(_input_map)
    count = UI.label(self,Rect2(32,88,190,31),"",14,UI.MINT)
    UI.label(self,Rect2(197,86,190,36),"Колесо • масштаб",14,Color("c5aecf"))
    count.mouse_filter = MOUSE_FILTER_IGNORE
    UI.button(self,Rect2(584,86,83,36),"Центр",UI.PAPER,_center)
    UI.button(self,Rect2(674,86,75,36),"Обзор",UI.GOLD,_overview)
    UI.button(self,Rect2(757,86,42,36),"−",UI.PAPER,_zoom.bind(0.8, AREA.size/2))
    UI.button(self,Rect2(806,86,42,36),"+",UI.PAPER,_zoom.bind(1.25, AREA.size/2))
    category = UI.label(self,Rect2(982,111,250,27),"",14,UI.PAPER)
    heading = UI.label(self,Rect2(982,135,257,43),"",22,UI.PAPER)
    preview = UI.label(self,Rect2(907,334,315,65),"",16,UI.MINT)
    preview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    details = UI.label(self,Rect2(907,193,310,145),"",18,UI.PAPER)
    price = UI.label(self,Rect2(907,409,314,97),"",17,UI.GOLD)
    for label: Label in [details,price]:
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
    details.add_theme_font_size_override("font_size",16)
    price.add_theme_font_size_override("font_size",15)
    for i in 3:
        amounts.append(UI.button(self,Rect2(907+106*i,510,99,42),["×1","×5",tr("Макс.")][i],
            UI.GOLD,_amount.bind([1,5,999][i])))
    need = UI.button(self,Rect2(907,507,311,45),"",UI.PAPER,_jump)
    order = UI.button(self,Rect2(907,568,311,65),"",UI.MINT,_purchase)
    UI.label(self,Rect2(907,637,315,24),"Купленные ранги нельзя снизить",14,Color("d4b8db"))
    add_child(bar)
    add_child(controls)
    controls.selected.connect(select_species)
    set_process(false)
    hide()


func open(data: Growth, funds: Growth.Wallet, wave: int, cores: bool = false) -> void:
    quantity = 1
    tree = data
    wallet = funds
    cleared = wave
    if cores != permanent or not positions.has(focus) or not tree.discovered.has(focus):
        focus = "forge" if cores else "runner"
        zoom = 1.0
        pan = Vector2.ZERO
    permanent = cores
    title.text = tr("ЯДРА ПРЕСТИЖА") if cores else tr("КАРТА ТЕХНОЛОГИЙ")
    drag = false
    sheet.tooltip_text = ""
    positions.clear()
    show()
    refresh()


func select_species(id: String) -> void:
    if permanent or not positions.has(id):
        return
    focus = id
    zoom = 1.0
    pan = -positions[id]
    refresh()


func _center() -> void:
    zoom = 1.0
    pan = Vector2.ZERO
    sheet.queue_redraw()


func _overview() -> void:
    var bounds := Rect2(Vector2.ZERO,Vector2.ZERO)
    for point in positions.values():
        bounds = bounds.expand(point)
    bounds = bounds.grow(85)
    zoom = minf(1.0,minf(AREA.size.x / bounds.size.x,AREA.size.y / bounds.size.y))
    pan = -bounds.get_center()*zoom
    sheet.queue_redraw()


func _process(delta: float) -> void:
    progress = minf(1.0, progress + delta / 0.48)
    sheet.queue_redraw()
    if progress >= 1.0:
        set_process(false)


func _zoom(factor: float, point: Vector2) -> void:
    var previous := zoom
    zoom = clampf(zoom*factor,0.22,1.65)
    var delta := point - AREA.size/2
    pan = delta - (delta-pan)*zoom/previous
    sheet.queue_redraw()


func _jump() -> void:
    var id := focus
    for parent in tree.book.plans[id].needs:
        if not tree.level(parent) and positions.has(parent):
            zoom = 1.0
            pan = -positions[parent]
            focus = parent
            refresh()
            return


func _amount(n: int) -> void:
    quantity = n
    refresh()


func _purchase() -> void:
    if quoted:
        buy.emit(focus,quoted)


func refresh() -> void:
    if previous_focus != focus:
        previous_focus = focus
        quantity = 1
    var plan := tree.book.plans[focus]
    branch = plan.branch
    fresh.clear()
    var updating := not positions.is_empty()
    for id in tree.discovered:
        if (tree.book.plans[id].branch == 5) != permanent or positions.has(id):
            continue
        positions[id] = Growth.Routes.point(id)
        if updating:
            fresh.append(id)
    if not fresh.is_empty():
        progress = 0.0 if motion else 1.0
        set_process(motion)
        var bounds := Rect2(positions[focus], Vector2.ZERO)
        for id in fresh:
            bounds = bounds.expand(positions[id])
        bounds = bounds.grow(83)
        if not Rect2(Vector2.ZERO,AREA.size).encloses(Rect2(AREA.size/2 + pan + bounds.position*zoom,bounds.size*zoom)):
            zoom = minf(zoom,minf(AREA.size.x/bounds.size.x,AREA.size.y/bounds.size.y))
            pan = -bounds.get_center()*zoom
    count.text = tr("Открыто узлов   %d") % positions.size()
    controls.visible = not permanent
    bar.visible = permanent
    if permanent:
        bar.refresh(tree,wallet,protocols)
    else:
        controls.refresh(tree,population,cleared,focus)
    category.text = tr(Book.BRANCHES[branch]).to_upper()
    category.modulate = Book.COLORS[branch]
    queue_redraw()
    stock.text = Materials.format_cost(wallet.balances).replace("  +  ","    •    ")
    var flow := PackedStringArray()
    for id: String in Materials.TYPES:
        if wallet.balances.has(id) and not Materials.TYPES[id].permanent:
            flow.append("%s +%.0f" % [tr(Materials.TYPES[id].title),rates.get(id,0.0)])
    income.text = tr("За минуту    ") + "    •    ".join(flow)
    income.tooltip_text = "" if permanent else tr("Валовая добыча за минуту активной игры. Покупки её не уменьшают.")
    if permanent:
        income.text = tr("Охота  •  +1 ядро за 500, 2 500 и 10 000 убийств в цикле")
    var n := tree.level(focus)
    var lock := tree.lock(plan,cleared)
    var offer := tree.quote(focus,wallet,cleared,quantity)
    quoted = offer.count
    var cost := plan.cost(n)
    if quoted:
        cost = offer.cost
    var target := n + maxi(1,quoted)
    heading.text = tr(plan.title)
    heading.modulate = Book.COLORS[branch]
    var stage := tr("Уровень %d / %d") % [n,plan.cap]
    if n < plan.cap:
        stage += tr("    →    %d") % target
    details.text = stage + "\n\n" + tr(plan.effect)
    var current := n
    if branch == 0 and focus != "rare":
        current = tree.active(focus) - int(focus == "crawler")
    var effect := _value(focus,current)
    preview.text = effect
    if n < plan.cap:
        preview.text = "%s   →   %s" % [effect,_value(focus,target)] if effect else tr("Новая способность")
    elif not effect:
        preview.text = tr("Способность активна")
    if focus in ["bulk","yield","salvage","forge"]:
        preview.text = tr("Лупоглаз   •   базовая награда") + "\n" + preview.text
    if not permanent:
        _population_details(plan,stage)
    var deps := PackedStringArray()
    var missing := false
    for parent in plan.needs:
        if positions.has(parent):
            deps.append(("✓ " if tree.level(parent) else "○ ") + tr(tree.book.plans[parent].title))
            missing = missing or not tree.level(parent)
    if plan.wave:
        deps.append(tr("Волна %d") % plan.wave)
    price.text = ("  •  ".join(deps) + "\n\n" if deps else "") + (Materials.format_cost(cost, wallet.balances) if n < plan.cap else "")
    need.visible = n < plan.cap and missing and not lock.is_empty() and plan.wave <= cleared and plan.prestige <= tree.prestige
    need.text = tr("Перейти к условию   →")
    for i in amounts.size():
        amounts[i].visible = not need.visible and n < plan.cap and plan.cap > 1
        UI.paint(amounts[i],UI.GOLD,quantity == [1,5,999][i])
    order.text = lock if lock else (tr("Изучить    +%d") % quoted if quoted else tr("Нужно больше ресурсов"))
    order.disabled = not lock.is_empty() or quoted == 0
    UI.paint(order,UI.MINT,not order.disabled)
    sheet.queue_redraw()


func _scrap(id: String, hp: int, trophy: int) -> int:
    var base := Economy.quantity(id,"scrap",tree,hp,trophy)
    return Economy.payout(base,tree.active("bulk"),tree.level("forge"),tree.level("yield"))


func _population_details(plan: Book.Plan, stage: String) -> void:
    var id := focus
    var rare := false
    var parent := Growth.Routes.parent(focus)
    if parent in Population.IDS and focus in [parent+"_hp",parent+"_pay"]:
        id = parent
    elif focus.ends_with("_pack"):
        id = focus.trim_suffix("_pack")
    elif parent.ends_with("_hp") and Population.RARES.has(parent.trim_suffix("_hp")):
        id = parent.trim_suffix("_hp")
        rare = true
    if not id in Population.IDS:
        return
    var index := Population.IDS.find(id)
    var spec: Population.Fauna.Spec = Population.RARES[id] if rare else Population.Fauna.SPECIES[index]
    var hp := tree.active(id+"_hp")
    var trophy := tree.level(id+"_pay")
    var key := spec.drop_table
    var base := Population.health(spec.health,tree.active("bulk"),hp)
    category.text = tr("РЕДКИЙ ВИД") if rare else tr("ПОПУЛЯЦИЯ")
    if focus != id:
        category.text += "   /   " + tr(tree.book.plans[id].title).to_upper()
    var loot := PackedStringArray()
    for material: String in Materials.DROPS[key]:
        if material == "scrap" or not wallet.balances.has(material):
            continue
        var amount := Economy.quantity(key,material,tree,hp,trophy)
        var odds: float = Materials.DROPS[key][material][1]
        var line := "%s ×%d" % [tr(Materials.TYPES[material].title),amount]
        if odds < 1:
            line += " (%d%%)" % roundi(odds*100)
        loot.append(line)
    var effects := tr(plan.effect)
    if focus == id:
        effects = tr(Population.Fauna.TRAITS[index]) + ". " + tr("+1 вес, +10 целей/мин.")
        if not tree.limit(id):
            effects = tr(plan.effect) + " " + tr("+10 целей/мин.")
    details.text = stage + "\n" + effects + "\n" + tr("База   %d ОЗ   •   %d лома") % [base,_scrap(key,hp,trophy)]
    if not loot.is_empty():
        details.text += "\n" + "   •   ".join(loot)
    if focus == id:
        if preview.text.length() <= 32:
            preview.text = tr("Доля и частота на фарме") + "\n" + preview.text
    elif rare:
        preview.text = tr("Шанс замены на фарме") + "\n" + preview.text


func _input_map(event: InputEvent) -> void:
    if event is InputEventMouseMotion and not drag:
        var target: Vector2 = (event.position - AREA.size/2 - pan) / zoom
        sheet.tooltip_text = ""
        for id in positions:
            if target.distance_squared_to(positions[id]) < 42*42:
                var plan := tree.book.plans[id]
                sheet.tooltip_text = tr("%s   •   %d/%d") % [tr(plan.title),tree.level(id),plan.cap]
                sheet.tooltip_text += "\n" + tr(plan.effect)
                if tree.level(id) < plan.cap:
                    sheet.tooltip_text += "\n" + Materials.format_cost(plan.cost(tree.level(id)),wallet.balances)
                break
        sheet.mouse_default_cursor_shape = CURSOR_POINTING_HAND if sheet.tooltip_text else CURSOR_ARROW
    elif event is InputEventMouseMotion and drag:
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
                    if Rect2(positions[id]-Vector2(55,43),Vector2(110,110)).has_point(pos):
                        focus = id
                        if zoom < 0.7:
                            zoom = 1.0
                            pan = -positions[id]
                        refresh()
                        return


func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("100c20fa"))
    draw_style_box(UI.panel(Color("191528"),Color("614578"),16),AREA.grow(2))
    draw_style_box(UI.panel(UI.INK,Color("756193"),18),Rect2(878,82,370,588))
    if tree:
        var tint: Color = Book.COLORS[branch]
        draw_set_transform(Vector2(936,145),0,Vector2.ONE*1.25)
        Icons.draw(self,focus,tint)
        draw_set_transform(Vector2.ZERO)
        for y in [185,333,400]:
            draw_line(Vector2(905,y),Vector2(1220,y),Color("47385c"),1)


func _value(id: String, n: int) -> String:
    if id in Population.IDS:
        var weight := n + int(id == "crawler")
        var share := Population.share(id,tree,weight)
        var rate := Population.total_size(tree) * 60 / Population.interval(tree,id,weight)
        return tr("%.0f%% • %.1f/мин") % [100*share,rate*share]
    var parent := Growth.Routes.parent(id)
    if parent in Population.IDS and id in [parent+"_hp",parent+"_pay"]:
        var base: int = Population.Fauna.SPECIES[Population.IDS.find(parent)].health
        var hp := n if id.ends_with("_hp") else tree.active(parent+"_hp")
        var trophy := n if id.ends_with("_pay") else tree.level(parent+"_pay")
        var scrap := _scrap(parent,hp,trophy)
        if id.ends_with("_hp"):
            return tr("%d ОЗ • %d лома") % [Population.health(base,tree.active("bulk"),hp),scrap]
        var key: String = Materials.PRIMARY.get(parent,"")
        return tr("%d лома • %d ед.") % [scrap,Economy.quantity(parent,key,tree,hp,trophy)] if key else tr("%d лома") % scrap
    if id.ends_with("_pack"):
        return tr("+%d за стаю") % n
    if id in ["bulk","salvage","yield","forge"]:
        var rank := n if id == "bulk" else tree.active("bulk")
        var scrap := Economy.crawler_preview(tree,id,n)
        var hp := Population.health(Population.Fauna.SPECIES[0].health,rank,tree.active("crawler_hp"))
        return tr("%d ОЗ / %d лома") % [hp,scrap] if id == "bulk" else tr("%d лома") % scrap
    match id:
        "instability": return "%d%%" % roundi(100*Population.INSTABILITY*n)
        "sprout","geode","beacon": return "%d%%" % roundi(100*Population.RARE_CHANCE*n)
        "pace": return "%.2f с" % Population.interval(tree,id,n)
        "limit": return str(Population.capacity(n))
        "group": return str(Population.total_size(tree,id,n))
        "plating": return "%d ОЗ" % (100+20*n)
        "scope": return "+%d" % (35*n)
        "slots": return str(mini(12,6+2*n+tree.level("dock")))
        "magnetism": return tr("радиус %d") % (Materials.MAGNET_RADIUS + n * Materials.MAGNET_STEP) if n else tr("выкл.")
        "recharge": return tr("%d с") % (36-6*n) if n or tree.prestige >= 5 else tr("выкл.")
        "pack": return tr("выборов %d") % n
        "bounty_pay": return "+%d / +%d" % [Materials.ELITE_CONTRACT*n,Materials.BOSS_CONTRACT*n]
        "bounty_core": return "+%d" % (Materials.CORE_BOUNTY*n)
        "culture","mill","coil": return "+%d" % (n + tree.level("collector_core"))
        "recycle","cannon","lethal","resonance","reactor_gun","wing","dock":
            return "+%d" % n
        "elite","double": return "%d%%" % (4*n)
        "drive": return "+%d%%" % (10*n)
        "keen": return "+%d%%" % (5*n)
        "bonus": return "+%d%%" % (6*n)
        "rare": return "+%d%%" % (30*n)
        "engine": return "+%d%%" % (8*n)
        "repair_drone": return "+%d ОЗ" % (3*n)
        "chainpay": return "+%d" % (8*n)
        "cargo_hold": return "+%d" % (60*n)
    return ""


func _map() -> void:
    if not tree:
        return
    var mid := AREA.size/2 + pan
    var font := ThemeDB.fallback_font
    sheet.draw_style_box(UI.panel(Color("100f23"),Color("443760"),14),Rect2(Vector2.ZERO,AREA.size))
    for i in 270:
        var star := Vector2((i*3433)%827,(i*i*31+91*i)%587)
        sheet.draw_circle(star,1.3 if i%7 else 2.0,Color("8587dc",0.15 if i%7 else 0.4))
    sheet.draw_set_transform(mid,0,Vector2.ONE*zoom)
    for i in 7:
        sheet.draw_arc(Vector2.ZERO,94+i*138,0,TAU,120,Color("2b2746"),1,true)
    for id in positions:
        var plan := tree.book.plans[id]
        var parent := Growth.Routes.parent(id)
        var hue: Color = Book.COLORS[plan.branch]
        var start: Vector2 = positions.get(parent,Vector2.ZERO)
        var end := positions[id]
        var live := tree.level(id) or focus == id
        var pct := progress if id in fresh else 1.0
        var tip := start.lerp(end,minf(1,pct*1.6))
        sheet.draw_line(start,tip,Color(hue,0.12),9,true)
        sheet.draw_line(start,tip,Color(hue,0.93 if live else 0.52),2.5,true)
        if pct < 1:
            sheet.draw_circle(start.lerp(end,pct),5,UI.PAPER)
    sheet.draw_circle(Vector2.ZERO,49,Color("173447"))
    sheet.draw_circle(Vector2.ZERO,49,UI.MINT,false,2,true)
    sheet.draw_circle(Vector2.ZERO,44,Color("48717c"),false,1,true)
    Icons.draw(sheet,"ship",UI.MINT)
    for id in positions:
        var p := positions[id]
        var plan := tree.book.plans[id]
        var hue: Color = Book.COLORS[plan.branch]
        var n := tree.level(id)
        var eligible := tree.lock(plan,cleared).is_empty()
        var tint := hue if eligible or n else Color("998eb3")
        var pct := progress if id in fresh else 1.0
        var scale_factor := zoom*(0.6 + 0.4*pct + sin(PI*pct)*0.25)
        sheet.draw_set_transform(mid+p*zoom,0,Vector2.ONE*scale_factor)
        if zoom < 0.54:
            sheet.draw_circle(Vector2.ZERO,32,tint)
            sheet.draw_circle(Vector2.ZERO,28,UI.INK)
            Icons.draw(sheet,id,hue)
            continue
        if id == focus or pct < 1:
            sheet.draw_polyline(frame_shape,Color(hue,0.22),18,true)
            sheet.draw_polyline(frame_shape,UI.PAPER,9,true)
        sheet.draw_colored_polygon(frame_shape,Color("201e37").lerp(tint,0.28 if n else 0.075))
        sheet.draw_polyline(frame_shape,Color("0a0719"),6,true)
        sheet.draw_polyline(frame_shape,tint,2.4,true)
        Icons.draw(sheet,id,tint)
        var marker := Vector2(30,-29)
        sheet.draw_circle(marker,14,Color("130f24"))
        sheet.draw_circle(marker,13,tint,false,1.8,true)
        var badge := str(n) if n else ("+" if eligible else "•")
        sheet.draw_string(font,marker+Vector2(-13,6),badge,HORIZONTAL_ALIGNMENT_CENTER,26,17,tint)
        sheet.draw_rect(Rect2(-62,38,124,23),Color("100f23"))
        sheet.draw_string(font,Vector2(-68,55),tr(plan.title),HORIZONTAL_ALIGNMENT_CENTER,136,15,UI.PAPER)
        _cost(plan,n,eligible)
    sheet.draw_set_transform(Vector2.ZERO)


func _cost(plan: Book.Plan, n: int, eligible: bool) -> void:
    var font := ThemeDB.fallback_font
    if n >= plan.cap:
        sheet.draw_string(font,Vector2(-50,73),"MAX",HORIZONTAL_ALIGNMENT_CENTER,100,14,UI.MINT)
        return
    var amounts := plan.cost(n)
    var offset := -amounts.size() * 22.0
    sheet.draw_rect(Rect2(offset,58,-offset*2,19),Color("100f23"))
    for key: String in amounts:
        var known := wallet.balances.has(key)
        var hue := Color(Materials.TYPES[key].tint) if known else Color("817a9c")
        var point := Vector2(offset+5,67)
        sheet.draw_colored_polygon([point+Vector2.UP*6,point+Vector2.RIGHT*4,point+Vector2.DOWN*6,point+Vector2.LEFT*4],hue)
        var value: int = amounts[key]
        var text := str(value) if value < 1000 else "%.1fk" % (value/1000.0)
        var color := UI.MINT if eligible and wallet.amount(key) >= value else Color("ff819a")
        sheet.draw_string(font,point+Vector2(7,5),text if known else "?",HORIZONTAL_ALIGNMENT_LEFT,35,13,color)
        offset += 44
