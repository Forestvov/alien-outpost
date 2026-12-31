extends Node2D

const RunState := preload("res://run/run_state.gd")
const Arena := preload("res://world/arena.gd")
const Reactor := preload("res://world/reactor.gd")
const Hud := preload("res://ui/hud.gd")
const Research := preload("res://progression/research.gd")
const Director := preload("res://run/wave_director.gd")

const Modules := preload("res://run/modules.gd")
var modules := Modules.new()
var lure_time := 0.0
var contacts := 0
var state := RunState.new()
var research := Research.new()
var director := Director.new()
var spawn_timer: float

@onready var arena: Arena = $Arena
@onready var reactor: Reactor = $Arena/Reactor
@onready var hud: Hud = $HUD


func _ready() -> void:
    if "--no-profile" in OS.get_cmdline_user_args():
        research.path = ""
    research.load_profile()
    arena.fauna = research.fauna
    arena.encounters.warning.connect(func(message: String) -> void: hud.show_status(message, true))
    hud.sound_requested.connect(_toggle_sound)
    hud.motion_requested.connect(_toggle_motion)
    hud.display_options(arena.fx.sound.enabled, arena.fx.motion)
    hud.radio_requested.connect(_radio)
    hud.transmission.decided.connect(_decide)
    hud.guide_requested.connect(_guide)
    hud.lab_requested.connect(_lab)
    hud.modules_requested.connect(_pick)
    hud.pick.picked.connect(_install)
    hud.pick.refresh_requested.connect(_reroll)
    hud.pick.trade_requested.connect(_trade)
    hud.lure_requested.connect(_lure)
    hud.upgrade_requested.connect(_purchase)
    hud.restart_requested.connect(_restart)
    hud.pad_requested.connect(_open_pad)
    hud.builder.requested.connect(_build)
    hud.builder.calibrated.connect(_calibrate)
    hud.builder.evolved.connect(_evolve)
    hud.research_requested.connect(_research)
    hud.pulse_requested.connect(_pulse)
    state.changed.connect(hud.display_run.bind(state))
    arena.turret.fired.connect(func(_origin: Vector2, _target: Arena.Enemy) -> void:
        hud.display_charge(arena.turret.shot_count, arena.turret.crit_period))
    arena.enemy_killed.connect(_kill)
    reactor.damaged.connect(_on_reactor_damaged)
    reactor.repaired.connect(_health)
    reactor.paid.connect(_health)
    reactor.blocked.connect(func() -> void: hud.show_status(tr("Купол поглотил удар.")))
    for index in hud.pads.size():
        hud.pads[index].mouse_entered.connect(_preview.bind(index))
        hud.pads[index].mouse_exited.connect(_preview.bind(-1))
    hud.range_button.mouse_entered.connect(_preview.bind(hud.pads.size()))
    hud.range_button.mouse_exited.connect(_preview.bind(-1))
    _restart()


func _toggle_sound() -> void:
    arena.fx.sound.set_enabled(not arena.fx.sound.enabled)
    hud.display_options(arena.fx.sound.enabled, arena.fx.motion)


func _toggle_motion() -> void:
    arena.fx.set_motion(not arena.fx.motion)
    arena.position = Vector2.ZERO
    hud.display_options(arena.fx.sound.enabled, arena.fx.motion)


func _preview(index: int) -> void:
    arena.preview = index if not state.game_over else -1
    arena.queue_redraw()


func _restart() -> void:
    _close_menus()
    lure_time = 0.0
    contacts = 0
    modules.reset()
    hud.update_modules(0)
    hud.update_lure(0)
    spawn_timer = 1.0
    director.index = 0
    state.reset(research.build(), research.carry)
    if research.carry > 0:
        research.carry = 0
        if not research.save_profile():
            research.writable = false
    arena.reset(state.turret_range, state.programs)
    _sync_radio()
    _health()
    hud.update_pads(arena.defenses)
    hud.display_charge(0)
    hud.display_pulse(0)
    hud.boss_bar.hide()
    hud.telegraph.hide()
    if research.writable:
        hud.show_status(tr("Нажми «+» на площадке. Первая постройка бесплатна."))
    else:
        hud.show_status(tr("Не удалось открыть сохранение. Прогресс не записывается."), true)


func _health() -> void:
    hud.display_health(reactor.hp, reactor.capacity)


func _paused() -> bool:
    return hud.transmission.visible or hud.guide.visible or hud.builder.visible or hud.research.visible or (hud.lab != null and hud.lab.visible) or hud.pick.visible


func _close_menus() -> void:
    hud.transmission.hide()
    hud.guide.hide()
    if hud.lab:
        hud.lab.hide()
    hud.pick.hide()
    hud.builder.hide()
    hud.research.hide()


func _save() -> void:
    if not research.save_profile():
        research.writable = false
        hud.show_status(tr("Ошибка сохранения профиля."), true)


func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
        if research.writable and state.total_kills > 0 and not state.game_over:
            _save()


func _sync_radio() -> void:
    var feed := arena.signals_log
    hud.radio.visible = not state.game_over and (feed.current >= 0 or feed.active >= 0)
    hud.radio.disabled = feed.current < 0
    if feed.active >= 0:
        hud.radio.text = tr("%s • до конца") % tr(feed.LABELS[feed.active])
        hud.radio.tooltip_text = tr(feed.BENEFITS[feed.active]) + "\n" + tr(feed.COSTS[feed.active])
    else:
        hud.radio.text = tr("Новый сигнал [E]")
        hud.radio.tooltip_text = tr("Решение доступно до конца волны")


func _radio() -> void:
    var feed := arena.signals_log
    if state.game_over or feed.current < 0:
        return
    var closing := hud.transmission.visible
    _close_menus()
    if not closing:
        hud.transmission.open(feed.current, feed.eligible(state, reactor, modules), reactor.hp, state.credits)


func _decide(accept: bool) -> void:
    var feed := arena.signals_log
    var id := feed.current
    if not hud.transmission.visible or not feed.choose(accept, state, reactor, modules):
        return
    if accept and id == Arena.Events.Event.HITCHHIKERS:
        for i in 10:
            arena.spawn_enemy(state.wave)
    hud.transmission.hide()
    hud.update_modules(modules.pending)
    _sync_radio()
    hud.show_status(tr("Принято • %s") % tr(feed.TITLES[id]) if accept else tr("Отказ • получено 5 лома"))


func _guide() -> void:
    var was_open := hud.guide.visible
    _close_menus()
    if not was_open:
        hud.guide.open(arena.synergies, arena.defenses.slots, state.programs, reactor.position)


func _lab() -> void:
    if not hud.lab:
        hud.lab = Hud.Laboratory.new()
        hud.add_child(hud.lab)
        hud.lab.edited.connect(_save)
    var was_open := hud.lab.visible
    _close_menus()
    if not was_open:
        hud.lab.open(research.fauna)


func _pick() -> void:
    if state.game_over:
        return
    var was_open := hud.pick.visible
    _close_menus()
    if not was_open:
        hud.pick.open(modules, reactor.hp)


func _reroll() -> void:
    if hud.pick.visible and not state.game_over and modules.reroll():
        hud.pick.open(modules, reactor.hp)


func _trade(upgrade: RunState.Upgrade) -> void:
    if state.game_over or not hud.pick.visible or "market" not in modules.owned:
        return
    if upgrade in [RunState.Upgrade.DAMAGE, RunState.Upgrade.RANGE] and reactor.pay(12):
        state.improve(upgrade)
        arena.turret.attack_range = state.turret_range
        hud.pick.open(modules, reactor.hp)


func _install(index: int) -> void:
    if hud.pick.visible and not state.game_over and modules.take(index):
        var id: String = Modules.IDS[index]
        arena.add_module(id)
        hud.display_charge(arena.turret.shot_count, arena.turret.crit_period)
        if id == "grant_run":
            state.earn(15)
            state.changed.emit()
        if id == "magnet":
            lure_time = minf(lure_time, 10.0)
            hud.update_lure(ceili(lure_time))
        hud.update_modules(modules.pending)
        hud.pick.hide()
        hud.show_status(tr("Модуль установлен • %s") % tr(Modules.TITLES[index]))


func _award(boss: bool = false) -> void:
    modules.award(boss)
    hud.update_modules(modules.pending)


func _lure() -> void:
    if state.game_over or _paused() or lure_time > 0:
        return
    lure_time = 10.0 if "magnet" in arena.skills else 18.0
    hud.update_lure(ceili(lure_time))
    var center := Vector2(214, 365) if randi() % 2 == 0 else Vector2(1066, 365)
    for i in 6:
        var spec := research.fauna.optional(i)
        var enemy := arena.spawn_enemy(state.wave, spec if spec else Director.CRAWLER)
        enemy.position = center + Vector2(35 * (i % 2), 41 * (i - 2.5))
    hud.show_status(tr("Приманка сработала! Ещё шесть целей."))


func _spawn() -> void:
    contacts += 1
    var unit := arena.spawn_enemy(state.wave, director.next_enemy(state.wave))
    arena.encounters.promote(unit, state.wave, director.index)
    var fauna := research.fauna
    if contacts % 3 == 0:
        var extra := fauna.optional(int(contacts / 3) - 1)
        if extra:
            arena.spawn_enemy(state.wave, extra)
    if fauna.density > 0 and contacts % (4 - fauna.density) == 0:
        arena.spawn_enemy(state.wave, Director.RUNNER if state.wave >= 2 else Director.CRAWLER)


func _unhandled_key_input(event: InputEvent) -> void:
    if not event is InputEventKey or not event.pressed or event.echo:
        return
    match event.physical_keycode:
        KEY_ESCAPE:
            _close_menus()
        KEY_S:
            _toggle_sound()
        KEY_V:
            _toggle_motion()
        KEY_E:
            _radio()
        KEY_C:
            _guide()
        KEY_B:
            _lab()
        KEY_M:
            _pick()
        KEY_R:
            _lure()
        KEY_T:
            _research()
        KEY_Q:
            _pulse()
        KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
            _open_pad(event.physical_keycode - KEY_1 + (6 if event.shift_pressed else 0))


func _research() -> void:
    if hud.research.visible:
        hud.research.hide()
    else:
        _close_menus()
        hud.research.open(research, state.game_over)


func _open_pad(index: int) -> void:
    if state.game_over or hud.transmission.visible or hud.guide.visible or hud.research.visible or (hud.lab != null and hud.lab.visible) or hud.pick.visible:
        return
    hud.builder.open(index, arena.defenses, state.credits, state.programs, arena.fire_rate())


func _calibrate(index: int, mode: int) -> void:
    if state.game_over or not hud.builder.visible or hud.builder.slot != index or mode not in [0, 1, 2]:
        return
    var tower := arena.defenses.slots[index]
    if tower and tower.level >= 2:
        tower.calibration = mode as Arena.Turret.Calibration
        tower.sync_modules(arena.skills)
        _open_pad(index)


func _evolve(index: int, branch: int) -> void:
    if state.game_over or not hud.builder.visible or hud.builder.slot != index:
        return
    if index < 0 or index >= arena.defenses.slots.size():
        return
    var tower := arena.defenses.slots[index]
    if tower and tower.evolve(branch, arena.skills):
        hud.builder.hide()
        hud.update_pads(arena.defenses)
        hud.show_status(tr("Эволюция   •   %s") % tr(tower.title()))


func _build(index: int, kind: int) -> void:
    if state.game_over or not hud.builder.visible or hud.builder.slot != index:
        return
    var sites := arena.defenses
    var price := sites.price(index, kind, state.programs)
    if price < 0 or state.credits < price:
        return
    state.credits -= price
    sites.install(index, kind, arena, arena.launch)
    arena.sync_weapons()
    sites.free_build = false
    state.changed.emit()
    hud.builder.hide()
    hud.update_pads(sites)
    var tower := sites.slots[index]
    hud.show_status(tr("%s   •   Уровень %d") % [tr(tower.spec.title), tower.level])
    if tower.can_evolve():
        _open_pad(index)


func _purchase(upgrade: RunState.Upgrade) -> void:
    if state.game_over or _paused():
        return
    if not state.purchase(upgrade):
        hud.show_status(tr("Не хватает лома. Нужно %d.") % state.price(upgrade), true)
    elif upgrade == RunState.Upgrade.DAMAGE:
        hud.show_status(tr("Урон корабля увеличен."))
    else:
        arena.turret.attack_range = state.turret_range
        hud.show_status(tr("Дальность корабля увеличена."))


func _on_reactor_damaged(amount: int) -> void:
    _health()
    hud.show_status(tr("Корабль атакуют! Урон %d") % amount, true)


func _kill(boss: bool, bonus: int, sample: bool) -> void:
    var extra := bonus + (2 if "salvager" in arena.skills else 0)
    if "tax" in arena.skills and (state.total_kills + 1) % 10 == 0:
        extra += 4 * (RunState.KILL_REWARD + extra + (RunState.BOSS_REWARD if boss else 0))
    state.record_kill(boss, extra)
    if state.total_kills % 15 == 0 and "repairbot" in arena.skills:
        reactor.repair(6)
    if state.total_kills % 100 == 0 and "doom" in arena.skills:
        arena.support.wipes += 1
    if state.total_kills == 4:
        _award()
    if sample:
        var found := research.fauna.gain()
        if not found.is_empty():
            hud.show_status(tr("Новый вид • %s. Добавить в лаборатории [B]") % found)
            _save()
        elif research.fauna.samples % 25 == 0:
            _save()
    if "leech" in state.programs and state.total_kills % 10 == 0:
        reactor.repair(5)
    if boss and "symbiosis" in state.programs:
        reactor.repair(30)
    if "pulse" in state.programs:
        hud.display_pulse(ceili(state.pulse_time))


func _pulse() -> void:
    if not "pulse" in state.programs or state.game_over or _paused() or state.pulse_time > 0:
        return
    state.pulse_time = 24
    arena.pulse()
    hud.display_pulse(ceili(state.pulse_time))


func _defeat() -> void:
    var reward := 1 + int(state.wave / 2) + int(state.total_kills / 20) + state.bonus
    research.points += reward
    research.carry = mini(40, int(state.credits / 5)) if "cargo" in state.programs else 0
    var records: Array[String] = []
    if state.wave > research.best_wave:
        records.append(tr("волна"))
        research.best_wave = state.wave
    if state.total_kills > research.best_kills:
        records.append(tr("убийства"))
        research.best_kills = state.total_kills
    if arena.total_damage > research.best_damage:
        records.append(tr("урон"))
        research.best_damage = arena.total_damage
    var saved := research.save_profile()
    if not saved:
        research.writable = false
    hud.show_status(tr("Корабль уничтожен. Попробуй ещё раз."), true)
    _sync_radio()
    hud.results.present(state, arena, research, reward, saved, records)


func _process(delta: float) -> void:
    if state.game_over or _paused():
        return
    state.elapsed += delta
    if state.pulse_time > 0:
        var remaining := ceili(state.pulse_time)
        state.pulse_time = maxf(0.0, state.pulse_time - delta)
        if remaining != ceili(state.pulse_time):
            hud.display_pulse(ceili(state.pulse_time))
    if lure_time > 0.0:
        var seconds := ceili(lure_time)
        lure_time = maxf(0, lure_time - delta)
        if ceili(lure_time) != seconds:
            hud.update_lure(ceili(lure_time))
    spawn_timer -= delta
    if spawn_timer <= 0.0:
        _spawn()
        spawn_timer = director.interval(state.wave)
    arena.advance(delta, state.turret_damage)
    if arena.boss:
        var boss := arena.boss
        hud.display_boss(boss.spec.title, boss.hp + boss.armor, boss.max_hp + boss.spec.armor)
    elif hud.boss_bar.visible:
        hud.boss_bar.hide()
    var hint := arena.encounters.hint()
    hud.telegraph.visible = not hint.is_empty() and reactor.hp > 0
    hud.telegraph.text = hint
    var previous_wave := state.wave
    var awaiting_boss := state.wave % Director.BOSS_PERIOD == 0 and director.index == 0
    state.finish_frame(reactor.hp == 0, arena.boss != null or awaiting_boss)
    if state.game_over:
        _defeat()
    elif state.wave != previous_wave:
        director.index = 0
        _award(previous_wave % Director.BOSS_PERIOD == 0)
        if "grant_run" in arena.skills:
            state.earn(15)
            state.changed.emit()
        arena.signals_log.begin(state.wave)
        _sync_radio()
        arena.begin_wave(state.wave)
        hud.update_pads(arena.defenses)
        if state.wave % Director.BOSS_PERIOD == 0:
            hud.show_status(tr("Босс • %s. Стреляй во время заряда, чтобы сорвать атаку!") % Director.chief(state.wave).title, true)
        else:
            var text := tr("Волна %d. Врагов становится больше.") % state.wave
            if arena.signals_log.current >= 0:
                text = tr("Волна %d • Поступил сигнал [E]. Решение доступно до конца волны.") % state.wave
            hud.show_status(text)
