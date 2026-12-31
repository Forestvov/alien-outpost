extends Node2D

const Arena := preload("res://world/arena.gd")
const Growth := preload("res://expedition/growth.gd")
const TOWERS := ["","mortar","cryo","arc","rail","fire","disc","sniper","gravity", "acid", "orbital", "hive", "bio_gun", "quantum"]
var shield_time := 0.0
var repair_time := 0.0
var drone_time := 0.0
var drones: Array[Vector2] = []


static func hull_capacity(plating: int) -> int:
    return Arena.Reactor.MAX_HP + 20 * plating


static func site_count(rings: int, dock: int) -> int:
    return mini(12, 6 + 2 * rings + dock)


func slots(tree: Growth) -> int:
    return site_count(tree.level("slots"),tree.level("dock"))


func reset() -> void:
    shield_time = 0
    repair_time = 0
    drone_time = 0
    drones.clear()
    queue_redraw()


func apply(tree: Growth, arena: Arena) -> void:
    arena.reactor.capacity = hull_capacity(tree.level("plating"))
    arena.crit_chance = 0.05 * tree.level("keen")
    arena.crit_bonus = tree.level("lethal")
    arena.defenses.available_slots = slots(tree)
    arena.fire_multiplier = 1.0 + tree.level("drive") * 0.1 + tree.level("engine") * 0.08
    arena.reactor.reflect = "mirror" in arena.skills
    arena.turret.split_period = 2 if tree.level("salvo") else (4 if tree.level("fork") else 0)
    arena.sync_weapons()


func advance(delta: float, tree: Growth, arena: Arena) -> bool:
    var ship := arena.reactor
    if tree.level("repair_drone"):
        repair_time += delta
        if repair_time >= 8:
            repair_time -= 8
            ship.repair(3 * tree.level("repair_drone"))
    if ship.barrier:
        shield_time = 0
    elif tree.level("recharge") or tree.prestige >= 5:
        shield_time += delta
        if shield_time >= 36 - 6 * tree.level("recharge"):
            shield_time = 0
            ship.barrier = true
    var wing := tree.level("wing") + int(tree.prestige >= 4)
    if wing:
        drones.resize(wing)
        drone_time -= delta
        for i in wing:
            var offset := Vector2.from_angle(arena.fx.phase * 1.6 + TAU * i / wing)
            drones[i] = ship.position + offset * Vector2(116,76) + Vector2.UP * 30
            if drone_time <= 0:
                var unit := Arena.Special.next_target(drones[i], arena.enemies, [], 275)
                if unit:
                    arena.feedback.beam(drones[i],unit.position,Color("65ffd3"))
                    unit.take_damage(5)
        if drone_time <= 0:
            drone_time = 0.7
        queue_redraw()
    if tree.level("auto"):
        var count := 0
        for unit in arena.enemies:
            if tree.level("nova") or unit.position.distance_to(ship.position) <= arena.synergies.PULSE_RADIUS:
                count += 1
                if count >= 5:
                    return true
    return false


func _draw() -> void:
    for p in drones:
        draw_line(p-Vector2(17,0),p+Vector2(17,0),Color("2b1437"),10,true)
        draw_circle(p,12,Color("271838"))
        draw_circle(p,9,Color("ffcf65"))
        draw_circle(p+Vector2(0,2),6,Color("2c244c"))
        draw_circle(p+Vector2(0,2),3,Color("65ffde"))
        for side in [-1,1]:
            draw_circle(p+Vector2(15*side,-2),5,Color("8affed"))
