extends SceneTree

const Main := preload("res://scripts/main.gd")
const GAME := preload("res://main.tscn")
const WARMUP := 30
const SAMPLES := 180
const STEP := 1.0 / 60.0

var game: Main
var failed := false


func _initialize() -> void:
    _run.call_deferred()


func _run() -> void:
    game = GAME.instantiate() as Main
    game.research.path = ""
    root.add_child(game)
    game.set_process(false)
    var headless := DisplayServer.get_name() == "headless"
    print("Display: ", DisplayServer.get_name(), " | Time in microseconds")
    if "--full-arsenal" in OS.get_cmdline_user_args():
        await _measure(200, 0, 1, true)
    else:
        for burst in [0, 24]:
            for count in [50, 100, 200]:
                await _measure(count, burst, 5 if headless else 1)
    quit(1 if failed else 0)


func _measure(count: int, burst: int, repeats: int, full: bool = false) -> void:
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
                game._build(pad, pad % game.arena.defenses.OPTIONS.size())
            if game.arena.defenses.slots.has(null):
                push_error("Incomplete arsenal")
                failed = true
        for index in count:
            var enemy := game.arena.spawn_enemy(game.state.wave)
            var offset := Vector2.from_angle(TAU * index / count) * (190.0 + index % 50)
            enemy.position = game.reactor.position + offset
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


func _sum(total: int, value: int) -> int:
    return total + value
