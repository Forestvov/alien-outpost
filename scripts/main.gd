extends Node2D

const RunState := preload("res://run/run_state.gd")
const Arena := preload("res://world/arena.gd")
const Reactor := preload("res://world/reactor.gd")
const Hud := preload("res://ui/hud.gd")

var state := RunState.new()
var fire_cooldown: float
var spawn_timer: float
var enemies: Array[Dictionary] = []
var shots: Array[Dictionary] = []

@onready var arena: Arena = $Arena
@onready var reactor: Reactor = $Arena/Reactor
@onready var hud: Hud = $HUD


func _ready() -> void:
    hud.upgrade_requested.connect(_purchase)
    hud.restart_requested.connect(_restart)
    state.changed.connect(hud.display_run.bind(state))
    reactor.damaged.connect(_on_reactor_damaged)
    _restart()


func _restart() -> void:
    fire_cooldown = 0.0
    spawn_timer = 1.0
    enemies.clear()
    shots.clear()
    reactor.reset()
    state.reset()
    hud.display_health(reactor.hp, Reactor.MAX_HP)
    hud.show_status(tr("Защити реактор. Турель стреляет автоматически."))
    queue_redraw()


func _purchase(upgrade: RunState.Upgrade) -> void:
    if state.game_over:
        return
    if not state.purchase(upgrade):
        hud.show_status(tr("Не хватает ресурсов: нужно %d.") % state.price(upgrade), true)
    elif upgrade == RunState.Upgrade.DAMAGE:
        hud.show_status(tr("Урон турели увеличен."))
    else:
        hud.show_status(tr("Дальность турели увеличена."))


func _on_reactor_damaged(amount: int) -> void:
    hud.display_health(reactor.hp, Reactor.MAX_HP)
    hud.show_status(tr("Реактор атакуют! Урон: %d") % amount, true)


func _process(delta: float) -> void:
    if state.game_over:
        return

    spawn_timer -= delta
    fire_cooldown -= delta
    if spawn_timer <= 0.0:
        _spawn_enemy()
        spawn_timer = maxf(0.45, 1.65 - float(state.wave) * 0.055)

    _move_enemies(delta)
    if fire_cooldown <= 0.0:
        _try_fire()
        fire_cooldown = 0.55
    _move_shots(delta)

    var previous_wave := state.wave
    state.finish_frame(reactor.hp == 0)
    if state.game_over:
        hud.show_status(tr("Реактор уничтожен. Попробуй ещё раз."), true)
    elif state.wave != previous_wave:
        hud.show_status(tr("Волна %d. Врагов становится больше.") % state.wave)
    queue_redraw()


func _move_enemies(delta: float) -> void:
    for i in range(enemies.size() - 1, -1, -1):
        var enemy: Dictionary = enemies[i]
        var pos: Vector2 = enemy["pos"]
        var direction := (reactor.position - pos).normalized()
        pos += direction * float(enemy["speed"]) * delta
        enemy["pos"] = pos
        enemy["attack_timer"] = float(enemy["attack_timer"]) - delta
        if pos.distance_to(reactor.position) < 52.0 and float(enemy["attack_timer"]) <= 0.0:
            reactor.take_damage(int(enemy["damage"]))
            enemy["attack_timer"] = 0.9


func _move_shots(delta: float) -> void:
    for i in range(shots.size() - 1, -1, -1):
        var shot: Dictionary = shots[i]
        var target_id: int = int(shot["target"])
        var target_index := _find_enemy(target_id)
        if target_index == -1:
            shots.remove_at(i)
            continue
        var target_pos: Vector2 = enemies[target_index]["pos"]
        var shot_pos: Vector2 = shot["pos"]
        shot_pos = shot_pos.move_toward(target_pos, 620.0 * delta)
        shot["pos"] = shot_pos
        if shot_pos.distance_to(target_pos) < 16.0:
            enemies[target_index]["hp"] = int(enemies[target_index]["hp"]) - state.turret_damage
            shots.remove_at(i)
            if int(enemies[target_index]["hp"]) <= 0:
                enemies.remove_at(target_index)
                state.record_kill()


func _spawn_enemy() -> void:
    var pos := arena.spawn_position()
    var wave := state.wave
    var hp := 2 + int(wave / 3)
    enemies.append({
        "id": randi(),
        "pos": pos,
        "hp": hp,
        "max_hp": hp,
        "speed": 24.0 + min(wave * 1.4, 24.0),
        "damage": 4 + int(wave / 4),
        "attack_timer": 0.0
    })


func _try_fire() -> void:
    var best_index := -1
    var best_distance := state.turret_range
    for i in range(enemies.size()):
        var distance: float = reactor.position.distance_to(enemies[i]["pos"])
        if distance < best_distance:
            best_distance = distance
            best_index = i
    if best_index >= 0:
        shots.append({
            "pos": reactor.position + Vector2(0, -18),
            "target": int(enemies[best_index]["id"])
        })


func _find_enemy(id: int) -> int:
    for i in range(enemies.size()):
        if int(enemies[i]["id"]) == id:
            return i
    return -1


func _draw() -> void:
    draw_arc(reactor.position, state.turret_range, 0, TAU, 96, Color(0.15, 0.8, 0.9, 0.13), 2.0)
    for shot in shots:
        draw_circle(shot["pos"], 5.0, Color(0.3, 0.95, 1.0))
        draw_circle(shot["pos"], 2.0, Color.WHITE)
    for enemy in enemies:
        _draw_enemy(enemy)


func _draw_enemy(enemy: Dictionary) -> void:
    var p: Vector2 = enemy["pos"]
    # Shadow, body, head, glowing eyes.
    draw_filled_ellipse(p + Vector2(0, 12), Vector2(17, 8), Color(0.01, 0.02, 0.025, 0.65))
    draw_colored_polygon(PackedVector2Array([
        p + Vector2(-13, 1), p + Vector2(-8, -15), p + Vector2(0, -21),
        p + Vector2(10, -14), p + Vector2(14, 3), p + Vector2(0, 12)
    ]), Color(0.34, 0.72, 0.43))
    draw_circle(p + Vector2(0, -18), 9, Color(0.48, 0.86, 0.53))
    draw_circle(p + Vector2(-4, -19), 2, Color(0.9, 0.2, 0.18))
    draw_circle(p + Vector2(4, -19), 2, Color(0.9, 0.2, 0.18))
    var ratio := float(enemy["hp"]) / float(enemy["max_hp"])
    draw_rect(Rect2(p + Vector2(-13, -32), Vector2(26, 4)), Color(0.12, 0.08, 0.08))
    draw_rect(Rect2(p + Vector2(-13, -32), Vector2(26.0 * ratio, 4)), Color(0.95, 0.3, 0.22))


func draw_filled_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(24):
        var angle := TAU * float(i) / 24.0
        points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
    draw_colored_polygon(points, color)
