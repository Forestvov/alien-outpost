extends SceneTree

const Session := preload("res://scripts/expedition.gd")
const Launch := preload("res://ui/launch.gd")
const Migration := preload("res://expedition/migration.gd")
const Game := preload("res://expedition.tscn")
var checks := 0
var failed := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failed += 1
        printerr("FAIL: ",label)


func _run() -> void:
    var game := Game.instantiate() as Session
    var path := "user://demo_test_%d.cfg" % Time.get_ticks_usec()
    game.checkpoint.path = path
    root.add_child(game)
    game.checkpoint.path = path
    game.set_process(false)
    game.arena.fx.sound.set_enabled(false)
    var arena := game.arena
    var migration := game.migration
    migration.rng.seed = 478
    for i in Migration.Event.size():
        var before := game.state.credits
        migration.begin(i,arena,game.state)
        game._farm()
        var size := arena.enemies.size()
        var unit := arena.enemies[0]
        var start := unit.hp
        migration.advance(1.1,arena,game.state)
        match i:
            Migration.Event.POD: _check(game.state.credits == before+130,"pod")
            Migration.Event.GOLD: _check(unit.bounty == 3,"gold")
            Migration.Event.CARAVAN: _check(unit.bounty == 4 and unit.armor >= 5,"cargo armor")
            Migration.Event.METEOR: _check(unit.hp < start or arena.enemies.size() < size,"meteor")
            Migration.Event.STORM: _check(arena.enemies.any(func(e: Session.Arena.Enemy) -> bool: return e.frozen > 0),"storm stun")
            Migration.Event.TIME:
                game._process(0.01)
                _check(arena.movement_scale == 0.5,"time rift")
        arena.clear_threats()
    game._challenge()
    game._accept()
    _check(arena.movement_scale == 1 and migration.current < 0,"trial boundary")
    game._finish(false)
    migration.batch = 23
    game._farm()
    _check(arena.enemies[0].giant and arena.enemies[0].bounty == 5,"titan")
    arena.enemies[0].take_damage(999)
    _check("Охотник на титанов" in game.stats.achievements,"titan achievement")
    arena.clear_threats()
    game._save()
    var checkpoint := Session.Checkpoint.new()
    checkpoint.path = path
    _check(checkpoint.read() and checkpoint.data.get_value("run","pack_index") == 24,"checkpoint")
    checkpoint.data.set_value("run","event_clock",-1)
    _check(not Session.Checkpoint.Validation.valid(checkpoint.data),"reject invalid event clock")
    for kind in range(8,14):
        for branch in [-1,0,1]:
            var sites := arena.defenses
            sites.reset()
            sites.install(0,kind,arena,arena.launch)
            var weapon := sites.slots[0]
            if branch >= 0:
                weapon.level = 3
                _check(weapon.evolve(branch,[]),"branch")
                weapon.level = 5
            for j in 10:
                var enemy := arena.spawn_enemy(1)
                enemy.position = weapon.position+Vector2(74+8*j,0)
                enemy.hp = 150
                enemy.max_hp = 150
                enemy.speed = 0
            var previous := arena.pad_damage[0]
            weapon.try_fire(arena.enemies)
            weapon.cooldown = 10
            arena.turret.cooldown = 10
            for j in 100:
                arena.advance(1.0/60,1)
            _check(arena.pad_damage[0] > previous,"damage by pad %d/%d" % [kind,branch])
            _check(arena.enemies[1].hp < 150 or kind == 8 or kind == 11,"secondary damage %d/%d" % [kind,branch])
            arena.clear_threats()
            _check(arena.advanced.flights.is_empty() and arena.fields.zones.is_empty(),"clear effects")
    # A host may die and be freed between infection ticks.
    arena.defenses.reset()
    arena.defenses.install(0,12,arena,arena.launch)
    var host := arena.spawn_enemy(1)
    var neighbor := arena.spawn_enemy(1)
    host.position = arena.defenses.slots[0].position+Vector2(45,0)
    neighbor.position = host.position+Vector2(28,0)
    arena.defenses.slots[0].try_fire(arena.enemies)
    await process_frame
    arena.advanced.advance(0.35,arena.enemies,arena.feedback)
    _check(neighbor.hp == 0,"infect after host death")
    arena.clear_threats()
    arena.defenses.reset()
    arena.defenses.install(0,13,arena,arena.launch)
    arena.defenses.slots[0].level = 3
    arena.defenses.slots[0].evolve(1,[])
    arena.defenses.slots[0].level = 5
    game._save()
    _check(checkpoint.read(),"save grade V")
    game.free()
    var restored := Game.instantiate() as Session
    restored.checkpoint.path = ""
    root.add_child(restored)
    restored.checkpoint = checkpoint
    restored._restore()
    var tower := restored.arena.defenses.slots[0]
    _check(tower and tower.form == tower.Form.COLLAPSE and tower.level == 5,"restore quantum grade V")
    restored.free()
    DirAccess.remove_absolute(path)
    if "--no-profile" in OS.get_cmdline_user_args():
        await _menu()
    else:
        await _persistent_slots()
    print("Demo checks: %d passed, %d failed" % [checks-failed,failed])
    quit(1 if failed else 0)


func _menu() -> void:
    var app := Launch.new()
    root.add_child(app)
    await process_frame
    _check(app.disposable and app.slots.size() == 3 and Launch.PATHS[0] == Session.Checkpoint.DEFAULT,"three slots")
    for i in 3:
        if app.english != (i == 1):
            app._toggle(0)
        app.slots[i].pressed.emit()
        var game := app.session
        game.set_process(false)
        _check(game.checkpoint.path.is_empty() and game.tree.level("runner") == 0,"disposable slot")
        _check(game.cockpit.research.text == ("Technology" if i == 1 else "Технологии"),"localized HUD")
        _check(not game.cockpit.drawer.visible and not game.hud.motion.is_visible_in_tree(),"shortcuts initially folded")
        game._research()
        _check(game.graph.title.text == ("TECHNOLOGY MAP" if i == 1 else "КАРТА ТЕХНОЛОГИЙ"),"language round trip")
        game._close_menus()
        game.cockpit.tools.pressed.emit()
        var escape := InputEventKey.new()
        escape.physical_keycode = KEY_ESCAPE
        escape.pressed = true
        root.push_input(escape,true)
        _check(app.session == game and not game.cockpit.drawer.visible,"Escape closes shortcuts before leaving")
        game._compact()
        _check(not game.cockpit.dock.visible,"compact HUD")
        game._open_pad(0)
        _check(game.hud.builder.choice.size() == 14 and game.hud.builder.choice[13].disabled,"blueprint gate")
        game._close_menus()
        app._return()
        await process_frame
        _check(not app.session and app.slots.size() == 3,"back to menu")
    app.free()


# Exercise real slot selection, shutdown and relaunch with unique, disposable files.
func _persistent_slots() -> void:
    var prefix := "user://test_demo_%d_" % Time.get_ticks_usec()
    var paths: Array[String] = []
    for index in 3:
        paths.append(prefix + str(index) + ".cfg")
    var prefs := prefix + "prefs.cfg"
    for visit in 2:
        var app := Launch.new()
        app.slot_paths.assign(paths)
        app.settings_path = prefs
        root.add_child(app)
        await process_frame
        if not visit:
            if app.english:
                app._toggle(0)
            app._toggle(3)
        _check(not app.english and not app.smooth,"saved language and antialiasing")
        for index in 3:
            app.slots[index].pressed.emit()
            var game := app.session
            game.set_process(false)
            _check(game.checkpoint.path == paths[index],"selected isolated save")
            if not visit:
                game.state.credits = 271+index
                game._open_pad(index)
                game._build(index,0)
            else:
                _check(game.state.credits == 271+index and game.arena.defenses.slots[index] != null,"slot survives relaunch")
            app._return()
            await process_frame
            _check(not app.session and not app.slots[index].disabled,"save and return")
        app.free()
    for path in paths + [prefs]:
        DirAccess.remove_absolute(path)
