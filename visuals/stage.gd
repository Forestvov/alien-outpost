extends Node3D

const Arena := preload("res://world/arena.gd")
const Critters := preload("res://visuals/critters.gd")
const Courier := preload("res://visuals/courier.gd")
const Moon := preload("res://visuals/moon.gd")
const Ink := preload("res://visuals/ink.gd")
const Models := preload("res://visuals/models.gd")
const Geo := preload("res://visuals/facets.gd")
const Turret := preload("res://combat/turret.gd")

var camera: Camera3D
var mounts: Dictionary[int, ArrayMesh] = {}
var bodies: Array[ArrayMesh] = []
var guns: Dictionary[int, ArrayMesh] = {}
var shadow: ArrayMesh
var flame: ArrayMesh
var smoke: Array[MeshInstance3D] = []
@onready var arena: Arena = $"../Arena"


func _ready() -> void:
    if DisplayServer.get_name() == "headless":
        set_process(false)
        return
    get_viewport().msaa_3d = Viewport.MSAA_2X
    camera = Camera3D.new()
    add_child(camera)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 720
    camera.far = 4000
    camera.position = Vector3(0, 900, 1558.846)
    camera.look_at(Vector3.ZERO)
    camera.current = true
    Ink.attach(camera)
    add_child(Moon.ground())
    _instance(self, Moon.new().build(arena.defenses.PADS))
    add_child(Moon.parking_sign())
    var vapor := Courier.exhaust()
    for i in 4:
        smoke.append(_instance(self, vapor))
    var ship := _instance(self, Courier.build())
    ship.position = ground(arena.reactor.position)
    ship.rotation.y = -0.67
    for i in Critters.Kind.size():
        bodies.append(Critters.new().build(i as Critters.Kind))
    for variant in [1, 2]:
        bodies.append(Critters.new().build(Critters.Kind.BOSS, variant))
    var shape := Geo.new()
    shape.disk(Vector3.ZERO, Vector2(20, 16), Color("56314f"))
    shadow = shape.finish()
    var shot := Geo.new()
    shot.orb(Vector3.ZERO, Vector3(11, 7, 7), Color("fff289"), 6)
    flame = shot.finish()
    # The built-in mount and flash persist across every run.
    _draw_gun(arena.turret)


func ground(point: Vector2) -> Vector3:
    return Vector3(point.x - 640, 0, 2 * (point.y - 360))


func _instance(parent: Node, mesh: ArrayMesh) -> MeshInstance3D:
    var model := MeshInstance3D.new()
    model.mesh = mesh
    parent.add_child(model)
    return model


func _process(_delta: float) -> void:
    camera.h_offset = -arena.position.x
    camera.v_offset = arena.position.y
    # Use the arena clock so pausing and restart also stop and reset the plume.
    for i in smoke.size():
        var t := fmod(arena.fx.phase * 0.47 + i * 0.25, 1.0)
        var size := 0.06 + sin(PI * t) * 0.87
        smoke[i].scale = Vector3.ONE * size
        smoke[i].position = Vector3(-112 - 51 * t + sin(t * TAU) * 8, 24 + 74 * t, -14)
    for enemy in arena.enemies:
        var model := enemy.get_node_or_null("Body") as MeshInstance3D
        if not model:
            var variant: int = enemy.spec.variant
            var body_id: int = int(enemy.spec.kind) if variant == 0 else Critters.Kind.size() + variant - 1
            model = _instance(enemy, bodies[body_id])
            model.name = "Body"
            model.scale = Vector3.ONE * enemy.size_factor
            var mark := _instance(enemy, shadow)
            mark.name = "Shadow"
            mark.scale = model.scale
        var p := ground(enemy.position)
        var pace := 15.0 if enemy.spec.kind == Critters.Kind.RUNNER else 8.5
        var step := sin(enemy.age * pace) if enemy.frozen <= 0.0 else 0.0
        # Match the actual attack clock, including the longer spitter recovery.
        var ranged := enemy.spec.kind == Critters.Kind.SPITTER
        var cycle := 1.6 if ranged else enemy.ATTACK_INTERVAL
        var strike := maxf(0, 1.0 - (cycle - enemy.attack_timer) / 0.22)
        var windup := 0.0
        if enemy.attack_timer > 0 and enemy.attack_timer < 0.22:
            windup = sin(PI * enemy.attack_timer / 0.22)
        if enemy.frozen > 0 or not arena.fx.motion:
            windup = 0
            strike = 0
        var kick := strike * (-11.0 if ranged else 16.0) - windup * 6.0
        var lunge := p.direction_to(ground(arena.reactor.position)) * kick
        model.position = p + lunge + Vector3.UP * (2.0 + 2.0 * step)
        model.rotation.z = step * 0.11 + enemy.flash * 1.45
        model.rotation.y = clampf((640 - enemy.position.x) * 0.0016, -0.6, 0.6)
        enemy.get_node("Shadow").position = p + Vector3.UP * 1.0
        model.position.y += 52.0 * enemy.flash
        var squash := step * 0.068 - enemy.flash * 0.9 - windup * 0.20 + strike * 0.16
        var size := enemy.size_factor * (0.92 if enemy.slow > 0.0 else 1.0)
        model.scale = Vector3(1.0 - squash * 0.5, 1.0 + squash, 1.0 - squash * 0.5) * size
    _draw_gun(arena.turret)
    for tower in arena.defenses.slots:
        if tower:
            _draw_gun(tower)


func _draw_gun(tower: Turret) -> void:
    var model := tower.get_node_or_null("Weapon") as MeshInstance3D
    var kind := int(tower.spec.kind) if tower.spec else -1
    var key := (kind + 1) * 10 + tower.level + 100 * tower.form
    if not guns.has(key):
        guns[key] = Models.gun(kind, tower.level, false, tower.form)
    if not model:
        model = _instance(tower, guns[key])
        model.name = "Weapon"
        var flare := _instance(model, flame)
        flare.name = "Flash"
        flare.position = Vector3(42, 26 if tower.spec else Models.SHIP_BARREL, 0)
    if tower.spec:
        var mount := tower.get_node_or_null("Mount") as MeshInstance3D
        if not mounts.has(key):
            mounts[key] = Models.gun(kind, tower.level, true, tower.form)
        if not mount:
            mount = _instance(tower, mounts[key])
            mount.name = "Mount"
            mount.position = ground(tower.position) + Vector3.UP * 9
        if mount.mesh != mounts[key]:
            mount.mesh = mounts[key]
    if model.mesh != guns[key]:
        model.mesh = guns[key]
    var flare := model.get_node("Flash") as MeshInstance3D
    flare.visible = tower.flash > 0.0
    if flare.visible:
        flare.scale = Vector3(0.35 + tower.flash * 14, 0.45 + tower.flash * 6, 1)
    model.position = ground(tower.position) + Vector3.UP * (9 if tower.spec else Models.SHIP_MOUNT)
    model.rotation.y = -atan2(tower.aim.y * 2, tower.aim.x)
    var recoil := pow(tower.flash * 10, 2)
    model.position -= model.basis.x * recoil * (8.0 if kind in [1, 4, 7] else 4.5)
