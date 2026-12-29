extends RefCounted

const Growth := preload("res://expedition/growth.gd")
const Fauna := preload("res://progression/fauna.gd")
const Arena := preload("res://world/arena.gd")
const IDS := ["crawler", "runner", "shell", "medic", "brood", "spitter", "blink"]
var rng := RandomNumberGenerator.new()


func cap(tree: Growth) -> int:
    return 12 + 12 * tree.active("limit")


func interval(tree: Growth) -> float:
    return 3.0 / (1 + 0.24 * tree.active("pace"))


func weight(i: int, tree: Growth) -> float:
    return tree.active(IDS[i]) * (1.0 if i == 0 else 1.0 + 0.3 * tree.level("rare"))


func sample(tree: Growth) -> int:
    var total := 0.0
    var selected := 0
    for i in IDS.size():
        var value := weight(i, tree)
        if value > 0:
            total += value
            if rng.randf() * total < value:
                selected = i
    return selected


func spawn(arena: Arena, tree: Growth, count: int) -> void:
    for j in mini(count, maxi(0, cap(tree) - arena.enemies.size())):
        var i := sample(tree)
        var unit := arena.spawn_enemy(1, Fauna.SPECIES[i])
        unit.position = arena.reactor.position + (unit.position - arena.reactor.position).limit_length(300)
        var rank := tree.active("bulk")
        unit.mutate(rank, unit.extra_salvage)
        if rng.randf() < tree.active("elite") * 0.04:
            unit.promote(Arena.Enemy.Elite.RUSH if rng.randf() < 0.5 else Arena.Enemy.Elite.PLATED)
