extends Node2D
# The ship's reactor is the sole damage target and owns hull integrity.
signal damaged(amount: int)
signal paid
signal repaired
signal blocked

const MAX_HP := 100
var capacity := MAX_HP
var hp := MAX_HP
var barrier := false
var insurance := false
var spare := false
var reflect := false


func reset(skills: Array[String] = []) -> void:
    capacity = MAX_HP
    hp = capacity
    barrier = "shield" in skills
    insurance = false
    spare = "revive" in skills
    reflect = "mirror" in skills


func repair(amount: int) -> void:
    if hp > 0 and hp < capacity:
        hp = mini(capacity, hp + amount)
        repaired.emit()


func take_damage(amount: int) -> void:
    if amount <= 0 or hp == 0:
        return
    if barrier:
        barrier = false
        blocked.emit()
        return
    hp = maxi(0, hp - amount)
    if hp == 0 and spare:
        spare = false
        hp = 30
    elif hp == 0 and insurance:
        hp = 25
        insurance = false
    damaged.emit(amount)


func pay(amount: int) -> bool:
    if amount <= 0 or hp <= amount:
        return false
    hp -= amount
    paid.emit()
    return true
