extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Turret := preload("res://combat/turret.gd")
const Projectile := preload("res://combat/projectile.gd")
const Reactor := preload("res://world/reactor.gd")
const ENEMY_SCENE := preload("res://combat/enemy.tscn")
const PROJECTILE_SCENE := preload("res://combat/projectile.tscn")

signal enemy_killed

const TILE_W := 72.0
const TILE_H := 36.0
const GRID_SIZE := 12

var enemies: Array[Enemy] = []
var shots: Array[Projectile] = []

@onready var reactor: Reactor = $Reactor
@onready var turret: Turret = $Turret
@onready var enemy_layer: Node2D = $Enemies
@onready var shot_layer: Node2D = $Projectiles


func _ready() -> void:
    turret.position = reactor.position
    turret.fired.connect(launch)


func reset(attack_range: float) -> void:
    for shot in shots:
        shot.free()
    shots.clear()
    enemies.clear()
    for enemy in enemy_layer.get_children():
        enemy.free()
    reactor.reset()
    turret.cooldown = 0.0
    turret.attack_range = attack_range


func spawn_enemy(wave: int) -> Enemy:
    var enemy := ENEMY_SCENE.instantiate() as Enemy
    enemy.setup(wave, _spawn_position())
    enemy.died.connect(_on_enemy_died.bind(enemy))
    enemy.tree_exiting.connect(_unregister_enemy.bind(enemy))
    enemies.append(enemy)
    enemy_layer.add_child(enemy)
    return enemy


func _unregister_enemy(enemy: Enemy) -> void:
    # Despawning a live target also removes it from targeting, without a reward.
    enemies.erase(enemy)


func _on_enemy_died(enemy: Enemy) -> void:
    enemy_layer.remove_child(enemy)
    enemy.queue_free()
    enemy_killed.emit()


func launch(origin: Vector2, target: Enemy) -> void:
    var shot := PROJECTILE_SCENE.instantiate() as Projectile
    shot.position = origin
    shot.target = target
    shots.append(shot)
    shot_layer.add_child(shot)


func advance(delta: float, damage: int) -> void:
    # Keep one ordered simulation pass, including shots fired on this frame.
    for i in range(enemies.size() - 1, -1, -1):
        enemies[i].advance(delta, reactor)
    turret.advance(delta, enemies)
    for i in range(shots.size() - 1, -1, -1):
        var shot := shots[i]
        if shot.advance(delta, damage):
            shots.remove_at(i)
            shot.free()


func _spawn_position() -> Vector2:
    var side := randi() % 4
    match side:
        0: return Vector2(randf_range(250, 1030), 115)
        1: return Vector2(1080, randf_range(180, 590))
        2: return Vector2(randf_range(250, 1030), 620)
        3: return Vector2(200, randf_range(180, 590))
    return Vector2.ZERO


func _draw() -> void:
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
