extends SceneTree

const Game := preload("res://expedition.tscn")
const Session := preload("res://scripts/expedition.gd")
var game: Session
var failed := false
var checks := 0


func _initialize() -> void:
    _run.call_deferred()


func _check(ok: bool, label: String) -> void:
    checks += 1
    if not ok:
        failed = true
        printerr("FAIL: ",label)


func _run() -> void:
    game = Game.instantiate() as Session
    game.checkpoint.path = ""
    root.add_child(game)
    game.set_process(false)
    seed(637)
    game.economy.rng.seed = 111
    game.population.rng.seed = 11
    game.modules.rng.seed = 1
    for rank in 6:
        if failed:
            break
        for wave in 3:
            _prepare()
            if wave == 0:
                _deploy()
            if wave == 2:
                _check(game.tree.level("wing") == 3 and game.tree.level("spitter") == 5,"late equipment")
            game._challenge()
            game._accept()
            for i in 3000:
                game._process(1.0/30)
                if i % 60 == 0:
                    await process_frame
                if game.trials.mode == Session.Mode.FARM:
                    break
            print("Assault rank=",rank," wave=",wave+1," hull=",game.reactor.hp," peak=",game.stats.peak)
            _check(game.trials.cleared == wave + 1,"combat victory")
            if failed:
                break
        if not failed:
            game._challenge()
            game._accept()
            _check(game.tree.prestige == mini(rank+1,5), "rank")
    _check(game.trials.cleared == 3 and game.tree.prestige == 5 and not game.brief.visible,"free play")
    print("Campaign checks: %d, failed=%s" % [checks,failed])
    quit(1 if failed else 0)


func _prepare() -> void:
    # Supply materials only after discovery. All purchases, gates and fights are real.
    for step in 8:
        for id: String in game.state.wallet.balances:
            if id != "core":
                game.state.wallet.deposit(id,50000)
        for id in game.tree.book.plans:
            if game.tree.book.plans[id].branch != 5:
                game._buy(id)


func _deploy() -> void:
    for pad in 12:
        var kind: int = [0,1,2,3,4,0,1,2,0,1,3,2][pad]
        if not game.tree.level(game.systems.TOWERS[kind]):
            kind = 0
        game._open_pad(pad)
        game._build(pad,kind)
        for i in 2:
            game._open_pad(pad)
            game._build(pad,-1)
        game._evolve(pad,0)
        game._close_menus()
