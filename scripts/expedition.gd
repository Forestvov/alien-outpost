extends "res://scripts/main.gd"

const Trials := preload("res://expedition/trials.gd")
const Mode := Trials.Mode
const Checkpoint := preload("res://expedition/checkpoint.gd")
const Deck := preload("res://ui/flight_deck.gd")
const UI := preload("res://ui/palette.gd")
const Growth := preload("res://expedition/growth.gd")
const Population := preload("res://expedition/population.gd")
const Economy := preload("res://expedition/economy.gd")
var prestige := preload("res://expedition/prestige.gd").new()
var cores_button: Button
var systems := preload("res://expedition/systems.gd").new()
var economy := Economy.new()
var balances := preload("res://ui/material_strip.gd").new()
var stats := preload("res://expedition/statistics.gd").new()
var logbook := preload("res://ui/logbook.gd").new()
var population_label: Label
var tree := Growth.new()
var population := Population.new()
var brief := preload("res://ui/briefing.gd").new()
var graph := preload("res://ui/tech_map.gd").new()
var lab := preload("res://ui/population.gd").new()
var trials := Trials.new()
var checkpoint := Checkpoint.new()
var save_timer := 0.0
var trial_button: Button
var initialized := false
var ui_time := 0.0


func _ready() -> void:
    if "--no-profile" in OS.get_cmdline_user_args():
        checkpoint.path = ""
    research.path = ""
    super._ready()
    arena.enemy_killed.disconnect(_kill)
    arena.harvested.connect(_harvest)
    arena.add_child(systems)
    _apply()
    trial_button = UI.button(hud.get_node("Layout"), Rect2(20, 200, 178, 40), "", UI.GOLD, _challenge)
    cores_button = UI.button(hud.get_node("Layout"),Rect2(1084,245,176,38),"Ядра  [K]",UI.MINT,_cores)
    hud.get_node("Layout").add_child(balances)
    hud.add_child(logbook)
    var journal := UI.button(hud.get_node("Layout"),Rect2(1084,199,176,38),"Журнал  [J]",UI.MINT,_logbook)
    Deck.button(journal,Deck.CREAM)
    Deck.button(cores_button,UI.MINT)
    Deck.button(trial_button,UI.GOLD)
    population_label = UI.label(hud.get_node("Layout"),Rect2(1084,292,176,84),"",15,UI.PAPER)
    population_label.add_theme_stylebox_override("normal",UI.panel(UI.INK,Color("947ead"),12))
    population_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hud.add_child(lab)
    lab.buy.connect(_buy)
    lab.adjusted.connect(_adjust)
    hud.add_child(brief)
    brief.accepted.connect(_accept)
    hud.add_child(graph)
    graph.buy.connect(_buy)
    graph.adjusted.connect(_adjust)
    hud.get_node("%Research").text = tr("Технологии  [T]")
    state.changed.connect(_refresh)
    if checkpoint.read():
        _restore()
    elif checkpoint.writable and checkpoint.path == Checkpoint.DEFAULT:
        stats.import_classic("user://research_v1.cfg")
    initialized = true
    _refresh()
    if not tree.level("runner"):
        hud.show_status(tr("Бесплатный пулемёт на «+»   •   Открой Шмыга за 30 лома [T]"))
    else:
        hud.show_status(tr("Фарм  •  Настрой виды [B] и выбери испытание [W]."))
    if not checkpoint.writable:
        hud.show_status(tr("Сохранение недоступно. Запись отключена."), true)


func _restore() -> void:
    var file := checkpoint.data
    stats.read(file,arena)
    systems.repair_time = file.get_value("run","repair",0.0)
    systems.shield_time = file.get_value("run","shield",0.0)
    tree.prestige = file.get_value("growth","prestige",0)
    reactor.spare = file.get_value("run","spare",false)
    tree.levels.assign(file.get_value("growth","levels",{}))
    tree.settings.assign(file.get_value("growth","settings",{}))
    state.wallet.balances.assign(file.get_value("growth","balances",{"scrap":0}))
    economy.reveal(tree, state.wallet)
    trials.cleared = file.get_value("run", "cleared", 0)
    state.wave = trials.cleared + 1
    checkpoint.restore(state, arena.defenses, modules, arena, arena.launch)
    _apply()
    reactor.hp = file.get_value("run", "hp", 100)
    reactor.barrier = file.get_value("run","barrier",false)
    reactor.insurance = file.get_value("run", "insurance", false)
    lure_time = file.get_value("run", "lure", 0.0)
    hud.update_modules(modules.pending)
    hud.update_lure(ceili(lure_time))
    hud.display_charge(0,arena.turret.crit_period)
    hud.update_pads(arena.defenses)
    state.changed.emit()
    _health()


func _save() -> void:
    if not initialized or not checkpoint.writable:
        return
    var file := checkpoint.data
    file.set_value("growth","prestige",tree.prestige)
    file.set_value("run","spare",reactor.spare)
    file.set_value("growth","levels",tree.levels)
    file.set_value("growth","balances",state.wallet.balances)
    file.set_value("growth","settings",tree.settings)
    file.set_value("run","repair",systems.repair_time)
    file.set_value("run","shield",systems.shield_time)
    stats.write(file,arena)
    checkpoint.capture(state, arena.defenses, modules)
    file.set_value("run", "cleared", trials.cleared)
    file.set_value("run", "hp", reactor.hp)
    file.set_value("run","barrier",reactor.barrier)
    file.set_value("run", "insurance", reactor.insurance)
    file.set_value("run", "lure", lure_time)
    if not checkpoint.store():
        hud.show_status(tr("Ошибка записи • проверь свободное место"), true)
    save_timer = 0


func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        _save()


func _refresh() -> void:
    for i in hud.pads.size():
        hud.pads[i].visible = i < systems.slots(tree)
    for id: String in ["cannon","scope"]:
        var button := hud.damage_button if id == "cannon" else hud.range_button
        var plan := tree.book.plans[id]
        var maximum := tree.level(id) >= plan.cap
        var title := tr("Урон") if id == "cannon" else tr("Дальность")
        button.text = title + (" • MAX" if maximum else "  +  %d" % plan.cost(tree.level(id)).scrap)
        button.disabled = maximum
    balances.refresh(state.wallet.balances)
    population_label.text = tr("Престиж  %d\nУбито  %d\nНа поле  %d") % [tree.prestige,state.total_kills,arena.enemies.size()]
    hud.get_node("Layout/Stats/Row/Title").text = tr("Лом  +%d/мин") % stats.revenue
    var farming := trials.mode == Mode.FARM
    hud.get_node("%Wave").text = (tr("Далее  •  %d/3") % state.wave if trials.cleared < 3 else tr("Фарм   3/3")) if farming else tr("Волна %d") % state.wave
    trial_button.disabled = not farming or trials.cleared == 3
    trial_button.text = tr("Вызвать волну [W]") if farming else tr("В бою • %d") % trials.remaining
    if trials.mode == Mode.COUNTDOWN:
        trial_button.text = tr("Старт через %d") % ceili(trials.clock)
    cores_button.visible = tree.prestige > 0
    if trials.cleared == 3:
        trial_button.disabled = not prestige.ready(tree,trials) or not checkpoint.writable
        trial_button.text = tr("Престиж [W]") if tree.prestige < 5 else tr("Свободный режим")
    hud.lure.disabled = not farming or lure_time > 0


func _challenge() -> void:
    if _paused() or trials.mode != Mode.FARM:
        return
    if trials.cleared == 3:
        if prestige.ready(tree,trials) and checkpoint.writable:
            brief.open(tr("Престиж %d   →   %d") % [tree.prestige,tree.prestige+1],prestige.preview(tree),true)
        return
    brief.open(tr("Волна %d   /   %s") % [state.wave,tr(trials.Data.TITLES[trials.cleared])], trials.preview(tree))


func _accept() -> void:
    if not brief.visible:
        return
    brief.hide()
    if brief.prestige:
        _advance_rank()
        return
    if not trials.start(tree.prestige):
        return
    arena.clear_threats()
    _refresh()


func _harvest(enemy: Arena.Enemy) -> void:
    stats.record(enemy)
    var boss := enemy.spec.kind == Director.Spec.Kind.BOSS
    var value := economy.harvest(enemy, tree, state.wallet, state.elapsed, enemy.position.distance_to(reactor.position))
    super._kill(boss, value - RunState.KILL_REWARD - (RunState.BOSS_REWARD if boss else 0), false)
    if state.total_kills == 6 and not tree.level("runner") and state.credits >= 30:
        hud.show_status(tr("Доступна мутация • открой Шмыга за 30 лома [T]"))


func _farm() -> void:
    population.spawn(arena, tree, 1 + tree.active("group"))
    spawn_timer = population.interval(tree)


func _finish(won: bool) -> void:
    if won and (trials.mode != Mode.ASSAULT or trials.remaining > 0 or not arena.enemies.is_empty() or reactor.hp <= 0):
        return
    var assault := trials.mode != Mode.FARM
    var reward := trials.prize(tree.prestige) if won else 0
    hud.boss_bar.hide()
    hud.telegraph.hide()
    balances.show()
    arena.clear_threats()
    trials.finish(won)
    state.wave = trials.cleared + 1
    state.kills = 0
    spawn_timer = 1.0 if won or assault else Economy.Materials.RECOVERY
    if won:
        state.earn(reward + (15 if "grant_run" in arena.skills else 0))
        _award(trials.cleared == 3)
        arena.begin_wave(state.wave)
        hud.update_pads(arena.defenses)
        var next: String = [tr("Панцирник [B]"),tr("Плевун [B]"),tr("Престиж [W]")][trials.cleared-1]
        if tree.prestige == 5 and trials.cleared == 3:
            next = tr("Финал! Свободный режим")
            stats.unlock("Абсолютная оборона")
        hud.show_status(tr("Победа  •  +%d лома и модуль [M]   /   %s") % [reward,next])
    else:
        stats.overloads += 1
        reactor.hp = reactor.capacity
        _health()
        var notice := tr("Купол восстановлен • повтори волну [W]") if assault else tr("Перегрузка • восстановление 8 с. Снизь популяцию [B].")
        hud.show_status(notice,true)
    state.changed.emit()
    _save()


func _lure() -> void:
    if trials.mode == Mode.FARM and not _paused() and lure_time <= 0 and arena.enemies.size() < population.cap(tree):
        lure_time = 10 if "magnet" in arena.skills else 18
        population.spawn(arena, tree, 6)


func _paused() -> bool:
    return logbook.visible or brief.visible or graph.visible or lab.visible or super._paused()


func _close_menus() -> void:
    brief.hide()
    logbook.hide()
    graph.hide()
    lab.hide()
    super._close_menus()


func _lab() -> void:
    var opening := not lab.visible
    _close_menus()
    if opening:
        lab.open(tree, population, state.wallet, trials.cleared)


func _adjust(id: String, step: int) -> void:
    tree.adjust(id, step)
    if graph.visible:
        graph.refresh()
    elif lab.visible:
        lab.open(tree, population, state.wallet, trials.cleared)
    _save()


func _buy(id: String) -> void:
    if not tree.buy(id, state.wallet, trials.cleared):
        if not _paused():
            hud.show_status(tr("Не хватает ресурсов. Проверь цену в дереве [T]."),true)
        return
    _learned(id)


func _learned(id: String) -> void:
    economy.reveal(tree, state.wallet)
    match id:
        "cannon": state.improve(RunState.Upgrade.DAMAGE)
        "scope": state.improve(RunState.Upgrade.RANGE)
        "plating": reactor.hp += 20
        "cargo_hold": state.credits += 60
        "reactor_gun": state.turret_damage += 1
        "lifeline": reactor.spare = true
        "pack": _award()
        "shield": reactor.barrier = true
    _apply()
    if id in Population.IDS:
        hud.show_status(tr("Состав стаи изменён • доли и добыча в лаборатории [B]"))
    state.changed.emit()
    if lab.visible:
        lab.open(tree, population, state.wallet, trials.cleared)
    if graph.visible:
        graph.refresh()
    _save()


func _apply() -> void:
    state.programs.clear()
    for key in tree.levels:
        if tree.level(key):
            state.programs.append(key)
    arena.skills.assign(state.programs)
    arena.skills.append_array(modules.owned)
    if tree.level("bank"):
        arena.skills.append("bounce")
    if tree.level("orbit_link"):
        arena.skills.append("orbit")
    systems.apply(tree, arena)
    _health()
    arena.turret.attack_range = state.turret_range


func _logbook() -> void:
    var opening := not logbook.visible
    _close_menus()
    if opening:
        logbook.open(stats,state,arena,trials.cleared,tree.prestige)


func _cores() -> void:
    if not tree.prestige:
        return
    var opening := not graph.visible or not graph.permanent
    _close_menus()
    if opening:
        graph.open(tree,state.wallet,trials.cleared,true)


func _advance_rank() -> void:
    var award := prestige.payout(tree)
    if not checkpoint.writable or not prestige.advance(tree,trials,state.wallet):
        return
    systems.reset()
    stats.archive(state,award)
    economy = Economy.new()
    super._restart()
    state.credits = 60 * tree.level("cargo_hold")
    state.turret_damage += tree.level("reactor_gun")
    if tree.prestige >= 2:
        _award()
    reactor.spare = tree.level("lifeline") > 0
    reactor.barrier = tree.prestige >= 5
    _apply()
    state.changed.emit()
    _save()
    hud.show_status(tr(prestige.FEATURES[tree.prestige]))


func _research() -> void:
    var opening := not graph.visible or graph.permanent
    _close_menus()
    if opening:
        graph.open(tree, state.wallet, trials.cleared)


func _open_pad(index: int) -> void:
    if index < 0 or index >= systems.slots(tree) or lab.visible or graph.visible or brief.visible or logbook.visible:
        return
    super._open_pad(index)
    if not hud.builder.visible or arena.defenses.slots[index]:
        return
    for i in range(1, systems.TOWERS.size()):
        var key: String = systems.TOWERS[i]
        if not tree.level(key):
            var button := hud.builder.choice[i]
            button.disabled = true
            button.text = tr("%s   •   Закрыто\nТехнологии [T]  /  Оборона  /  %s") % [
                tr(arena.defenses.OPTIONS[i].title), tr(tree.book.plans[key].title)]


func _build(index: int, kind: int) -> void:
    if index >= systems.slots(tree) or kind >= systems.TOWERS.size():
        return
    if kind > 0 and tree.level(systems.TOWERS[kind]) == 0:
        return
    super._build(index, kind)
    _save()


func _purchase(upgrade: RunState.Upgrade) -> void:
    if not _paused():
        _buy("cannon" if upgrade == RunState.Upgrade.DAMAGE else "scope")


func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_J:
        _logbook()
    elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_K:
        _cores()
    elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_W:
        _challenge()
    else:
        super._unhandled_key_input(event)


func _process(delta: float) -> void:
    if _paused():
        return
    state.elapsed += delta
    save_timer += delta
    if lure_time > 0:
        lure_time = maxf(0, lure_time - delta)
        hud.update_lure(ceili(lure_time))
    if state.pulse_time > 0:
        state.pulse_time = maxf(0, state.pulse_time - delta)
        hud.display_pulse(ceili(state.pulse_time))
    arena.hatchling_limit = population.cap(tree) if trials.mode == Mode.FARM else 0
    if trials.mode == Mode.FARM:
        spawn_timer -= delta
        if spawn_timer <= 0:
            _farm()
    else:
        trials.advance(delta, arena, tree.prestige)
    stats.tick(state,arena)
    if systems.advance(delta, tree, arena) and state.pulse_time <= 0:
        _pulse()
    arena.advance(delta, state.turret_damage)
    if arena.boss:
        var boss := arena.boss
        hud.display_boss(boss.spec.title, boss.hp + boss.armor, boss.max_hp + boss.spec.armor)
    elif hud.boss_bar.visible:
        hud.boss_bar.hide()
    hud.telegraph.text = arena.encounters.hint()
    hud.telegraph.visible = not hud.telegraph.text.is_empty()
    balances.visible = not hud.telegraph.visible
    if reactor.hp <= 0:
        _finish(false)
    elif trials.mode == Mode.ASSAULT and trials.remaining == 0 and arena.enemies.is_empty():
        _finish(true)
    if save_timer >= 10:
        _save()
    ui_time -= delta
    if ui_time <= 0:
        ui_time = 0.2
        _refresh()
