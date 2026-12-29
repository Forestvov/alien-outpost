extends RefCounted

signal changed

enum Upgrade { DAMAGE, RANGE }

const START_RANGE := 310.0
const KILL_REWARD := 5
const BOSS_REWARD := 25

var elapsed := 0.0
var earned := 0
var wallet := preload("res://expedition/wallet.gd").new()
var credits: int:
    get: return wallet.amount("scrap")
    set(value): wallet.balances["scrap"] = value
var wave: int
var kills: int
var turret_damage: int
var turret_range: float
var game_over: bool
var total_kills := 0
var programs: Array[String] = []
var bonus := 0
var pulse_time := 0.0


func _init() -> void:
    reset()


func reset(skills: Array[String] = [], reserve: int = 0) -> void:
    elapsed = 0
    earned = 0
    credits = reserve
    programs = skills
    total_kills = 0
    bonus = 0
    pulse_time = 0.0
    wave = 1
    kills = 0
    turret_damage = 1
    turret_range = START_RANGE
    game_over = false
    changed.emit()


func earn(amount: int) -> void:
    credits += amount
    earned += amount


func record_kill(boss: bool = false, extra: int = 0) -> void:
    total_kills += 1
    if "bounty" in programs and total_kills % 5 == 0:
        earn(5)
    if "charge" in programs:
        pulse_time = maxf(0.0, pulse_time - 1.0)
    if boss:
        earn(BOSS_REWARD)
        if "symbiosis" in programs:
            bonus += 2
    earn(KILL_REWARD + extra)
    kills += 1
    changed.emit()


# Resolve the whole frame before advancing a wave. A lethal attack wins ties.
func finish_frame(reactor_destroyed: bool, boss_alive: bool = false) -> void:
    if game_over:
        return
    if reactor_destroyed:
        game_over = true
    elif not boss_alive and kills >= wave * 8:
        if "grant" in programs:
            earn(10)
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
    improve(upgrade)
    return true


func improve(upgrade: Upgrade) -> void:
    match upgrade:
        Upgrade.DAMAGE:
            turret_damage += 1
        Upgrade.RANGE:
            turret_range += 35.0
    changed.emit()
