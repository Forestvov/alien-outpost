extends Node2D

# Alien Outpost
# Controls: upgrades are available through the buttons in the top-left corner.

const TILE_W := 72.0
const TILE_H := 36.0
const GRID_SIZE := 12
const BASE_POS := Vector2(640, 365)

var credits := 0
var base_hp := 100
var wave := 1
var kills := 0
var turret_damage := 1
var turret_range := 310.0
var fire_cooldown := 0.0
var spawn_timer := 1.0
var enemies: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var game_over := false

var hud_label: Label
var status_label: Label
var damage_button: Button
var range_button: Button
var restart_button: Button

func _ready() -> void:
    _make_ui()
    queue_redraw()

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(280, 0)
    layer.add_child(panel)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 8)
    panel.add_child(column)

    var title := Label.new()
    title.text = "ALIEN OUTPOST"
    title.add_theme_font_size_override("font_size", 22)
    column.add_child(title)

    hud_label = Label.new()
    hud_label.add_theme_font_size_override("font_size", 15)
    column.add_child(hud_label)

    var separator := HSeparator.new()
    column.add_child(separator)

    damage_button = Button.new()
    damage_button.pressed.connect(_upgrade_damage)
    column.add_child(damage_button)

    range_button = Button.new()
    range_button.pressed.connect(_upgrade_range)
    column.add_child(range_button)

    status_label = Label.new()
    status_label.text = "Защити реактор. Турель стреляет автоматически."
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.custom_minimum_size = Vector2(250, 42)
    column.add_child(status_label)

    restart_button = Button.new()
    restart_button.text = "Начать заново"
    restart_button.pressed.connect(_restart)
    column.add_child(restart_button)

    _set_game_over(false)
    _update_ui()

func _process(delta: float) -> void:
    if game_over:
        return

    spawn_timer -= delta
    fire_cooldown -= delta

    if spawn_timer <= 0.0:
        _spawn_enemy()
        spawn_timer = max(0.45, 1.65 - float(wave) * 0.055)

    for i in range(enemies.size() - 1, -1, -1):
        var enemy: Dictionary = enemies[i]
        var pos: Vector2 = enemy["pos"]
        var direction := (BASE_POS - pos).normalized()
        pos += direction * float(enemy["speed"]) * delta
        enemy["pos"] = pos
        enemy["attack_timer"] = float(enemy["attack_timer"]) - delta
        if pos.distance_to(BASE_POS) < 52.0:
            if float(enemy["attack_timer"]) <= 0.0:
                base_hp -= int(enemy["damage"])
                enemy["attack_timer"] = 0.9
                status_label.text = "Реактор атакуют! Урон: %d" % int(enemy["damage"])
            enemies[i] = enemy
        else:
            enemies[i] = enemy

    if fire_cooldown <= 0.0:
        _try_fire()
        fire_cooldown = 0.55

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
            enemies[target_index]["hp"] = int(enemies[target_index]["hp"]) - turret_damage
            shots.remove_at(i)
            if int(enemies[target_index]["hp"]) <= 0:
                enemies.remove_at(target_index)
                credits += 5
                kills += 1
            continue
        shots[i] = shot

    if base_hp <= 0:
        base_hp = 0
        _set_game_over(true)
        status_label.text = "Реактор уничтожен. Попробуй ещё раз."
    elif kills >= wave * 8:
        wave += 1
        status_label.text = "Волна %d. Врагов становится больше." % wave
        kills = 0

    _update_ui()
    queue_redraw()

func _spawn_enemy() -> void:
    var side := randi() % 4
    var pos := Vector2.ZERO
    match side:
        0: pos = Vector2(randf_range(250, 1030), 115)
        1: pos = Vector2(1080, randf_range(180, 590))
        2: pos = Vector2(randf_range(250, 1030), 620)
        3: pos = Vector2(200, randf_range(180, 590))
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
    var best_distance := turret_range
    for i in range(enemies.size()):
        var distance: float = BASE_POS.distance_to(enemies[i]["pos"])
        if distance < best_distance:
            best_distance = distance
            best_index = i
    if best_index >= 0:
        shots.append({
            "pos": BASE_POS + Vector2(0, -18),
            "target": int(enemies[best_index]["id"])
        })

func _find_enemy(id: int) -> int:
    for i in range(enemies.size()):
        if int(enemies[i]["id"]) == id:
            return i
    return -1

func _upgrade_damage() -> void:
    if game_over:
        return
    var cost := 20 + turret_damage * 15
    if credits < cost:
        status_label.text = "Не хватает ресурсов: нужно %d." % cost
        return
    credits -= cost
    turret_damage += 1
    status_label.text = "Урон турели увеличен."

func _upgrade_range() -> void:
    if game_over:
        return
    var cost := 25 + int((turret_range - 310.0) / 10.0) * 10
    if credits < cost:
        status_label.text = "Не хватает ресурсов: нужно %d." % cost
        return
    credits -= cost
    turret_range += 35.0
    status_label.text = "Дальность турели увеличена."

func _set_game_over(ended: bool) -> void:
    game_over = ended
    damage_button.disabled = ended
    range_button.disabled = ended
    restart_button.visible = ended

func _restart() -> void:
    credits = 0
    base_hp = 100
    wave = 1
    kills = 0
    turret_damage = 1
    turret_range = 310.0
    fire_cooldown = 0.0
    spawn_timer = 1.0
    enemies.clear()
    shots.clear()
    _set_game_over(false)
    status_label.text = "Защити реактор. Турель стреляет автоматически."
    _update_ui()
    queue_redraw()

func _update_ui() -> void:
    if not is_instance_valid(hud_label):
        return
    hud_label.text = "Ресурсы: %d\nРеактор: %d / 100\nВолна: %d\nУрон турели: %d\nДальность: %d" % [
        credits, base_hp, wave, turret_damage, int(turret_range)
    ]
    damage_button.text = "Улучшить урон (%d)" % (20 + turret_damage * 15)
    range_button.text = "Увеличить дальность (%d)" % (25 + int((turret_range - 310.0) / 10.0) * 10)

func _draw() -> void:
    _draw_ground()
    _draw_base()
    _draw_turret_range()
    for shot in shots:
        draw_circle(shot["pos"], 5.0, Color(0.3, 0.95, 1.0))
        draw_circle(shot["pos"], 2.0, Color.WHITE)
    for enemy in enemies:
        _draw_enemy(enemy)

func _draw_ground() -> void:
    # Diamond-shaped isometric ground tiles.
    for x in range(GRID_SIZE):
        for y in range(GRID_SIZE):
            var p := Vector2(
                640 + (float(x - y) * TILE_W * 0.5),
                330 + (float(x + y - GRID_SIZE) * TILE_H * 0.5)
            )
            var points := PackedVector2Array([
                p + Vector2(0, -TILE_H * 0.5),
                p + Vector2(TILE_W * 0.5, 0),
                p + Vector2(0, TILE_H * 0.5),
                p + Vector2(-TILE_W * 0.5, 0)
            ])
            var shade := 0.12 + float((x + y) % 3) * 0.018
            draw_colored_polygon(points, Color(0.10, 0.18 + shade, 0.20 + shade, 1))
            for k in range(4):
                draw_line(points[k], points[(k + 1) % 4], Color(0.20, 0.32, 0.34, 0.65), 1.0)

    # A few glowing cracks and perimeter lights give the arena some character.
    for i in range(8):
        var x := 300.0 + float(i) * 95.0
        draw_circle(Vector2(x, 590), 3.0, Color(0.1, 0.75, 0.8, 0.45))

func _draw_base() -> void:
    # Shadow and layered reactor platform.
    draw_filled_ellipse(BASE_POS + Vector2(0, 20), Vector2(94, 38), Color(0.015, 0.025, 0.035, 0.7))
    var platform := PackedVector2Array([
        BASE_POS + Vector2(0, -44), BASE_POS + Vector2(88, 0),
        BASE_POS + Vector2(0, 44), BASE_POS + Vector2(-88, 0)
    ])
    draw_colored_polygon(platform, Color(0.20, 0.34, 0.39))
    draw_polyline(PackedVector2Array([platform[0], platform[1], platform[2], platform[3], platform[0]]), Color(0.35, 0.85, 0.88), 3.0)
    draw_rect(Rect2(BASE_POS + Vector2(-30, -58), Vector2(60, 55)), Color(0.16, 0.27, 0.33))
    draw_rect(Rect2(BASE_POS + Vector2(-22, -66), Vector2(44, 18)), Color(0.22, 0.48, 0.54))
    draw_circle(BASE_POS + Vector2(0, -39), 13, Color(0.15, 0.9, 1.0))
    draw_circle(BASE_POS + Vector2(0, -39), 6, Color(0.8, 1.0, 1.0))
    draw_line(BASE_POS + Vector2(-38, -5), BASE_POS + Vector2(38, -5), Color(0.4, 0.85, 0.9), 2.0)

func _draw_turret_range() -> void:
    # Subtle range indicator, intentionally behind the enemies.
    draw_arc(BASE_POS, turret_range, 0, TAU, 96, Color(0.15, 0.8, 0.9, 0.13), 2.0)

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
