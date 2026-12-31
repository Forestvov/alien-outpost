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
    var previous_ship := Courier.build().surface_get_array_len(0)
    for rank in range(1,6):
        var hull := Courier.build(rank,5,true,true)
        _mesh(hull,"Prestige ship %d" % rank)
        _check(hull.surface_get_array_len(0) > previous_ship,"Additional prestige hardware")
        previous_ship = hull.surface_get_array_len(0)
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
    for kind: Critters.Kind in [Critters.Kind.RUNNER,Critters.Kind.SHELL,Critters.Kind.SPITTER]:
        var rare := Critters.new().build(kind,0,true)
        _mesh(rare, "Rare strain %d" % kind)
        _check(rare.get_aabb().size.y > Critters.new().build(kind).get_aabb().size.y,"Rare silhouette")
    for variant in [1, 2]:
        _mesh(Critters.new().build(Critters.Kind.BOSS, variant), "Boss %d" % variant)
    _mesh(Models.gun(-1, 1), "Ship cannon")
    for kind in Defenses.OPTIONS.size():
        _mesh(Models.gun(kind, 1), "Gun %d" % kind)
        _mesh(Models.gun(kind, 1, true), "Mount %d" % kind)
        var second := Models.gun(kind, 2)
        _mesh(second, "Reinforced %d" % kind)
        _check(second.surface_get_array_len(0) > Models.gun(kind,1).surface_get_array_len(0), "Grade II hardware")
        for form: Evolution.Form in Evolution.PAIRS[kind]:
            var previous := 0
            for grade in [3,4,5]:
                var model := Models.gun(kind, grade, false, form)
                _mesh(model, Evolution.TITLES[form])
                _check(model.surface_get_array_len(0) > previous, "Distinct hardware per grade")
                previous = model.surface_get_array_len(0)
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

    _controls(game)


func _click(point: Vector2) -> void:
    var motion := InputEventMouseMotion.new()
    motion.position = point
    root.push_input(motion, true)
    for down: bool in [true, false]:
        var event := InputEventMouseButton.new()
        event.position = point
        event.button_index = MOUSE_BUTTON_LEFT
        event.pressed = down
        root.push_input(event, true)


func _key(code: Key) -> void:
    for down: bool in [true, false]:
        var event := InputEventKey.new()
        event.physical_keycode = code
        event.pressed = down
        root.push_input(event, true)


func _controls(game: Main) -> void:
    var hud := game.hud
    game.state.kills = 8
    game._process(0.01)
    _click(hud.radio.get_global_rect().get_center())
    _check(hud.transmission.visible and game._paused(), "Read transmission by mouse")
    _key(KEY_ESCAPE)
    _check(not game._paused() and hud.radio.visible, "Postpone signal")
    _key(KEY_E)
    _check(hud.transmission.visible, "Reopen signal by keyboard")
    var credits := game.state.credits
    _click(hud.transmission.decline.get_global_rect().get_center())
    _check(game.state.credits == credits + 5 and not game._paused(), "Decline by mouse")
    _key(KEY_M)
    _check(hud.pick.visible and hud.pick.cards[0].visible, "Open draft by keyboard")
    _click(hud.pick.refresh.get_global_rect().get_center())
    _check(game.modules.rerolls == 1, "Reroll by mouse")
    _click(hud.pick.cards[0].get_global_rect().get_center())
    _check(not game._paused() and game.modules.owned.size() == 1, "Install by mouse")
    game.reactor.hp = 0
    game._process(0.01)
    _check(hud.results.visible, "Report shown")
    _click(hud.results.position + Vector2(640, 522))
    _check(not hud.results.visible and game.state.wave == 1 and game.reactor.hp == 100, "Restart from report")
