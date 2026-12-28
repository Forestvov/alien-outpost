extends Node2D

const RunState := preload("res://run/run_state.gd")
const Arena := preload("res://world/arena.gd")
const Reactor := preload("res://world/reactor.gd")
const Hud := preload("res://ui/hud.gd")

var state := RunState.new()
var spawn_timer: float

@onready var arena: Arena = $Arena
@onready var reactor: Reactor = $Arena/Reactor
@onready var hud: Hud = $HUD


func _ready() -> void:
    hud.upgrade_requested.connect(_purchase)
    hud.restart_requested.connect(_restart)
    state.changed.connect(hud.display_run.bind(state))
    arena.enemy_killed.connect(state.record_kill)
    reactor.damaged.connect(_on_reactor_damaged)
    _restart()


func _restart() -> void:
    spawn_timer = 1.0
    state.reset()
    arena.reset(state.turret_range)
    hud.display_health(reactor.hp, Reactor.MAX_HP)
    hud.show_status(tr("Защити реактор. Турель стреляет автоматически."))


func _purchase(upgrade: RunState.Upgrade) -> void:
    if state.game_over:
        return
    if not state.purchase(upgrade):
        hud.show_status(tr("Не хватает ресурсов: нужно %d.") % state.price(upgrade), true)
    elif upgrade == RunState.Upgrade.DAMAGE:
        hud.show_status(tr("Урон турели увеличен."))
    else:
        arena.turret.attack_range = state.turret_range
        hud.show_status(tr("Дальность турели увеличена."))


func _on_reactor_damaged(amount: int) -> void:
    hud.display_health(reactor.hp, Reactor.MAX_HP)
    hud.show_status(tr("Реактор атакуют! Урон: %d") % amount, true)


func _process(delta: float) -> void:
    if state.game_over:
        return

    spawn_timer -= delta
    if spawn_timer <= 0.0:
        arena.spawn_enemy(state.wave)
        spawn_timer = maxf(0.45, 1.65 - float(state.wave) * 0.055)

    arena.advance(delta, state.turret_damage)
    var previous_wave := state.wave
    state.finish_frame(reactor.hp == 0)
    if state.game_over:
        hud.show_status(tr("Реактор уничтожен. Попробуй ещё раз."), true)
    elif state.wave != previous_wave:
        hud.show_status(tr("Волна %d. Врагов становится больше.") % state.wave)
