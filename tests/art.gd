extends SceneTree

const Main := preload("res://scripts/main.gd")
const Stage := preload("res://visuals/stage.gd")
const Critters := preload("res://visuals/critters.gd")
const Courier := preload("res://visuals/courier.gd")
const Models := preload("res://visuals/models.gd")
const Moon := preload("res://visuals/moon.gd")
const Evolution := preload("res://data/defenses/evolution.gd")
const Defenses := preload("res://run/defenses.gd")

var checked := 0
var failed := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(ok: bool, label: String) -> void:
    checked += 1
    if not ok:
        failed += 1
        printerr("FAIL: ", label)


func _mesh(mesh: ArrayMesh, label: String) -> void:
    var bounds := mesh.get_aabb()
    _check(mesh.get_surface_count() == 1 and bounds.is_finite() and bounds.has_volume()
        and mesh.surface_get_material(0) is ShaderMaterial, label)


func _run() -> void:
    _mesh(Courier.build(), "Courier")
    _mesh(Courier.exhaust(), "Exhaust")
    _mesh(Moon.new().build(Defenses.PADS), "Site")
    var sign := Moon.parking_sign()
    _mesh(sign.mesh as ArrayMesh, "Parking sign")
    sign.free()
    var plane := Moon.ground()
    var paint := plane.mesh.surface_get_material(0) as StandardMaterial3D
    _check(paint.albedo_texture != null and paint.albedo_texture.get_width() >= 1280, "Ground texture")
    plane.free()
    for i in Critters.Kind.size():
        _mesh(Critters.new().build(i as Critters.Kind), "Enemy %d" % i)
    for variant in [1, 2]:
        _mesh(Critters.new().build(Critters.Kind.BOSS, variant), "Boss %d" % variant)
    _mesh(Models.gun(-1, 1), "Ship cannon")
    for kind in Defenses.OPTIONS.size():
        _mesh(Models.gun(kind, 1), "Gun %d" % kind)
        _mesh(Models.gun(kind, 1, true), "Mount %d" % kind)
        for form: Evolution.Form in Evolution.PAIRS[kind]:
            _mesh(Models.gun(kind, 3, false, form), Evolution.TITLES[form])
    if DisplayServer.get_name() != "headless":
        await _window()
    print("Art checks: %d passed, %d failed" % [checked - failed, failed])
    quit(1 if failed else 0)


func _window() -> void:
    var game := load("res://main.tscn").instantiate() as Main
    game.research.path = ""
    root.add_child(game)
    game.set_process(false)
    var stage := game.get_node("Stage") as Stage
    await process_frame
    await process_frame
    for i in Defenses.PADS.size():
        var pad: Vector2 = Defenses.PADS[i]
        var pixel := stage.camera.unproject_position(stage.ground(pad))
        _check(pixel.distance_to(pad) < 0.5, "Pad alignment %d" % i)
        var button := game.hud.pads[i]
        _check(button.get_global_rect().has_point(pixel + Vector2.DOWN * 24), "Pad control %d" % i)
    var enemy := game.arena.spawn_enemy(1)
    enemy.mutate(3, 0)
    game._process(0.1)
    await process_frame
    await process_frame
    var body := enemy.get_node("Body") as MeshInstance3D
    _check(body.scale.x > 1.4, "Mutated body")
    game._guide()
    var puff := stage.smoke.front() as MeshInstance3D
    var location := puff.position
    game._process(0.5)
    await process_frame
    await process_frame
    _check(puff.position.is_equal_approx(location), "Paused exhaust")
    game._restart()
    await process_frame
    _check(not is_instance_valid(body), "No surviving body")
