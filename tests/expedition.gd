extends SceneTree

const Game := preload("res://expedition.tscn")
const Session := preload("res://scripts/expedition.gd")
var game: Session
var path := "user://test_expedition_%s.cfg" % Time.get_ticks_usec()
var failures := 0
var checks := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        printerr("FAIL: ", label)
        failures += 1


func _open() -> void:
    if is_instance_valid(game):
        game.free()
    game = Game.instantiate() as Session
    game.checkpoint.path = path
    root.add_child(game)
    game.set_process(false)


func _run() -> void:
    seed(12345)
    _open()
    _cases()
    DirAccess.remove_absolute(path)
    _open()
    _discovery()
    DirAccess.remove_absolute(path)
    _open()
    _grades()
    DirAccess.remove_absolute(path)
    _open()
    _inheritance()
    DirAccess.remove_absolute(path)
    _open()
    _trial_rewards()
    DirAccess.remove_absolute(path)
    _open()
    _species()
    DirAccess.remove_absolute(path)
    _open()
    _protocols()
    game.free()
    if FileAccess.file_exists(path):
        DirAccess.remove_absolute(path)
    print("Expedition checks: %d passed, %d failed" % [checks - failures, failures])
    quit(1 if failures else 0)


func _cases() -> void:
    for i in 1800:
        game._process(1.0 / 60)
    _check(game.state.total_kills >= 8 and game.trials.cleared == 0, "endless farm")
    game._open_pad(0)
    game._build(0, 0)
    game._challenge()
    game._accept()
    game._process(1)
    game._challenge()
    game._accept()
    _check(game.trials.clock == 2 and game.arena.enemies.is_empty(), "single countdown")
    game._process(2)
    var credits := game.state.credits
    game.reactor.hp = 0
    game._process(0.01)
    _check(game.state.credits == credits and game.trials.cleared == 0 and game.arena.enemies.is_empty(), "emergency")
    _open()
    _check(game.state.credits == credits and game.arena.defenses.slots[0] != null and game.reactor.hp == 100, "reload")
    game._challenge()
    game._accept()
    for i in 1500:
        game._process(0.02)
        for unit in game.arena.enemies.duplicate():
            unit.take_damage(9999)
        if game.trials.cleared:
            break
    _check(game.trials.cleared == 1 and game.trials.mode == Session.Mode.FARM, "clear")
    _open()
    _check(game.trials.cleared == 1 and game.state.credits > credits, "saved reward")
    game._lab()
    game._buy("runner")
    game.population.spawn(game.arena,game.tree,65,"runner")
    _check(game.arena.enemies.size() == 48 and game.arena.enemies.back().spec == game.director.RUNNER, "population and cap")
    game.checkpoint.data.set_value("growth","settings",{"runner":0,"crawler":0})
    game.checkpoint.store()
    _open()
    _check(game.tree.active("runner") == 1 and game.tree.active("crawler") == 1, "legacy settings cannot suppress purchases")
    _check(game.state.wallet.balances.has("bio") and not game.state.wallet.balances.has("shell"), "discovery")
    var coins := game.state.credits
    game._buy("shell")
    _check(game.state.credits == coins and not game.tree.level("shell"), "atomic mixed cost")
    for i in 12:
        game.arena.spawn_enemy(1, game.director.RUNNER).take_damage(100)
    _check(game.state.wallet.amount("bio") == 12, "bio drop")
    game._buy("shell")
    _check(game.tree.level("shell") == 1 and game.state.wallet.amount("bio") == 0, "combined price")
    game._close_menus()
    for i in 14:
        game.arena.spawn_enemy(1, game.director.SHELL).take_damage(100)
    game._save()
    _open()
    _check(game.state.wallet.amount("shell") == 14 and game.state.wallet.amount("ion") == 0, "persist materials")
    game._buy("spitter")
    _check(not game.tree.level("spitter"), "wave lock")
    _check(not game.state.wallet.pay({"bio":-1}), "reject malformed cost")
    game._research()
    _check(game.graph.visible and game.graph.positions.has("spitter") and not game.graph.positions.has("coil"), "graph")
    var ready: Array[String] = []
    for pass_index in 10:
        for plan: Session.Growth.Book.Plan in game.tree.book.plans.values():
            if plan.id in ready:
                continue
            var reachable := true
            for key in plan.needs:
                reachable = reachable and key in ready
            if reachable:
                ready.append(plan.id)
    _check(ready.size() == game.tree.book.plans.size(), "acyclic graph")
    game._buy("cannon")
    _check(game.state.turret_damage == 2, "cannon applied")
    _open()
    _check(game.state.turret_damage == 2 and game.tree.level("cannon") == 1, "no duplicate effect")
    game._open_pad(9)
    _check(not game.hud.builder.visible, "locked socket")
    game._open_pad(1)
    game._build(1,1)
    _check(game.hud.builder.choice[1].disabled and not game.arena.defenses.slots[1], "weapon lock")
    game._close_menus()
    game.state.credits = 1000
    game._buy("mortar")
    game._open_pad(1)
    game._build(1,1)
    game._buy("plating")
    game._buy("slots")
    game._buy("drive")
    _open()
    _check(game.arena.defenses.slots[1].spec.kind == 1 and game.systems.slots(game.tree) == 8, "unlock and build")
    _check(game.reactor.capacity == 120 and game.reactor.hp == 120 and game.arena.fire_multiplier > 1, "hull and speed")
    for wave in [2,3]:
        game._challenge()
        _check(game.brief.visible and game.brief.copy.text.contains("Награда"), "preview")
        game._accept()
        game._process(3.01)
        if wave == 3:
            _check(game.arena.boss != null and game.arena.boss.hp > 0, "boss")
        else:
            _check(game.arena.enemies.front().elite != 0, "captain")
        for i in 1500:
            for unit in game.arena.enemies.duplicate():
                unit.take_damage(9999)
            game._process(0.02)
            if game.trials.cleared == wave:
                break
        var paid := game.state.credits
        game._finish(true)
        _check(game.trials.cleared == wave and game.state.credits == paid, "one reward")
        _open()
        _check(game.trials.cleared == wave, "trial saved")
    game._challenge()
    _check(game.brief.prestige and game.tree.prestige == 0, "opt in only")
    game._accept()
    game._accept()
    _open()
    _check(game.tree.prestige == 1 and game.state.wallet.amount("core") == 4, "prestige once")
    _check(game.state.credits == 0 and not game.tree.level("runner") and not game.state.wallet.balances.has("bio"), "cycle reset")
    _check(game.arena.defenses.slots[0] == null and game.trials.cleared == 0 and game.state.turret_damage == 1, "defense reset")
    _check(game.tree.discovered.has("shell") and not game.tree.level("shell"), "remember paths on prestige")
    _check(game.reactor.capacity == 120 and game.reactor.hp == 120 and game.tree.level("mortar") == 1, "default inherited loadout")
    game._cores()
    game._buy("resonance")
    _check(game.state.wallet.amount("core") == 2, "permanent purchase")
    game._close_menus()
    for rank in range(2,6):
        game.trials.cleared = 3
        var before := game.state.wallet.amount("core")
        game._challenge()
        game._accept()
        _open()
        _check(game.tree.prestige == rank and game.state.wallet.amount("core") == before + 4 + rank, "permanent carry")
    game.trials.cleared = 3
    game._challenge()
    game._advance_rank()
    _check(game.tree.prestige == 5 and not game.brief.visible and game.trials.cleared == 3, "final free play")
    _check(game.stats.history.size() == 5 and game.stats.history.front().cores == 4, "prestige history")
    _check(game.stats.prior_kills > 0 and not game.stats.species.is_empty(), "archive")
    game._logbook()
    var elapsed := game.state.elapsed
    game._process(2)
    _check(game.state.elapsed == elapsed and game.logbook.visible, "logbook pause")
    game._close_menus()
    var file := ConfigFile.new()
    file.load(path)
    file.set_value("sites","0",[900,3,0,9])
    file.save(path)
    var broken := FileAccess.get_file_as_string(path)
    _open()
    game._save()
    _check(not game.checkpoint.writable and FileAccess.get_file_as_string(path) == broken, "invalid data protected")
    file.clear()
    file.set_value("profile","version",1)
    file.set_value("fauna","samples",26)
    file.save(path)
    var previous := FileAccess.get_file_as_string(path)
    game.stats.import_classic(path)
    game.stats.import_classic(path)
    _check(game.stats.species.size() == 6 and game.stats.achievements.size() == 1, "idempotent legacy journal")
    _check(FileAccess.get_file_as_string(path) == previous, "classic unchanged")
    DirAccess.remove_absolute(path)
    _open()
    game._challenge()
    game._accept()
    game._process(3.1)
    game._save()
    _open()
    _check(game.trials.cleared == 0 and game.trials.mode == Session.Mode.FARM and game.state.credits == 0, "resume without win")
    _economy()


func _economy() -> void:
    var wallet := game.state.wallet
    var e := game.economy
    var tree := game.tree
    _check(wallet.balances.size() == 1 and wallet.balances.has("scrap"), "fresh visibility")
    game.state.credits = 10000
    game.arena.spawn_enemy(1,game.director.RUNNER).take_damage(50)
    _check(not wallet.balances.has("bio"), "locked drop")
    game._buy("runner")
    game._close_menus()
    for i in 35:
        game.population.spawn(game.arena,tree,1,"runner")
        game.arena.enemies.back().take_damage(999)
    _check(wallet.amount("bio") == 35, "target biomass")
    game._buy("culture")
    game.population.spawn(game.arena,tree,1,"runner")
    game.arena.enemies.back().take_damage(999)
    _check(wallet.amount("bio") == 31, "yield scales")
    game.trials.cleared = 1
    game._buy("shell")
    game._close_menus()
    for i in 30:
        game.population.spawn(game.arena,tree,1,"shell")
        game.arena.enemies.back().take_damage(999)
    _check(wallet.amount("shell") == 30, "target shell")
    game.trials.cleared = 2
    game._buy("spitter")
    game._close_menus()
    for i in 15:
        game.population.spawn(game.arena,tree,1,"spitter")
        game.arena.enemies.back().take_damage(999)
    _check(wallet.amount("ion") == 15, "target ion")
    var after := wallet.balances.duplicate()
    _check(not wallet.pay({"ion":16,"bio":1,"scrap":2}) and after == wallet.balances, "atomic failure")
    game._buy("coil")
    e.roll("spitter",tree,wallet,100.0,100)
    _check(wallet.amount("ion") == 12, "ion refinement")
    game._save()
    var prior := wallet.balances.duplicate()
    _open()
    _check(prior == game.state.wallet.balances, "full resource checkpoint")


func _discovery() -> void:
    var tree := game.tree
    var wallet := game.state.wallet
    var routes := tree.Routes.PATHS
    _check(routes.size() == tree.book.plans.size() and tree.discovered.size() == 6, "route coverage and roots")
    game.state.credits = 50000
    game._buy("scope")
    _check(game.state.credits == 50000 and not tree.level("scope"), "hidden quick purchase blocked")
    game._buy("cannon")
    _check(tree.discovered.has("scope") and not tree.discovered.has("fork"), "one parent")
    game._buy("runner")
    _check(tree.discovered.has("fork"), "combined discovery")
    _check(not tree.discovered.has("bonus"), "sample required")
    game.arena.spawn_enemy(1,game.director.RUNNER).take_damage(100)
    _check(tree.discovered.has("bonus") and not tree.level("culture"), "runner sample")
    for id: String in ["pace","group","bulk","elite","salvage","yield"]:
        game._buy(id)
    _check(not tree.discovered.has("instability") and not tree.discovered.has("bounty_pay"), "rank and boss gates")
    game._buy("bulk")
    _check(tree.discovered.has("instability"), "second mutation rank")
    game.arena.spawn_enemy(5,game.director.chief(5)).take_damage(100000)
    _check(tree.discovered.has("bounty_pay"), "boss trophy")
    game.population.rng.seed = 13
    game.population.spawn(game.arena,tree,1,"crawler")
    var unit := game.arena.enemies.back() as Session.Arena.Enemy
    var before := game.state.credits
    _check(unit.rank == 2 and unit.max_hp == 4 and is_equal_approx(unit.size_factor,1.4), "future spawn stats")
    unit.take_damage(999)
    _check(game.state.credits == before + 13, "round((5 + 6 + 1) * 1.12)")
    game.arena.clear_threats()
    _check(game.state.credits == before + 13, "no cleanup bonus")
    game.population.rng.seed = 13
    for i in 5:
        game._buy("instability")
    game.population.spawn(game.arena,tree,12)
    var mutations := 0
    for enemy in game.arena.enemies:
        mutations += int(enemy.rank == 3)
    _check(mutations > 0 and mutations < 12,"additional mutation chance")
    game.arena.clear_threats()
    game._farm()
    _check(game.arena.enemies.size() == 18 and game.arena.enemies.back().rank >= 2 and game.spawn_timer < 1.5,"upgraded horde")
    game._save()
    _open()
    _check(game.tree.discovered.has("bounty_pay") and game.tree.active("instability") == 5,"stored discoveries")
    tree = game.tree
    tree.prestige = 4
    tree.reveal()
    wallet = game.state.wallet
    for step in 12:
        for key in wallet.balances:
            wallet.deposit(key,100000)
        for id in tree.book.plans:
            if not tree.level(id):
                tree.buy(id,wallet,3)
                game.economy.reveal(tree,wallet)
    tree.prestige = 5
    for id: String in ["fusion","cascade"]:
        tree.buy(id,wallet,3)
    _check(tree.levels.size() == routes.size(), "all chart paths reachable")
    for cores: bool in [true,false]:
        game.graph.open(tree,wallet,3,cores)
        var points := game.graph.positions.values()
        _check(points.size() == (19 if cores else 95), "separate maps")
        for point: Vector2 in points:
            _check(points.count(point) == 1 and point != Vector2.ZERO,"unique chart position")


func _grades() -> void:
    game.state.credits = 10000
    for index in 2:
        game._open_pad(index)
        game._build(index,0)
        for step in 2:
            game._open_pad(index)
            game._build(index,-1)
        if index == 1:
            game._evolve(index,1)
        game._close_menus()
    var file := game.checkpoint.data
    file.erase_section_key("growth","discovered")
    file.erase_section_key("growth","boss_defeated")
    file.erase_section_key("growth","runner_sample")
    file.set_value("growth","levels",{"scope":1})
    file.save(path)
    _open()
    var sites := game.arena.defenses
    _check(game.tree.level("scope") == 1 and game.tree.discovered.has("scope"),"legacy research")
    _check(sites.slots[0].can_evolve() and sites.slots[1].form == sites.Turret.Form.BURST, "legacy pending and chosen")
    var coins := game.state.credits
    game._open_pad(0)
    game._build(0,-1)
    _check(game.state.credits == coins and sites.slots[0].level == 3, "no charge before choice")
    sites.automate(2,["factory"],game.arena,game.arena.launch)
    _check(sites.slots[0].level == 3 and sites.slots[1].level == 4,"factory skips pending")
    game._evolve(0,0)
    game._open_pad(0)
    game._calibrate(0,1)
    game._build(0,-1)
    _check(game.state.credits == coins - sites.OPTIONS[0].price - 55,"grade IV cost")
    game._open_pad(1)
    game._build(1,-1)
    _check(game.state.credits == coins - 2*sites.OPTIONS[0].price - 150,"grade V cost")
    _open()
    sites = game.arena.defenses
    _check(sites.slots[0].level == 4 and sites.slots[0].calibration == 1 and sites.slots[0].form == sites.Turret.Form.MINIGUN,"restore IV")
    _check(sites.slots[1].level == 5 and sites.slots[1].form == sites.Turret.Form.BURST,"restore V")
    file = game.checkpoint.data
    for row in [[0,4,0,0],[0,6,0,1],[0,5,0,8],[0,2,0,1]]:
        file.set_value("sites","0",row)
        _check(not Session.Checkpoint.Validation.valid(file),"reject invalid grade or branch")
    for kind in sites.OPTIONS.size():
        for branch in 2:
            sites.reset()
            sites.install(0,kind,game.arena,game.arena.launch)
            var tower := sites.slots[0]
            for step in 2:
                sites.install(0,-1,game.arena,game.arena.launch)
            _check(tower.evolve(branch,[]) and not tower.evolve(1-branch,[]),"single choice")
            var form := tower.form
            var power := tower.power()
            var interval := tower.interval()
            for step in 3:
                sites.automate(2,["factory"],game.arena,game.arena.launch)
            _check(tower.form == form and tower.level == 5 and tower.power() == power+2 and tower.interval() < interval,"grade V stats")
            _check(sites.price(0,-1,[]) == -1, "grade V price")


func _inheritance() -> void:
    var rules := game.prestige
    var tree := game.tree
    var wallet := game.state.wallet
    var trials := game.trials
    trials.cleared = 3
    game._challenge()
    var panel := game.brief.inheritance
    _check(panel.empty_tech.visible and panel.empty_weapon.visible and panel.transfer.award == 4,"empty inheritance")
    game._close_menus()
    game._accept()
    _check(tree.prestige == 0 and not wallet.balances.has("core"),"hidden confirm")
    game.state.credits = 9999
    for id: String in ["cannon","cannon","plating","runner","runner","scope","mortar","cryo"]:
        game._buy(id)
    wallet.deposit("bio",50)
    game._buy("arc")
    var credits := game.state.credits
    _check(rules.preview(tree,wallet,"scope","rail") == null,"unowned blueprint")
    _check(rules.preview(tree,wallet,"mortar","arc") == null,"wrong slot")
    var stale := rules.preview(tree,wallet,"cannon","arc")
    stale.levels["cannon"] = 2
    _check(not rules.advance(tree,trials,wallet,stale) and game.state.credits == credits,"reject forged preview")
    _check(tree.level("runner") == 2 and tree.active("runner") == 2,"preview side effects")
    game._challenge()
    panel._select("runner")
    panel._select("arc")
    var first := panel.transfer
    _check(first.levels == {"runner":1,"arc":1} and first.scrap() == 0,"two slots limited to I")
    game._accept()
    game._accept()
    _open()
    tree = game.tree
    wallet = game.state.wallet
    _check(tree.levels == first.levels and tree.active("runner") == 1,"load carry only")
    _check(wallet.amount("core") == 4 and wallet.amount("bio") == 0 and wallet.balances.has("bio"),"new biomass wallet")
    _check(game.stats.history[0].blueprint == "arc" and game.stats.history[0].technology == "runner","carry history")
    game._open_pad(0)
    game._build(0,3)
    _check(game.arena.defenses.slots[0].level == 1 and not game.arena.defenses.free_build,"blueprint builds once free")
    game.arena.spawn_enemy(1,game.director.RUNNER).take_damage(100)
    _check(wallet.amount("bio") == 1 and game.state.credits == 7,"rank one recycling")
    for id: String in ["cargo_hold","reactor_gun"]:
        game._buy(id)
    game.state.credits = 900
    for id: String in ["cannon","cannon","plating","plating","scope"]:
        game._buy(id)
    game.trials.cleared = 3
    game._challenge()
    panel = game.brief.inheritance
    _check(panel.transfer.hull() == 120 and panel.transfer.damage() == 2,"plating and permanent gun")
    panel._select("cannon")
    _check(panel.transfer.damage() == 3 and panel.transfer.hull() == 100,"ordinary and permanent damage")
    panel._select("scope")
    panel._select("arc")
    var second := panel.transfer
    _check(second.reach() == 345 and second.cores == 6 and second.scrap() == 60,"reserve and range preview")
    game._accept()
    _open()
    _check(game.state.credits == second.scrap() and game.state.turret_damage == second.damage() and game.state.turret_range == second.reach(),"start matches preview")
    _check(game.tree.levels == second.levels and not game.state.wallet.balances.has("bio") and game.modules.pending == 1,"no accumulating ordinary choices")
    _check(game.arena.turret.split_period == 4 and game.arena.turret.attack_range == 345,"apply inherited effects")
    var file := game.checkpoint.data
    var history: Array = file.get_value("stats","history")
    history[0].erase("technology")
    history[0].erase("blueprint")
    file.set_value("stats","history",history)
    _check(Session.Checkpoint.Validation.valid(file),"legacy history accepted")
    history[0]["technology"] = "alien"
    file.set_value("stats","history",history)
    _check(not Session.Checkpoint.Validation.valid(file),"invalid inheritance rejected")
    for id: String in Session.Prestige.TECHNOLOGIES:
        tree = Session.Growth.new()
        tree.levels[id] = tree.book.plans[id].cap
        for weapon: String in Session.Prestige.Systems.TOWERS:
            if weapon:
                tree.levels[weapon] = 1
        for weapon: String in Session.Prestige.Systems.TOWERS:
            var plan := rules.preview(tree,wallet,id,weapon)
            _check(plan != null and plan.levels.get(id) == 1 and plan.levels.size() == (2 if weapon else 1),"valid pairs")


func _trial_rewards() -> void:
    game.state.credits = 2000
    game._challenge()
    _check(not game.brief.discovery.text.contains("Панцирник") and game.brief.discovery.text.contains("Шмыг"),"nearest discovery only")
    game._close_menus()
    game._lab()
    game._change_lure(1)
    _check(not game.graph.controls.bait.visible and game.population.lure_id == "", "no early targeting")
    game._close_menus()
    game._buy("runner")
    game.arena.skills.append("grant_run")
    var coins := game.state.credits
    game._challenge()
    _check(game.brief.discovery.text.contains("Панцирник") and game.brief.discovery.text.contains("110"),"visible research cost")
    _check(game.brief.copy.text.contains("135"),"module bonus in preview")
    game._accept()
    game._finish(true)
    _check(game.trials.cleared == 0 and game.state.credits == coins, "no countdown rewards")
    game.trials.advance(30,game.arena,0)
    game._finish(true)
    _check(game.trials.cleared == 0 and game.state.credits == coins, "survivors block victory")
    game.arena.clear_threats()
    game._finish(true)
    _check(game.trials.cleared == 1 and game.state.credits == coins+135,"preview matches reward")
    game._lab()
    game._change_lure(-1)
    game._change_lure(0)
    _check(game.population.lure_id == "runner" and not game.population.hunt,"target purchased species only")
    _open()
    _check(game.population.lure_id == "runner" and game.tree.active("runner") == 1,"target persisted independently")
    game.population.spawn(game.arena,game.tree,1,"crawler")
    _check(game.arena.enemies.back().spec == game.director.CRAWLER,"passive weights unaffected")
    game._lure()
    game._lure()
    _check(game.arena.enemies.size() == 7 and game.lure_time > 0,"lure cooldown")
    for enemy in game.arena.enemies.slice(1):
        _check(enemy.spec == game.director.RUNNER and enemy.elite == 0,"targeted lure")
    game._challenge()
    _check(not game.brief.discovery.text.contains("Плевун") and not game.brief.roster.text.contains("Шовник"),"hidden branch and roster")
    game._accept()
    game.trials.advance(3.1,game.arena,0)
    var captain := game.arena.enemies.front() as Session.Arena.Enemy
    coins = game.state.credits
    captain.take_damage(999)
    _check(game.state.credits == coins+24,"trial captain keeps ordinary salvage")
    game._finish(false)
    _check(not game.arena.defenses.free_upgrade and game.trials.cleared == 1,"no kit for failure")
    game._challenge()
    game._accept()
    game.trials.advance(30,game.arena,0)
    game.arena.clear_threats()
    game._finish(true)
    _open()
    var sites := game.arena.defenses
    _check(game.trials.cleared == 2 and sites.free_upgrade and game.kit_label.visible,"saved kit")
    game._open_pad(0)
    game._build(0,0)
    sites.automate(2,["factory"],game.arena,game.arena.launch)
    _check(sites.slots[0].level == 2 and sites.free_upgrade,"building and automation preserve kit")
    game._open_pad(0)
    coins = game.state.credits
    game._build(0,-1)
    _check(game.state.credits == coins and not sites.free_upgrade and sites.slots[0].can_evolve(),"kit buys grade III and opens specialization")
    game._evolve(0,0)
    game._finish(true)
    _open()
    _check(not game.arena.defenses.free_upgrade and game.arena.defenses.price(0,-1,[]) > 0,"repeat and load cannot duplicate kit")
    game._challenge()
    _check(game.brief.warning.text.contains("450") and game.brief.discovery.text.contains("престиж"),"boss preview")
    game._accept()
    game.trials.advance(30,game.arena,0)
    game.arena.clear_threats()
    game._finish(true)
    game._lab()
    game._change_lure(0)
    _open()
    _check(game.population.hunt and game.population.lure_id == "runner","hunt saved")
    game.lure_time = 0
    game.population.spawn(game.arena,game.tree,47)
    game._lure()
    var leader := game.arena.enemies.back() as Session.Arena.Enemy
    _check(game.arena.enemies.size() == 48 and leader.elite == Session.Arena.Enemy.Elite.CAPTAIN and leader.spec == game.director.RUNNER,"captain inside cap")
    game._lab()
    game._change_lure(0)
    game._close_menus()
    var bio := game.state.wallet.amount("bio")
    coins = game.state.credits
    leader.take_damage(999)
    _check(game.state.wallet.amount("bio") == bio+3 and game.state.credits == coins+63,"triple loot fixed at spawn")
    game.arena.clear_threats()
    game.lure_time = 0
    game._lure()
    _check(game.arena.enemies.front().elite == 0,"hunt optional")
    game._lab()
    game._change_lure(0)
    game._close_menus()
    var file := game.checkpoint.data
    file.set_value("run","lure_id","spitter")
    _check(not Session.Checkpoint.Validation.valid(file),"reject locked lure")
    file.set_value("run","lure_id","runner")
    file.set_value("run","cleared",2)
    _check(not Session.Checkpoint.Validation.valid(file),"reject early hunt")
    file.erase_section_key("run","lure_id")
    file.erase_section_key("run","hunt")
    file.erase_section_key("sites","free_upgrade")
    _check(Session.Checkpoint.Validation.valid(file),"old saves do not require reward fields")
    game._challenge()
    game._accept()
    _open()
    _check(not game.population.hunt and not game.population.lure_id and not game.arena.defenses.free_upgrade,"prestige clears cycle rewards")


func _species() -> void:
    var tree := game.tree
    var pop := game.population
    var wallet := game.state.wallet
    var arena := game.arena
    game.state.credits = 50000
    var base_delay := Session.Population.interval(tree)
    _check(not tree.discovered.has("runner_hp") and not tree.discovered.has("sprout"),"hidden family")
    game._buy("runner")
    _check(tree.discovered.has("runner_hp") and tree.discovered.has("runner_pay"),"paired discoveries")
    _check(Session.Population.interval(tree) < base_delay,"more traffic after unlocking a species")
    var mixed_delay := Session.Population.interval(tree)
    game._buy("runner")
    _check(Session.Population.interval(tree) < mixed_delay and is_equal_approx(Session.Population.share("runner",tree,2),2.0/3),"faster population")
    game.stats.tick(game.state,arena,game.economy.collected)
    pop.spawn(arena,tree,1,"runner")
    var first := arena.enemies.front() as Session.Arena.Enemy
    game._buy("runner_hp")
    game._buy("runner_pay")
    _check(first.hp == 1 and first.trophy == 0,"live specimens unchanged")
    var coins := game.state.credits
    first.take_damage(999)
    _check(wallet.amount("bio") == 1 and game.state.credits == coins+6,"original reward")
    pop.spawn(arena,tree,1,"runner")
    var grown := arena.enemies.front() as Session.Arena.Enemy
    _check(grown.hp == 2 and grown.trophy == 1 and grown.spec.health == 1,"family upgrades at spawn")
    grown.take_damage(999)
    _check(wallet.amount("bio") == 3 and game.state.credits == coins+17,"vitality payout fixed at spawn")
    wallet.pay({"bio":2})
    game.state.elapsed = 10
    game.stats.tick(game.state,arena,game.economy.collected)
    _check(game.stats.rates.bio == 18.0 and game.stats.rates.scrap == 102.0,"gross income ignores spending")
    pop.spawn(arena,tree,1,"crawler")
    var ordinary := arena.enemies.front() as Session.Arena.Enemy
    _check(ordinary.hp == 2 and ordinary.trophy == 0,"other species unchanged")
    arena.clear_threats()
    game.trials.cleared = 2
    wallet.deposit("bio",5000)
    game._buy("shell")
    wallet.deposit("shell",5000)
    game._buy("spitter")
    wallet.deposit("ion",5000)
    for id: String in ["shell","spitter"]:
        game._buy(id+"_hp")
        game._buy(id+"_pay")
    pop.rng.seed = 134
    for id: String in Session.Population.RARES:
        var rare: Session.Population.Fauna.Spec = Session.Population.RARES[id]
        var key := rare.drop_table
        for rank in 3:
            game._buy(key)
        _check(tree.active(key) == 3,"rare research "+key)
        var saw := false
        for i in 12:
            pop.spawn(arena,tree,12,id)
            for enemy in arena.enemies:
                if enemy.spec == rare:
                    saw = true
                    var material: String = Session.Economy.Materials.PRIMARY[key]
                    var start := wallet.amount(material)
                    var reward: int = Session.Economy.Materials.DROPS[key][material][0]+1
                    enemy.take_damage(999)
                    _check(wallet.amount(material) == start+reward and rare.title in game.stats.species,"rare prize "+key)
                    break
            var saved := wallet.balances.duplicate()
            arena.clear_threats()
            _check(saved == wallet.balances,"rare cleanup pays nothing")
            if saw:
                break
        _check(saw,"sampled "+key)
        _check(tree.active(key) == 3,"rare purchase stays active")
    game._buy("pace")
    game._buy("group")
    game._buy("limit")
    game._farm()
    _check(arena.enemies.size() == 18 and pop.cap(tree) == 66,"more contacts and capacity")
    _check(arena.enemies[0].position.distance_to(arena.enemies[9].position) > 450,"separate arrival lanes")
    game._save()
    _open()
    _check(game.tree.active("runner_hp") == 1 and game.tree.level("runner_pay") == 1,"family checkpoint")
    _check(game.tree.active("beacon") == 3 and game.tree.level("beacon") == 3,"rare checkpoint")
    _check(game.stats.rates.is_empty() and game.economy.collected.is_empty(),"fresh sampling window")
    game.trials.cleared = 3
    game._challenge()
    game._accept()
    _check(not game.tree.level("runner_pay") and not game.tree.level("beacon") and game.tree.discovered.has("beacon"),"prestige clears levels only")


func _protocols() -> void:
    var tree := game.tree
    var wallet := game.state.wallet
    var arena := game.arena
    game.speed = 3
    game._process(0.1)
    _check(is_equal_approx(game.state.elapsed,0.3),"three simulation steps")
    game._research()
    game._process(1)
    _check(is_equal_approx(game.state.elapsed,0.3),"paused while shopping")
    game._close_menus()
    game.speed = 1
    game.state.credits = 50000
    game._buy("crawler")
    game._buy("crawler_hp")
    game._buy("crawler_pack",3)
    game._farm()
    _check(arena.enemies.size() == 19,"three additional escorts on opening")
    arena.clear_threats()
    game._buy("runner")
    game.population.spawn(arena,tree,6,"runner")
    _check(arena.enemies.size() == 6,"no escorts for lure")
    arena.clear_threats()
    for i in 8:
        game._farm()
    _check(arena.enemies.size() == 48,"escorts honor capacity")
    arena.clear_threats()
    game.trials.cleared = 1
    wallet.deposit("bio",32)
    var quote := tree.quote("shell",wallet,1,5)
    var before := wallet.balances.duplicate()
    game._buy("shell",3)
    _check(quote.count == 2 and wallet.balances == before,"partial bulk request rejected")
    game._buy("shell",quote.count)
    _check(tree.level("shell") == 2 and wallet.amount("bio") == 32-quote.cost.bio and game.state.credits == before.scrap-quote.cost.scrap,"mixed bulk cost")
    for rank in range(1,6):
        game.trials.cleared = 3
        game._challenge()
        game._accept()
        _check(tree.prestige == rank and not game.protocols.builder,"manual start at each prestige")
        game.state.credits = 1000
        match rank:
            1:
                _check(tree.level("runner") == 1,"inherited biomass source")
                game._cores()
                game._protocol("shell")
                game._protocol("bio")
                _check(game.state.credits == 940 and wallet.amount("bio") == 5 and not wallet.balances.has("shell"),"only trade discovered currencies")
                game._close_menus()
                game.state.total_kills = 499
                var start := wallet.amount("core")
                arena.spawn_enemy(1).take_damage(999)
                arena.spawn_enemy(1).take_damage(999)
                _check(wallet.amount("core") == start+1,"milestone pays once")
            2:
                game._buy("reactor_gun")
                game._buy("socket")
                game._cores()
                game._protocol("primary")
                _check(arena.crit_chance > 0 and arena.crit_bonus == 3 and game.protocols.secondary == 2,"modifiers remain distinct")
                game._close_menus()
            3:
                game.population.spawn(arena,tree,8,"crawler")
                _check(arena.enemies[0].max_hp == 3 and arena.enemies[7].max_hp == 4,"genetic burst")
                arena.clear_threats()
            4:
                game._cores()
                game._protocol("builder")
                game._close_menus()
                game._process(0.1)
                _check(arena.defenses.free_build,"automation preserves starter")
                game._open_pad(0)
                game._build(0,0)
                game.state.credits = 150
                game._process(0.1)
                _check(not arena.defenses.slots[1] and game.state.credits == 150,"automation reserve")
                game.state.credits = 1000
                game.protocols.cooldown = 0
                game._process(0.1)
                _check(arena.defenses.slots[1] != null and game.state.credits == 975,"automation buys a gun")
            5:
                game._cores()
                game._protocol("heat")
                game._close_menus()
                for action in [0,-1,-1]:
                    game._open_pad(0)
                    game._build(0,action)
                game._evolve(0,0)
                var tower := arena.defenses.slots[0]
                var enemy := arena.spawn_enemy(1)
                tower.shot_count = 4
                arena.launch(tower.position,enemy,tower)
                _check(enemy.burn == 0,"no early hybrid")
                tower.shot_count = 5
                arena.launch(tower.position,enemy,tower)
                _check(enemy.burn > 0,"evolved hybrid shot")
    game._save()
    _open()
    _check(game.tree.prestige == 5 and game.protocols.heat and game.protocols.primary == 1 and game.arena.hybrid_period == 5,"protocol checkpoint")
    var file := game.checkpoint.data
    file.set_value("protocols","primary",2)
    _check(not game.checkpoint.Validation.valid(file),"reject duplicate modifiers")
    file.set_value("protocols","primary",1)
    file.set_value("run","generation",8)
    _check(not game.checkpoint.Validation.valid(file),"reject invalid burst counter")
