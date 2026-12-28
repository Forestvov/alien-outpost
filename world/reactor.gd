extends Node2D
# The ship's reactor is the sole damage target and owns hull integrity.
signal damaged(amount: int)
signal repaired
signal blocked

const MAX_HP := 100
var hp := MAX_HP
var barrier := false
var spare := false
var reflect := false


func reset(skills: Array[String] = []) -> void:
    hp = MAX_HP
    barrier = "shield" in skills
    spare = "revive" in skills
    reflect = "mirror" in skills


func repair(amount: int) -> void:
    if hp > 0 and hp < MAX_HP:
        hp = mini(MAX_HP, hp + amount)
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
    damaged.emit(amount)
