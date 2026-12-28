extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Turret := preload("res://combat/turret.gd")
const Projectile := preload("res://combat/projectile.gd")
const Reactor := preload("res://world/reactor.gd")
const Director := preload("res://run/wave_director.gd")
const Defenses := preload("res://run/defenses.gd")
const ENEMY_SCENE := preload("res://combat/enemy.tscn")
const PROJECTILE_SCENE := preload("res://combat/projectile.tscn")

signal enemy_killed(boss: bool)

var defenses := Defenses.new()
var skills: Array[String] = []
var enemies: Array[Enemy] = []
var shots: Array[Projectile] = []
var effects: Array[Vector4] = []
var colors: Array[Color] = []
var boss: Enemy
var preview := -1

@onready var reactor: Reactor = $Reactor
@onready var turret: Turret = $Turret
@onready var enemy_layer: Node2D = $Enemies
@onready var shot_layer: Node2D = $Projectiles


func _ready() -> void:
    turret.position = reactor.position
    turret.fired.connect(launch)


func reset(attack_range: float, programs: Array[String] = []) -> void:
    for shot in shots:
        shot.free()
    shots.clear()
    enemies.clear()
    for enemy in enemy_layer.get_children():
        enemy.free()
    effects.clear()
    colors.clear()
    defenses.reset()
    skills = programs
    boss = null
    preview = -1
    reactor.reset(skills)
    turret.cooldown = 0.0
    turret.flash = 0.0
    turret.shot_count = 0
    turret.aim = Vector2.RIGHT
    turret.split_period = 2 if "salvo" in skills else (4 if "fork" in skills else 0)
    turret.attack_range = attack_range
    queue_redraw()


func begin_wave(wave: int) -> void:
    reactor.barrier = "shield" in skills
    if "patch" in skills:
        reactor.repair(8)
    defenses.automate(wave, skills, self, launch)


func spawn_enemy(wave: int, spec: Director.Spec = Director.CRAWLER) -> Enemy:
    var enemy := ENEMY_SCENE.instantiate() as Enemy
    enemy.setup(wave, _spawn_position(), spec)
    enemy.died.connect(_on_enemy_died.bind(enemy))
    enemy.struck.connect(_on_strike)
    enemy.tree_exiting.connect(_unregister_enemy.bind(enemy))
    enemies.append(enemy)
    enemy_layer.add_child(enemy)
    if spec.kind == Director.Spec.Kind.BOSS:
        boss = enemy
    return enemy


func _on_strike(point: Vector2) -> void:
    _effect(point, 26, -1)


func _unregister_enemy(enemy: Enemy) -> void:
    enemies.erase(enemy)
    if boss == enemy:
        boss = null


func _on_enemy_died(enemy: Enemy) -> void:
    var is_boss := enemy == boss
    enemy_layer.remove_child(enemy)
    enemy.queue_free()
    _effect(enemy.position, 38.0 * enemy.size_factor, 1)
    if "spores" in skills:
        _area(enemy.position, 100, 0, 2.0)
    enemy_killed.emit(is_boss)


func launch(origin: Vector2, target: Enemy, source: Turret = null) -> void:
    var shot := PROJECTILE_SCENE.instantiate() as Projectile
    shot.position = origin
    shot.target = target
    shot.source = source
    var gun := source if source else turret
    # Match the orthographic muzzle in screen space without changing flight time.
    var barrel := Vector2(gun.aim.x, gun.aim.y * 2.0).normalized()
    var mount_height := 35.0 if source else 69.0
    var muzzle := gun.position + Vector2(barrel.x * 36, barrel.y * 18 - mount_height * 0.866)
    shot.visual_offset = muzzle - origin + Vector2(0, 16)
    if source and source.spec:
        shot.tint = source.spec.tint
    shots.append(shot)
    shot_layer.add_child(shot)


func pulse() -> void:
    var radius := 800 if "nova" in skills else 235
    _area(reactor.position, radius, 3, 5.0 if "icewave" in skills else 0.0)
    _effect(reactor.position, radius, 2)


func _area(center: Vector2, radius: float, damage: int, slow: float, exclude: Enemy = null) -> void:
    for i in range(enemies.size() - 1, -1, -1):
        var enemy := enemies[i]
        if enemy != exclude and enemy.position.distance_squared_to(center) <= radius * radius:
            enemy.slow = maxf(enemy.slow, slow)
            if damage > 0:
                enemy.take_damage(damage)


func _impact(shot: Projectile) -> void:
    var tower := shot.source
    if tower and tower.spec and tower.spec.splash > 0.0:
        var spec := tower.spec
        _area(shot.position, spec.splash, spec.power + tower.level - 1, spec.chill, shot.target)
        _effect(shot.position, spec.splash, 2 if spec.chill > 0 else -1)
    elif not tower and "blast" in skills:
        _area(shot.position, 65, 1, 0.0, shot.target)
        _effect(shot.position, 65, -1)
    else:
        _effect(shot.position, 15, 2)


func advance(delta: float, damage: int) -> void:
    for i in range(effects.size() - 1, -1, -1):
        effects[i].w += delta * 4.0
        if effects[i].w >= 1.0:
            effects.remove_at(i)
            colors.remove_at(i)
    for i in range(enemies.size() - 1, -1, -1):
        enemies[i].advance(delta, reactor)
    turret.advance(delta, enemies)
    for tower in defenses.slots:
        if tower:
            tower.advance(delta, enemies)
    for i in range(shots.size() - 1, -1, -1):
        var shot := shots[i]
        if shot.advance(delta, damage, skills):
            if shot.impact:
                _impact(shot)
            shots.remove_at(i)
            shot.free()
    queue_redraw()


func _spawn_position() -> Vector2:
    var side := randi() % 4
    match side:
        0: return Vector2(randf_range(250, 1030), 121)
        1: return Vector2(1080, randf_range(180, 590))
        2: return Vector2(randf_range(250, 1030), 590)
        3: return Vector2(200, randf_range(180, 590))
    return Vector2.ZERO


# Pack short-lived rings as position, radius and age. Keep lights out of the hot path.
func _effect(point: Vector2, radius: float, kind: int) -> void:
    if effects.size() >= 80:
        return
    effects.append(Vector4(point.x, point.y - 14, radius, 0.0))
    colors.append(Color("8afa42") if kind == 1 else (Color("55faff") if kind == 2 else Color("ff8549")))


func _draw() -> void:
    if preview >= 0:
        var weapon := turret if preview == Defenses.PADS.size() else defenses.slots[preview]
        if weapon:
            var color := weapon.spec.tint if weapon.spec else Color("75ffe6")
            draw_circle(weapon.position, weapon.attack_range, Color(color, 0.045))
            draw_arc(weapon.position, weapon.attack_range, 0, TAU, 96, Color(color, 0.7), 1.5, true)
    for i in effects.size():
        var fx := effects[i]
        var p := Vector2(fx.x, fx.y)
        var color := Color(colors[i], 1.0 - fx.w)
        var r := fx.z * (0.15 + 0.85 * fx.w)
        draw_arc(p, r, 0, TAU, 30, color, 3.0, true)
        for j in 7:
            var d := Vector2.from_angle(j * TAU / 7)
            draw_line(p + d * r, p + d * (r + 9), color, 2.5)
