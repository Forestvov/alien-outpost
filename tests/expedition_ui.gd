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
    var deck := game.cockpit
    _check(not game.hud.get_node("Layout/Stats").visible and not game.hud.get_node("Layout/Actions").visible,"classic rails stay hidden")
    _check(not game.hud.damage_button.is_visible_in_tree() and not game.hud.health_meter.is_visible_in_tree(),"no damage or charge bars")
    _check(deck.hull.is_visible_in_tree() and game.balances.keys == ["scrap"],"hull and starting balance")
    _click(deck.tools.get_global_rect().get_center())
    _check(deck.drawer.visible and not deck.cores.visible,"system shortcuts and hidden locked cores")
    _click(deck.journal.get_global_rect().get_center())
    _check(game.logbook.visible and not deck.drawer.visible,"open journal by mouse")
    _key(KEY_ESCAPE)
    _click(deck.tools.get_global_rect().get_center())
    _key(KEY_ESCAPE)
    _check(not deck.drawer.visible,"escape dismisses shortcuts")
    _click(deck.research.get_global_rect().get_center())
    _check(game.graph.visible,"research by mouse")
    _key(KEY_ESCAPE)
    _key(KEY_H)
    _check(not game.balances.is_visible_in_tree() and deck.hull.is_visible_in_tree(),"compact layout")
    _key(KEY_H)
    _click(game.arena.defenses.PADS[0])
    _check(game.hud.builder.visible and game.hud.builder.slot == 0,"socket center accepts clicks")
    _key(KEY_ESCAPE)
    _check(not game.hud.pads[6].visible,"unavailable outer socket")
    _key(KEY_F)
    _check(game.speed == 2,"double speed")
    _click(game.speed_button.get_global_rect().get_center())
    _check(game.speed == 3,"triple speed")
    _key(KEY_F)
    _check(game.speed == 1,"normal speed")
    game.state.credits = 500
    game.state.changed.emit()
    _key(KEY_T)
    _check(game.graph.visible and game.graph.focus == "runner", "technology shortcut")
    _check(game.graph.positions.size() == 6 and not game.graph.positions.has("culture"),"initial discoveries")
    game.graph._overview()
    _check(not game.graph.positions.has("shell"),"overview hides future species")
    _click(game.graph.order.get_global_rect().get_center())
    _check(game.tree.level("runner") == 1 and game.state.credits == 470, "purchase")
    _click(game.graph.amounts[1].get_global_rect().get_center())
    _check(game.graph.quoted == 3 and game.tree.active("runner") == 1,"bulk preview only")
    _click(game.graph.amounts[0].get_global_rect().get_center())
    _check(game.graph.quoted == 1,"one rank preview")
    _check(game.graph.positions.has("culture") and not game.graph.positions.has("coil"),"neighbors")
    _click(game.graph.sheet.position + game.graph.sheet.size/2 + game.graph.positions["culture"] * game.graph.zoom + game.graph.pan)
    _check(game.graph.focus == "culture", "select node")
    var wheel := InputEventMouseButton.new()
    wheel.position = Vector2(400,300)
    wheel.button_index = MOUSE_BUTTON_WHEEL_UP
    wheel.pressed = true
    root.push_input(wheel,true)
    wheel.pressed = false
    root.push_input(wheel,true)
    _check(game.graph.zoom > 1, "zoom")
    var before := game.graph.pan
    var mouse := InputEventMouseButton.new()
    mouse.position = Vector2(280,300)
    mouse.button_index = MOUSE_BUTTON_LEFT
    mouse.pressed = true
    root.push_input(mouse,true)
    var motion := InputEventMouseMotion.new()
    motion.position = Vector2(330,310)
    motion.relative = Vector2(50,10)
    motion.button_mask = MOUSE_BUTTON_MASK_LEFT
    root.push_input(motion,true)
    mouse.position = motion.position
    mouse.pressed = false
    root.push_input(mouse,true)
    _check(game.graph.pan != before and game.graph.focus == "culture","pan without selection")
    _key(KEY_B)
    _check(game.graph.visible and game.graph.focus == "crawler" and game.hud.lab == null,"species bookmark")
    _check(not game.graph.controls.shortcuts[5].visible,"no hidden species")
    _check(game.tree.active("crawler") == 1,"starter weight preserved")
    _click(game.graph.controls.shortcuts[1].get_global_rect().get_center())
    _check(game.graph.focus == "runner" and game.graph.preview.text.contains("50%"),"mixed species rate")
    _click(game.graph.sheet.position + game.graph.sheet.size/2 + game.graph.positions["runner_hp"] + game.graph.pan)
    _check(game.graph.quantity == 1,"new selection defaults to one rank")
    _check(game.graph.focus == "runner_hp" and not game.graph.positions.has("sprout"),"hidden rare strain")
    _click(game.graph.order.get_global_rect().get_center())
    _check(game.tree.active("runner_hp") == 1 and game.graph.positions.has("sprout"),"vitality reveals rare strain")
    _click(game.graph.amounts[2].get_global_rect().get_center())
    _click(game.graph.order.get_global_rect().get_center())
    _check(game.tree.level("runner_hp") == 3 and game.graph.order.disabled,"max vitality")
    game.state.credits = 500
    _click(game.graph.controls.tempo.get_global_rect().get_center())
    _check(game.graph.focus == "pace","farm shortcut")
    _key(KEY_ESCAPE)
    _click(game.trial_button.get_global_rect().get_center())
    _check(game.brief.visible and game.brief.perk.text.contains("приманка"),"first reward preview")
    _click(game.brief.confirm.get_global_rect().get_center())
    _check(game.trials.mode == Session.Mode.COUNTDOWN, "countdown")
    _key(KEY_J)
    game._process(1)
    _check(game.trials.clock == 3 and game.logbook.visible,"pause")
    _key(KEY_ESCAPE)
    _key(KEY_1)
    _check(game.hud.builder.visible and game.hud.builder.choice[1].disabled,"tower gate")
    var menu := game.hud.builder
    _click(menu.choice[0].get_global_rect().get_center())
    for i in 2:
        _key(KEY_1)
        _click(menu.upgrade.get_global_rect().get_center())
    _check(menu.visible and not menu.cards[1].disabled,"choose specialization")
    _click(menu.cards[1].get_global_rect().get_center())
    for i in 2:
        _key(KEY_1)
        _check(menu.cards[1].disabled and not menu.upgrade.disabled, "preview only")
        _click(menu.upgrade.get_global_rect().get_center())
    _key(KEY_1)
    _check(menu.upgrade.disabled and game.hud.pads[0].text == "V B", "maximum grade")
    _key(KEY_ESCAPE)
    game._finish(false)
    game.state.credits = 1000
    for id: String in ["cannon","plating","mortar","cryo"]:
        game._buy(id)
    for wave in 3:
        _key(KEY_W)
        _check(game.brief.perk.text == Session.Trials.Data.PERKS[wave],"distinct preview")
        _click(game.brief.confirm.get_global_rect().get_center())
        game.trials.advance(30,game.arena,0)
        game.arena.clear_threats()
        game._finish(true)
        if wave == 0:
            _key(KEY_B)
            _check(game.graph.controls.bait.is_visible_in_tree() and not game.graph.controls.hunt.is_visible_in_tree(),"lure unlocked alone")
            _click(game.graph.controls.previous.get_global_rect().get_center())
            _check(game.population.lure_id == "runner" and game.graph.controls.species.text == "Шмыг","species button")
            _key(KEY_ESCAPE)
        if wave == 1:
            _key(KEY_1)
            _check(menu.upgrade.disabled and game.arena.defenses.free_upgrade,"grade V can't consume kit")
            _key(KEY_ESCAPE)
            _key(KEY_2)
            _click(menu.choice[0].get_global_rect().get_center())
            _key(KEY_2)
            var before_kit := game.state.credits
            _check(menu.upgrade.text.contains("бесплатно") and game.kit_label.visible,"free grade preview")
            _click(menu.upgrade.get_global_rect().get_center())
            _check(game.state.credits == before_kit and not game.kit_label.visible,"consume kit")
    _key(KEY_B)
    _click(game.graph.controls.hunt.get_global_rect().get_center())
    _check(game.population.hunt and game.graph.controls.hunt.is_visible_in_tree(),"opt into hunt")
    _key(KEY_ESCAPE)
    _key(KEY_R)
    _check(game.arena.enemies.size() == 6 and game.arena.enemies.front().elite == Session.Arena.Enemy.Elite.CAPTAIN,"targeted hunt")
    _key(KEY_W)
    var panel := game.brief.inheritance
    _check(panel.is_visible_in_tree() and panel.transfer.hull() == 120,"prestige preview")
    _check(not panel.choices["rail"].visible and panel.choices["cryo"].visible,"owned blueprints only")
    var coins := game.state.credits
    _click(panel.choices["runner"].get_global_rect().get_center())
    _click(panel.choices["cryo"].get_global_rect().get_center())
    _check(panel.transfer.technology == "runner" and panel.transfer.blueprint == "cryo" and panel.transfer.hull() == 100,"preview changes")
    _click(panel.choices["cryo"].get_global_rect().get_center())
    _check(not panel.transfer.blueprint,"optional selection")
    _key(KEY_ESCAPE)
    _check(not game.brief.visible and game.tree.prestige == 0 and game.state.credits == coins and game.trials.cleared == 3,"cancel prestige")
    _key(KEY_W)
    _click(panel.choices["runner"].get_global_rect().get_center())
    _click(panel.choices["cryo"].get_global_rect().get_center())
    _click(game.brief.confirm.get_global_rect().get_center())
    _check(game.tree.level("runner") == 1 and game.tree.level("cryo") == 1 and game.tree.level("mortar") == 0,"selected route")
    _key(KEY_J)
    _click(game.logbook.switch_history.get_global_rect().get_center())
    _check(game.logbook.journal.text.contains("Криопушка"),"archived selections")
    _key(KEY_ESCAPE)
    _key(KEY_1)
    _click(menu.choice[2].get_global_rect().get_center())
    _check(game.arena.defenses.slots[0] != null and game.arena.defenses.slots[0].spec.kind == 2,"free inherited weapon")
    _key(KEY_W)
    _check(game.brief.visible and not panel.is_visible_in_tree() and game.brief.copy.visible,"back to trial")
    _key(KEY_ESCAPE)
    _key(KEY_K)
    _check(game.graph.permanent and game.state.wallet.amount("core") == 4,"permanent tree")
    _click(game.graph.order.get_global_rect().get_center())
    _check(game.tree.level("forge") == 1, "core spend")
    game.state.credits = 120
    game.graph.refresh()
    _click(game.graph.bar.buttons["bio"].get_global_rect().get_center())
    _check(game.state.credits == 60 and game.state.wallet.amount("bio") == 5,"exchange by mouse")
    _key(KEY_ESCAPE)
    game.arena.fx.sound.set_enabled(false)
    game.state.programs.append("pulse")
    game._award()
    game.state.changed.emit()
    _check(deck.pending.visible and deck.pulse.visible,"context actions")
    var edges: Array[Control] = [deck.research,deck.tools,game.balances,deck.pulse,deck.pending,game.hud.lure]
    var right := 0.0
    for item in edges:
        var bounds := item.get_global_rect()
        _check(bounds.position.x >= right and bounds.end.x <= 1280 and bounds.end.y <= 720,"bottom controls fit")
        right = bounds.end.x
    _click(deck.pending.get_global_rect().get_center())
    _check(game.hud.pick.visible,"module shortcut by mouse")
    _key(KEY_ESCAPE)
    _click(game.hud.lure.get_global_rect().get_center())
    _check(game.lure_time > 0,"lure by mouse")
    _click(deck.pulse.get_global_rect().get_center())
    _check(game.state.pulse_time > 0,"pulse by mouse")
    game.migration.begin(game.migration.Event.TIME,game.arena,game.state)
    game._process(0.1)
    _check(deck.alert.visible and not deck.notice.visible,"event takes priority")
    game.migration.stop()
    game._process(0.1)
    _check(not deck.alert.visible,"clear event banner")
    game.queue_free()
    await process_frame
    await process_frame
    print("Expedition UI checks: %d passed, %d failed" % [checked-failed,failed])
    quit(1 if failed else 0)
