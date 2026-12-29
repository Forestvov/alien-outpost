extends SceneTree

const Session := preload("res://scripts/expedition.gd")
var checked := 0
var failed := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(ok: bool, label: String) -> void:
    checked += 1
    if not ok:
        failed += 1
        printerr("FAIL: ",label)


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



func _run() -> void:
    var game := load("res://expedition.tscn").instantiate() as Session
    game.checkpoint.path = ""
    root.add_child(game)
    game.set_process(false)
    await process_frame
    await process_frame
    game.state.credits = 500
    game.state.changed.emit()
    _key(KEY_T)
    _check(game.graph.visible and game.graph.focus == "runner", "technology shortcut")
    _click(game.graph.order.get_global_rect().get_center())
    _check(game.tree.level("runner") == 1 and game.state.credits == 470, "purchase")
    _click(game.graph.lower.get_global_rect().get_center())
    _check(game.tree.active("runner") == 0 and game.graph.visible,"tree population")
    _click(game.graph.raise.get_global_rect().get_center())
    _check(game.tree.active("runner") == 1, "restore weight")
    _click(game.graph.tabs[1].get_global_rect().get_center())
    _check(game.graph.branch == 1,"branch")
    _click(game.graph.sheet.position + game.graph.sheet.size/2 + game.graph.positions["culture"] + game.graph.pan)
    _check(game.graph.focus == "culture", "select node")
    var wheel := InputEventMouseButton.new()
    wheel.position = Vector2(400,300)
    wheel.button_index = MOUSE_BUTTON_WHEEL_UP
    wheel.pressed = true
    root.push_input(wheel,true)
    _check(game.graph.zoom > 1, "zoom")
    _key(KEY_B)
    _check(game.lab.visible and not game.graph.visible,"laboratory")
    _click(game.lab.minus[0].get_global_rect().get_center())
    _check(game.tree.active("crawler") == 0,"focus species")
    _key(KEY_ESCAPE)
    _click(game.trial_button.get_global_rect().get_center())
    _check(game.brief.visible,"preview")
    _click(game.brief.confirm.get_global_rect().get_center())
    _check(game.trials.mode == Session.Mode.COUNTDOWN, "countdown")
    _key(KEY_J)
    game._process(1)
    _check(game.trials.clock == 3 and game.logbook.visible,"pause")
    _key(KEY_ESCAPE)
    _key(KEY_1)
    _check(game.hud.builder.visible and game.hud.builder.choice[1].disabled,"tower gate")
    _key(KEY_ESCAPE)
    game._finish(false)
    game.trials.cleared = 3
    _key(KEY_W)
    _click(game.brief.confirm.get_global_rect().get_center())
    _key(KEY_K)
    _check(game.graph.permanent and game.state.wallet.amount("core") == 4,"permanent tree")
    _click(game.graph.order.get_global_rect().get_center())
    _check(game.tree.level("forge") == 1, "core spend")
    print("Expedition UI checks: %d passed, %d failed" % [checked-failed,failed])
    quit(1 if failed else 0)
