extends RefCounted

const Enemy := preload("res://combat/enemy.gd")
const Turret := preload("res://combat/turret.gd")
const Feedback := preload("res://combat/feedback.gd")
const Kind := Turret.Spec.Kind


static func fire(tower: Turret, muzzle: Vector2, target: Enemy, enemies: Array[Enemy],
        skills: Array[String], fx: Feedback) -> void:
    var kind := tower.spec.kind
    var color := tower.spec.tint
    var damage := tower.spec.power + tower.level - 1
    var origin := tower.position
    var axis := origin.direction_to(target.position)
    var reach := tower.attack_range
    if kind == Kind.ARC or kind == Kind.DISC:
        var disc := kind == Kind.DISC
        var count := 2 if disc else 3
        if ("ricochet" if disc else "capacitor") in skills:
            count += 2
        var used: Array[Enemy] = []
        var current := target
        var previous := muzzle
        for jump in count:
            if current == null:
                break
            used.append(current)
            var hit := current.position
            fx.beam(previous, hit + Vector2(0, -18), color)
            previous = hit + Vector2(0, -18)
            if disc and current.spec.kind != Enemy.Spec.Kind.BOSS:
                current.position += origin.direction_to(hit) * (31 if "ricochet" in skills else 18)
            current.take_damage(current.direct_damage(damage, skills), tower.critical_volley())
            current = null
            var best := 145.0 * 145.0
            for other in enemies:
                var dist := hit.distance_squared_to(other.position)
                if dist < best and not other in used:
                    current = other
                    best = dist
        return
    if kind == Kind.RAIL:
        fx.beam(muzzle, origin + axis * reach + Vector2(0, -18), color)
    for i in range(enemies.size() - 1, -1, -1):
        var enemy := enemies[i]
        var offset := enemy.position - origin
        var along := axis.dot(offset)
        if offset.length_squared() > reach * reach or along < 0:
            continue
        if kind == Kind.RAIL:
            if absf(axis.cross(offset)) > (36 if "capacitor" in skills else 18):
                continue
        else:
            if along < offset.length() * 0.84:
                continue
            enemy.burn = 2.1
            enemy.burn_power = 3 if "smelter" in skills else 1
            fx.beam(muzzle, enemy.position + Vector2(0, -18), color)
        enemy.take_damage(enemy.direct_damage(damage, skills), tower.critical_volley())
