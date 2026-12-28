extends Node2D

const RunState := preload("res://run/run_state.gd")
const Arena := preload("res://world/arena.gd")
const Reactor := preload("res://world/reactor.gd")
const Hud := preload("res://ui/hud.gd")
const Research := preload("res://progression/research.gd")
const Director := preload("res://run/wave_director.gd")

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
    hud.upgrade_requested.connect(_purchase)
    hud.restart_requested.connect(_restart)
    hud.pad_requested.connect(_open_pad)
    hud.builder.requested.connect(_build)
    hud.research_requested.connect(_research)
    hud.pulse_requested.connect(_pulse)
    state.changed.connect(hud.display_run.bind(state))
    arena.enemy_killed.connect(_kill)
    reactor.damaged.connect(_on_reactor_damaged)
    reactor.repaired.connect(_health)
    reactor.blocked.connect(func() -> void: hud.show_status(tr("Купол поглотил удар.")))
    for index in hud.pads.size():
        hud.pads[index].mouse_entered.connect(_preview.bind(index))
        hud.pads[index].mouse_exited.connect(_preview.bind(-1))
    hud.range_button.mouse_entered.connect(_preview.bind(hud.pads.size()))
    hud.range_button.mouse_exited.connect(_preview.bind(-1))
    _restart()


func _preview(index: int) -> void:
    arena.preview = index if not state.game_over else -1
    arena.queue_redraw()


func _restart() -> void:
    hud.research.hide()
    hud.builder.hide()
    spawn_timer = 1.0
    director.index = 0
    state.reset(research.build(), research.carry)
    if research.carry > 0:
        research.carry = 0
        if not research.save_profile():
            research.writable = false
    arena.reset(state.turret_range, state.programs)
    _health()
    hud.update_pads(arena.defenses)
    hud.display_pulse(0)
    hud.boss_bar.hide()
    if research.writable:
        hud.show_status(tr("Нажми «+» на площадке. Первая постройка бесплатна."))
    else:
        hud.show_status(tr("Не удалось открыть сохранение. Прогресс не записывается."), true)


func _health() -> void:
    hud.display_health(reactor.hp, Reactor.MAX_HP)


func _paused() -> bool:
    return hud.builder.visible or hud.research.visible


func _unhandled_key_input(event: InputEvent) -> void:
    if not event is InputEventKey or not event.pressed or event.echo:
        return
    match event.physical_keycode:
        KEY_ESCAPE:
            hud.builder.hide()
            hud.research.hide()
        KEY_T:
            _research()
        KEY_Q:
            _pulse()
        KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
            _open_pad(event.physical_keycode - KEY_1)


func _research() -> void:
    if hud.research.visible:
        hud.research.hide()
    else:
        hud.builder.hide()
        hud.research.open(research, state.game_over)


func _open_pad(index: int) -> void:
    if state.game_over or hud.research.visible:
        return
    hud.builder.open(index, arena.defenses, state.credits, state.programs)


func _build(index: int, kind: int) -> void:
    if state.game_over or not hud.builder.visible or hud.builder.slot != index:
        return
    var sites := arena.defenses
    var price := sites.price(index, kind, state.programs)
    if price < 0 or state.credits < price:
        return
    state.credits -= price
    sites.install(index, kind, arena, arena.launch)
    sites.free_build = false
    state.changed.emit()
    hud.builder.hide()
    hud.update_pads(sites)
    hud.show_status(tr("%s   •   Уровень %d") % [sites.slots[index].spec.title, sites.slots[index].level])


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


func _kill(boss: bool) -> void:
    state.record_kill(boss)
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
    var saved := research.save_profile()
    if not saved:
        research.writable = false
    hud.show_status(tr("Корабль уничтожен. Попробуй ещё раз."), true)
    hud.show_results(state, reward, saved)


func _process(delta: float) -> void:
    if state.game_over or _paused():
        return
    if state.pulse_time > 0:
        var remaining := ceili(state.pulse_time)
        state.pulse_time = maxf(0.0, state.pulse_time - delta)
        if remaining != ceili(state.pulse_time):
            hud.display_pulse(ceili(state.pulse_time))
    spawn_timer -= delta
    if spawn_timer <= 0.0:
        arena.spawn_enemy(state.wave, director.next_enemy(state.wave))
        spawn_timer = director.interval(state.wave)
    arena.advance(delta, state.turret_damage)
    if arena.boss:
        var boss := arena.boss
        hud.display_boss(boss.spec.title, boss.hp + boss.armor, boss.max_hp + boss.spec.armor)
    elif hud.boss_bar.visible:
        hud.boss_bar.hide()
    var previous_wave := state.wave
    state.finish_frame(reactor.hp == 0, arena.boss != null)
    if state.game_over:
        _defeat()
    elif state.wave != previous_wave:
        director.index = 0
        arena.begin_wave(state.wave)
        hud.update_pads(arena.defenses)
        if state.wave % Director.BOSS_PERIOD == 0:
            hud.show_status(tr("Босс! Директор кратера требует освободить парковку."), true)
        else:
            hud.show_status(tr("Волна %d. Врагов становится больше.") % state.wave)
