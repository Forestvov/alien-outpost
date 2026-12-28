extends RefCounted

signal changed

enum Upgrade { DAMAGE, RANGE }

const START_RANGE := 310.0
const KILL_REWARD := 5

var credits: int
var wave: int
var kills: int
var turret_damage: int
var turret_range: float
var game_over: bool


func _init() -> void:
    reset()


func reset() -> void:
    credits = 0
    wave = 1
    kills = 0
    turret_damage = 1
    turret_range = START_RANGE
    game_over = false
    changed.emit()


func record_kill() -> void:
    credits += KILL_REWARD
    kills += 1
    changed.emit()


# Resolve the whole frame before advancing a wave. A lethal attack wins ties.
func finish_frame(reactor_destroyed: bool) -> void:
    if game_over:
        return
    if reactor_destroyed:
        game_over = true
    elif kills >= wave * 8:
        wave += 1
        kills = 0
    else:
        return
    changed.emit()


func price(upgrade: Upgrade) -> int:
    match upgrade:
        Upgrade.DAMAGE:
            return 20 + turret_damage * 15
        Upgrade.RANGE:
            # Preserve the original alternating 30/40 increase per 35 px.
            return 25 + int((turret_range - START_RANGE) / 10.0) * 10
    return -1


func purchase(upgrade: Upgrade) -> bool:
    var cost := price(upgrade)
    if game_over or cost < 0 or credits < cost:
        return false
    credits -= cost
    match upgrade:
        Upgrade.DAMAGE:
            turret_damage += 1
        Upgrade.RANGE:
            turret_range += 35.0
    changed.emit()
    return true
