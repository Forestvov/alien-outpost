extends RefCounted

const Enemy := preload("res://combat/enemy.gd")
const RADIUS := 78.0
const DELAY := 0.10
const MAX_DEPTH := 3
signal detonated(point: Vector2, depth: int)

class Blast:
    var center: Vector2
    var depth: int
    var remaining := DELAY

var pending: Array[Blast] = []


func schedule(center: Vector2, depth: int) -> void:
    if depth < 1 or depth > MAX_DEPTH:
        return
    var blast := Blast.new()
    blast.center = center
    blast.depth = depth
    pending.append(blast)


func advance(delta: float, enemies: Array[Enemy]) -> void:
    # Death callbacks can add blasts and hatchlings. New blasts wait for the next tick.
    for i in range(pending.size() - 1, -1, -1):
        var blast := pending[i]
        blast.remaining -= delta
        if blast.remaining > 0.0:
            continue
        pending.remove_at(i)
        detonated.emit(blast.center, blast.depth)
        for j in range(enemies.size() - 1, -1, -1):
            var enemy := enemies[j]
            if blast.center.distance_squared_to(enemy.position) <= RADIUS * RADIUS:
                enemy.take_damage(2, false, blast.depth + 1)
