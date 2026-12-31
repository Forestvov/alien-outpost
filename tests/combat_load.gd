extends SceneTree

const Kind := preload("res://data/defenses/spec.gd").Kind
const Session := preload("res://scripts/expedition.gd")
const Main := preload("res://scripts/main.gd")
const GAME := preload("res://main.tscn")
const WARMUP := 30
const SAMPLES := 180
const SYNERGY_BUILD := [Kind.FIRE, Kind.CRYO, Kind.MORTAR, Kind.MORTAR, Kind.CRYO, Kind.ARC,
    Kind.ARC, Kind.RAIL, Kind.ARC, Kind.RAIL, Kind.FIRE, Kind.MORTAR]
const STEP := 1.0 / 60.0

var game: Main
var failed := false


func _initialize() -> void:
    _run.call_deferred()


func _run() -> void:
    var expedition := "--expedition" in OS.get_cmdline_user_args()
    if expedition:
        var session := preload("res://expedition.tscn").instantiate() as Session
        session.checkpoint.path = ""
        # Keep the stationary benchmark independent of farm events.
        session.migration.timer = 120
        session.migration.spacing = 120
        session.tree.levels["slots"] = 3
        for key: String in session.systems.TOWERS:
            if key:
                session.tree.levels[key] = 1
        game = session
    else:
        game = GAME.instantiate() as Main
    game.research.path = ""
    root.add_child(game)
    game.set_process(false)
    var headless := DisplayServer.get_name() == "headless"
    print("Display: ", DisplayServer.get_name(), " | Time in microseconds")
    if "--advanced" in OS.get_cmdline_user_args() and expedition:
        await _measure(200, 0, 1, true, true)
    elif "--chain" in OS.get_cmdline_user_args():
        await _measure_chain()
    elif "--synergies" in OS.get_cmdline_user_args():
        await _measure(200, 0, 1, true, true, true)
    elif "--evolved" in OS.get_cmdline_user_args():
        await _measure(200, 0, 1, true, true)
    elif "--full-arsenal" in OS.get_cmdline_user_args():
        await _measure(200, 0, 1, true)
    else:
        for burst in [0, 24]:
            for count in [50, 100, 200]:
                await _measure(count, burst, 5 if headless else 1)
    quit(1 if failed else 0)


func _measure(count: int, burst: int, repeats: int, full: bool = false,
        evolved: bool = false, synergies: bool = false) -> void:
    var baseline := get_node_count()
    var steps := 3600 if full else SAMPLES
    var peak := 0
    var ticks: Array[int] = []
    var frames: Array[int] = []
    for trial in repeats:
        seed(12345)
        game.spawn_timer = 100.0
        if full:
            game.state.credits = 10000
            for pad in game.hud.pads.size():
                game._open_pad(pad)
                var kind: int = SYNERGY_BUILD[pad] if synergies else pad % 8
                if "--advanced" in OS.get_cmdline_user_args() and game is Session:
                    kind = 8 + pad % 6
                game._build(pad,kind)
                if evolved:
                    for level in 2:
                        game._open_pad(pad)
                        game._build(pad, -1)
                    var branch := int(pad in [1, 2, 4, 5, 8]) if synergies else int(pad in [1, 2, 3, 5, 6, 8])
                    if "--advanced" in OS.get_cmdline_user_args():
                        branch = int(pad >= 6)
                    game._evolve(pad, branch)
                    if game is Session:
                        for grade in [4,5]:
                            game._open_pad(pad)
                            game._build(pad,-1)
                            if game.arena.defenses.slots[pad].level != grade:
                                push_error("Missing expedition weapon grade")
                                failed = true
                    if game.arena.defenses.slots[pad].form == 0:
                        push_error("Missing evolution")
                        failed = true
            if game.arena.defenses.slots.has(null):
                push_error("Incomplete arsenal")
                failed = true
        for index in count:
            var enemy := game.arena.spawn_enemy(game.state.wave)
            var offset := Vector2.from_angle(TAU * index / count) * (190.0 + index % 50)
            enemy.position = game.reactor.position + offset
            if synergies:
                var centers := [Vector2(350, 240), Vector2(843, 242), Vector2(762, 545), Vector2(503, 535)]
                enemy.position = centers[index % 4] + Vector2.from_angle(index * 2.4) * (22 + index % 20)
            if full:
                enemy.speed = 0.0
            enemy.hp = 100000 if full else 1000
            enemy.max_hp = enemy.hp
        await process_frame
        for step in WARMUP + steps:
            var start := Time.get_ticks_usec()
            if step % 30 == 0:
                for i in burst:
                    var target := game.arena.enemies[(step + i * 7) % count]
                    game.arena.launch(game.reactor.position + Vector2(0, -18), target)
            game._process(STEP)
            var elapsed := Time.get_ticks_usec() - start
            peak = maxi(peak, game.arena.shots.size())
            await process_frame
            if step >= WARMUP:
                ticks.append(elapsed)
                frames.append(Time.get_ticks_usec() - start)
        if synergies:
            print("Reactions ", game.arena.synergies.counts, " damage ", game.arena.synergies.totals)
            if game.arena.synergies.totals.min() == 0:
                push_error("Missing reaction in stress scenario")
                failed = true
        if game.arena.enemies.size() != count or game.reactor.hp != 100:
            push_error("Encounter changed during measurement")
            failed = true
        game._restart()
        await process_frame
        if get_node_count() != baseline:
            push_error("Node count changed after restart")
            failed = true
    ticks.sort()
    frames.sort()
    print("enemies=%d burst=%d peak=%d tick_mean=%.1f tick_p95=%d frame_mean=%.1f frame_p95=%d nodes_after_reset=%d" % [
        count, burst, peak, float(ticks.reduce(_sum)) / ticks.size(), ticks[ceili(ticks.size() * 0.95) - 1],
        float(frames.reduce(_sum)) / frames.size(), frames[ceili(frames.size() * 0.95) - 1], get_node_count()
    ])


func _measure_chain() -> void:
    var arena := game.arena
    var frames: Array[int] = []
    var baseline := get_node_count()
    for trial in 4:
        seed(12345)
        game.spawn_timer = 100
        arena.turret.cooldown = 100
        for i in 200:
            var enemy := arena.spawn_enemy(1)
            enemy.position = Vector2(260 + i % 20 * 40, 180 + int(i / 20) * 40)
            enemy.speed = 0
        await process_frame
        for step in 90:
            var start := Time.get_ticks_usec()
            if step == 0:
                # A critical kill in the center of each 5 x 5 cell seeds eight chains.
                for i in range(199, -1, -1):
                    if i % 5 == 2 and int(i / 20) % 5 == 2:
                        arena.enemies[i].take_damage(1, true)
            game._process(STEP)
            await process_frame
            if trial > 0:
                frames.append(Time.get_ticks_usec() - start)
        if game.state.total_kills != 200 or game.state.credits != 1000 or not arena.chain.pending.is_empty():
            push_error("Incomplete chain or incorrect payout")
            failed = true
        game._restart()
        await process_frame
        if get_node_count() != baseline:
            push_error("Node count changed after chain restart")
            failed = true
    frames.sort()
    print("chain=200 frame_p95=%d frame_max=%d nodes_after_reset=%d" % [
        frames[ceili(frames.size() * 0.95) - 1], frames[-1], get_node_count()])


func _sum(total: int, value: int) -> int:
    return total + value
