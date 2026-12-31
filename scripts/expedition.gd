extends "res://scripts/main.gd"

const Trials := preload("res://expedition/trials.gd")
const Mode := Trials.Mode
const Checkpoint := preload("res://expedition/checkpoint.gd")
const Growth := preload("res://expedition/growth.gd")
const Population := preload("res://expedition/population.gd")
const Economy := preload("res://expedition/economy.gd")
const Prestige := preload("res://expedition/prestige.gd")
var prestige := Prestige.new()
var protocols := preload("res://expedition/protocols.gd").new()
const Stage := preload("res://visuals/stage.gd")
@onready var stage: Stage = $Stage
var systems := preload("res://expedition/systems.gd").new()
var economy := Economy.new()
var balances := preload("res://ui/material_strip.gd").new()
var stats := preload("res://expedition/statistics.gd").new()
var logbook := preload("res://ui/logbook.gd").new()
var cockpit := preload("res://ui/expedition_hud.gd").new()
var tree := Growth.new()
var population := Population.new()
var migration := preload("res://expedition/migration.gd").new()
var brief := preload("res://ui/briefing.gd").new()
var graph := preload("res://ui/tech_map.gd").new()
var trials := Trials.new()
var checkpoint := Checkpoint.new()
var save_timer := 0.0
var trial_button: Button
var kit_label: Label
var initialized := false
var saved := false
var ui_time := 0.0
var speed := 1
var speed_button: Button
var compact := false


func _ready() -> void:
    if "--no-profile" in OS.get_cmdline_user_args():
        checkpoint.path = ""
    research.path = ""
    super._ready()
    arena.defenses.grade_cap = arena.defenses.Turret.MAX_LEVEL
    arena.enemy_killed.disconnect(_kill)
    arena.harvested.connect(_harvest)
    arena.add_child(systems)
    arena.add_child(migration)
    _apply()
    cockpit.install(hud,_challenge,_speed,_logbook,_cores)
    trial_button = cockpit.wave
    speed_button = cockpit.speed
    kit_label = cockpit.kit
    cockpit.dock.add_child(balances)
    balances.rates = stats.rates
    hud.add_child(logbook)
    graph.bar.requested.connect(_protocol)
    graph.protocols = protocols
    graph.population = population
    graph.rates = stats.rates
    graph.controls.lure_changed.connect(_change_lure)
    hud.add_child(brief)
    brief.accepted.connect(_accept)
    hud.add_child(graph)
    graph.buy.connect(_buy)
    state.changed.connect(_refresh)
    if checkpoint.read():
        _restore()
    elif checkpoint.writable and checkpoint.path == Checkpoint.DEFAULT:
        stats.import_classic("user://research_v1.cfg")
    initialized = true
    _refresh()
    if not tree.level("runner"):
        hud.show_status(tr("Нажми «+» на площадке. Первая турель бесплатно!") if arena.defenses.free_build else tr("Открой Шмыга за 30 лома [T]"))
    else:
        hud.show_status(tr("Фарм  •  Настрой виды [B] и выбери испытание [W]."))
    if not checkpoint.writable:
        hud.show_status(tr("Сохранение недоступно. Запись отключена."), true)


func _restore() -> void:
    var file := checkpoint.data
    stats.read(file,arena)
    protocols.restore(file)
    migration.batch = file.get_value("run","pack_index",0)
    migration.timer = file.get_value("run","event_clock",52.0)
    population.generation = file.get_value("run","generation",0)
    systems.repair_time = file.get_value("run","repair",0.0)
    systems.shield_time = file.get_value("run","shield",0.0)
    tree.prestige = file.get_value("growth","prestige",0)
    reactor.spare = file.get_value("run","spare",false)
    tree.levels.assign(file.get_value("growth","levels",{}))
    state.wallet.balances.assign(file.get_value("growth","balances",{"scrap":0}))
    economy.reveal(tree, state.wallet)
    trials.cleared = file.get_value("run", "cleared", 0)
    for id: String in file.get_value("growth","discovered",[]):
        tree.remember(id)
    tree.runner_sample = file.get_value("growth","runner_sample",director.RUNNER.title in stats.species)
    tree.boss_defeated = file.get_value("growth","boss_defeated",trials.cleared == 3 or tree.prestige > 0)
    tree.reveal()
    state.wave = trials.cleared + 1
    checkpoint.restore(state, arena.defenses, modules, arena, arena.launch)
    _apply()
    reactor.hp = file.get_value("run", "hp", 100)
    reactor.barrier = file.get_value("run","barrier",false)
    reactor.insurance = file.get_value("run", "insurance", false)
    lure_time = file.get_value("run", "lure", 0.0)
    population.lure_id = file.get_value("run","lure_id","")
    population.hunt = file.get_value("run","hunt",false)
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
    file.set_value("growth","discovered",tree.discovered.keys())
    file.set_value("growth","boss_defeated",tree.boss_defeated)
    file.set_value("growth","runner_sample",tree.runner_sample)
    file.set_value("growth","balances",state.wallet.balances)
    file.set_value("growth","settings",{})
    file.set_value("run","repair",systems.repair_time)
    file.set_value("run","shield",systems.shield_time)
    protocols.save(file)
    file.set_value("run","pack_index",migration.batch)
    file.set_value("run","event_clock",maxf(0,migration.timer))
    file.set_value("run","generation",population.generation)
    stats.write(file,arena)
    checkpoint.capture(state, arena.defenses, modules)
    file.set_value("run", "cleared", trials.cleared)
    file.set_value("run", "hp", reactor.hp)
    file.set_value("run","barrier",reactor.barrier)
    file.set_value("run", "insurance", reactor.insurance)
    file.set_value("run", "lure", lure_time)
    file.set_value("run","lure_id",population.lure_id)
    file.set_value("run","hunt",population.hunt)
    saved = checkpoint.store()
    if not saved:
        hud.show_status(tr("Ошибка записи • проверь свободное место"), true)
    save_timer = 0


func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        _save()


func _refresh() -> void:
    for i in hud.pads.size():
        hud.pads[i].visible = i < systems.slots(tree)
    balances.refresh(state.wallet.balances)
    cockpit.refresh(tree.prestige > 0,modules.pending)
    var farming := trials.mode == Mode.FARM
    trial_button.disabled = not farming or trials.cleared == 3
    trial_button.text = tr("Волна %d / 3") % state.wave if farming else tr("В бою • %d") % trials.remaining
    if trials.mode == Mode.COUNTDOWN:
        trial_button.text = tr("Старт через %d") % ceili(trials.clock)
    kit_label.visible = arena.defenses.free_upgrade
    if trials.cleared == 3:
        trial_button.disabled = not prestige.ready(tree,trials) or not checkpoint.writable
        trial_button.text = tr("Новый цикл") if tree.prestige < 5 else tr("Свободный режим")
    hud.lure.disabled = not farming or lure_time > 0 or arena.enemies.size() >= population.cap(tree)
    hud.lure.tooltip_text = tr("Приманка [R]") + "\n" + tr("Вызвать до 6 целей")
    trial_button.tooltip_text = tr("Престиж [W]") if trials.cleared == 3 else tr("Вызвать волну [W]")
    if trial_button.disabled:
        trial_button.tooltip_text = ""
    if trials.cleared >= 1:
        hud.lure.tooltip_text += tr("\nВид   •   %s [B]") % population.lure_name(tree)
    if population.hunt:
        hud.lure.tooltip_text += tr("\nБригадир   •   добыча ×3")


func _challenge() -> void:
    if _paused() or trials.mode != Mode.FARM:
        return
    cockpit.drawer.hide()
    if trials.cleared == 3:
        if prestige.ready(tree,trials) and checkpoint.writable:
            brief.open_prestige(prestige,tree,state.wallet)
        return
    brief.open_trial(trials,tree,arena.skills)


func _accept() -> void:
    if not brief.visible:
        return
    if brief.prestige:
        _advance_rank()
        return
    brief.hide()
    if not trials.start(tree.prestige):
        return
    migration.stop()
    arena.movement_scale = 1.0
    arena.clear_threats()
    _refresh()


func _on_reactor_damaged(_amount: int) -> void:
    _health()


func _harvest(enemy: Arena.Enemy) -> void:
    if enemy.spec.rare and not enemy.spec.title in stats.species:
        hud.show_status(tr("Редкий трофей   •   %s   •   Запись в журнале [J]") % tr(enemy.spec.title))
    stats.record(enemy)
    var boss := enemy.spec.kind == Director.Spec.Kind.BOSS
    var sample := not enemy.hatchling and enemy.spec == director.RUNNER
    if (boss and not tree.boss_defeated) or (sample and not tree.runner_sample):
        tree.boss_defeated = tree.boss_defeated or boss
        tree.runner_sample = tree.runner_sample or sample
        var known := tree.discovered.size()
        tree.reveal()
        if tree.discovered.size() > known:
            hud.show_status(tr("Открыто новое исследование [T]"))
    if enemy.giant:
        stats.unlock("Охотник на титанов")
    if enemy.spec.rare:
        stats.unlock("Редкий улов")
    var trophy := trials.cleared == 3 and enemy.lure_captain
    var value := economy.harvest(enemy, tree, state.wallet, state.elapsed, enemy.position.distance_to(reactor.position),
        Trials.Data.TROPHY_MULTIPLIER if trophy else enemy.bounty)
    super._kill(boss, value - RunState.KILL_REWARD - (RunState.BOSS_REWARD if boss else 0), false)
    if tree.prestige > 0 and state.total_kills in [500,2500,10000]:
        stats.unlock("Охота • %d целей" % state.total_kills)
        state.wallet.deposit("core",1)
        hud.show_status(tr("Рубеж охоты • +1 ядро [K]"))
    if state.total_kills == 6 and not tree.level("runner") and state.credits >= 30:
        hud.show_status(tr("Доступна мутация • открой Шмыга за 30 лома [T]"))


func _farm() -> void:
    var count := Population.group_size(tree.level("group"))
    if population.opening:
        count += 12
        population.opening = false
    migration.pack(arena,population,tree,count)
    spawn_timer = Population.interval(tree)


func _finish(won: bool) -> void:
    if won and (trials.mode != Mode.ASSAULT or trials.remaining > 0 or not arena.enemies.is_empty() or reactor.hp <= 0):
        return
    var assault := trials.mode != Mode.FARM
    var reward := trials.prize(tree.prestige,arena.skills) if won else 0
    hud.boss_bar.hide()
    hud.telegraph.hide()
    migration.stop()
    arena.movement_scale = 1.0
    arena.clear_threats()
    trials.finish(won)
    state.wave = trials.cleared + 1
    state.kills = 0
    population.opening = true
    spawn_timer = 1.0 if won or assault else Economy.Materials.RECOVERY
    if won:
        state.earn(reward)
        if trials.cleared == 2:
            arena.defenses.free_upgrade = true
        _award(trials.cleared == 3)
        arena.begin_wave(state.wave)
        hud.update_pads(arena.defenses)
        if tree.prestige == 5 and trials.cleared == 3:
            stats.unlock("Абсолютная оборона")
        var perk := tr(Trials.Data.PERKS[trials.cleared-1])
        var action := tr("на площадке") if trials.cleared == 2 else "[B]"
        hud.show_status(tr("Победа!  +%d лома  •  [M]  •  %s %s") % [reward,perk,action])
    else:
        stats.overloads += 1
        reactor.hp = reactor.capacity
        _health()
        var notice := tr("Купол восстановлен • повтори волну [W]")
        if not assault:
            var remarks := [tr("Корпус склеен. Гарантия истекла."),tr("Кратер стал чуть глубже."),tr("Страховщик вышел из чата.")]
            notice = tr("%s   •   Перегрузка на 8 с   [T]") % remarks[(stats.overloads-1)%remarks.size()]
        hud.show_status(notice,true)
    state.changed.emit()
    _save()


func _lure() -> void:
    if trials.mode == Mode.FARM and not _paused() and lure_time <= 0 and arena.enemies.size() < population.cap(tree):
        lure_time = 10 if "magnet" in arena.skills else 18
        population.spawn(arena, tree, 6, population.lure_id if trials.cleared >= 1 else "",
            trials.cleared == 3 and population.hunt)
        hud.update_lure(ceili(lure_time))


func _paused() -> bool:
    return logbook.visible or brief.visible or graph.visible or super._paused()


func _close_menus() -> void:
    cockpit.drawer.hide()
    brief.hide()
    logbook.hide()
    graph.hide()
    super._close_menus()


func _lab() -> void:
    # B is a bookmark in the expedition chart. Classic keeps its original shortcut.
    if not graph.visible or graph.permanent:
        _research()
    graph.select_species("crawler")


func _change_lure(step: int) -> void:
    if not graph.visible or graph.permanent or trials.cleared < 1:
        return
    if step == 0:
        if trials.cleared != 3:
            return
        population.hunt = not population.hunt
    else:
        population.cycle_lure(tree,step)
    graph.refresh()
    _refresh()
    _save()


func _buy(id: String, count: int = 1) -> void:
    if count < 1 or (count > 1 and tree.quote(id,state.wallet,trials.cleared,count).count != count):
        return
    var known := tree.discovered.size()
    for i in count:
        if not tree.buy(id, state.wallet, trials.cleared):
            if not _paused():
                hud.show_status(tr("Не хватает ресурсов. Проверь цену в дереве [T]."),true)
            return
        _learned(id)
    _apply()
    if tree.discovered.size() > known:
        hud.show_status(tr("Новые исследования  +%d   •   [T]") % (tree.discovered.size()-known))
    elif id in Population.IDS:
        hud.show_status(tr("Состав орды изменён • доли и добыча в дереве [T]"))
    state.changed.emit()
    if graph.visible:
        graph.refresh()
    _save()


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
    protocols.apply(tree,arena)
    stage.refit(tree.prestige,tree.level("plating"),tree.prestige >= 5 or tree.level("shield") > 0,
        tree.prestige >= 4 or tree.level("wing") > 0)
    _health()
    arena.turret.attack_range = state.turret_range


func _logbook() -> void:
    var opening := not logbook.visible
    _close_menus()
    if opening:
        logbook.open(stats,state,arena,trials.cleared,tree.prestige)


func _protocol(id: String) -> void:
    if not graph.visible or not graph.permanent or not tree.prestige:
        return
    if protocols.exchange(tree,state.wallet,id):
        state.changed.emit()
    elif protocols.change(tree,id):
        _apply()
    else:
        return
    graph.refresh()
    _save()


func _compact() -> void:
    if _paused():
        return
    compact = not compact
    cockpit.drawer.hide()
    cockpit.dock.visible = not compact


func _speed() -> void:
    if _paused():
        return
    speed = speed % 3 + 1
    speed_button.text = "×%d" % speed
    speed_button.tooltip_text = tr("Темп ×%d   [F]") % speed


func _cores() -> void:
    if not tree.prestige:
        return
    graph.motion = arena.fx.motion
    var opening := not graph.visible or not graph.permanent
    _close_menus()
    if opening:
        graph.open(tree,state.wallet,trials.cleared,true)


func _advance_rank() -> void:
    if not brief.visible or not brief.prestige or not checkpoint.writable:
        return
    var transfer := brief.inheritance.transfer
    if not prestige.advance(tree,trials,state.wallet,transfer):
        brief.hide()
        hud.show_status(tr("Условия изменились. Проверь престиж ещё раз [W]."),true)
        return
    systems.reset()
    protocols.builder = false
    protocols.cooldown = 0.0
    migration.reset()
    arena.movement_scale = 1.0
    population.reset_lure()
    stats.archive(state,transfer.award,transfer.technology,transfer.blueprint)
    economy = Economy.new()
    super._restart()
    state.credits = transfer.scrap()
    state.turret_damage = transfer.damage()
    state.turret_range = transfer.reach()
    economy.reveal(tree,state.wallet)
    if tree.prestige >= 2:
        _award()
    reactor.spare = tree.level("lifeline") > 0
    reactor.barrier = tree.prestige >= 5 or tree.level("shield") > 0
    reactor.hp = transfer.hull()
    _apply()
    state.changed.emit()
    hud.show_status(tr("Престиж %d   •   Ядра +%d [K]   •   Первая установка бесплатна") % [tree.prestige,transfer.award])
    _save()


func _research() -> void:
    graph.motion = arena.fx.motion
    var opening := not graph.visible or graph.permanent
    _close_menus()
    if opening:
        graph.open(tree, state.wallet, trials.cleared)


func _open_pad(index: int) -> void:
    if index < 0 or index >= systems.slots(tree) or graph.visible or brief.visible or logbook.visible:
        return
    cockpit.drawer.hide()
    super._open_pad(index)
    if not hud.builder.visible or arena.defenses.slots[index]:
        return
    for i in range(1, systems.TOWERS.size()):
        var key: String = systems.TOWERS[i]
        if not tree.level(key):
            var button := hud.builder.choice[i]
            button.disabled = true
            if not tree.discovered.has(key):
                button.text = tr("Неизвестная установка   •   [T]")
                continue
            button.text = tr("%s   •   Закрыто\nТехнологии [T]  /  Оборона  /  %s") % [
                tr(arena.defenses.OPTIONS[i].title), tr(tree.book.plans[key].title)]


func _build(index: int, kind: int) -> void:
    if index >= systems.slots(tree) or kind >= systems.TOWERS.size():
        return
    if kind > 0 and tree.level(systems.TOWERS[kind]) == 0:
        return
    super._build(index, kind)
    _save()


func _evolve(index: int, branch: int) -> void:
    super._evolve(index, branch)
    _save()


func _calibrate(index: int, mode: int) -> void:
    super._calibrate(index, mode)
    _save()


func _purchase(upgrade: RunState.Upgrade) -> void:
    if not _paused():
        _buy("cannon" if upgrade == RunState.Upgrade.DAMAGE else "scope")


func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_H:
        _compact()
    elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F:
        _speed()
    elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_J:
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
    for step in speed:
        var mode := trials.mode
        var overloads := stats.overloads
        _step(delta)
        if _paused() or trials.mode != mode or overloads != stats.overloads:
            break
    cockpit.advance(delta,migration,hud.boss_bar.visible)


func _step(delta: float) -> void:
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
        migration.advance(delta,arena,state)
        arena.movement_scale = 0.5 if migration.current == migration.Event.TIME else 1.0
        if protocols.advance(delta,tree,state,arena):
            hud.update_pads(arena.defenses)
            state.changed.emit()
            _save()
        spawn_timer -= delta
        if spawn_timer <= 0:
            var excess := -spawn_timer
            _farm()
            spawn_timer -= minf(excess,spawn_timer)
    else:
        trials.advance(delta, arena, tree.prestige)
    stats.tick(state,arena,economy.collected)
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
