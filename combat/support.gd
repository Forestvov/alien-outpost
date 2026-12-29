extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Feedback := preload("res://combat/feedback.gd")
const Special := preload("res://combat/special_fire.gd")
const Models := preload("res://visuals/models.gd")
const FX := preload("res://visuals/combat_fx.gd")
const FIELD := Rect2(95, 78, 1090, 565)
const MINT := Color("78ffe1")
const INK := Color("251833")

class Ally:
    var position: Vector2
    var species: int
    var remaining := 12.0
    var reload := 0.0

class BankShot:
    var position: Vector2
    var edge: Vector2
    var damage: int
    var slot: int
    var target: Enemy
    var previous := 0
    var returning := false

var allies: Array[Ally] = []
var rebounds: Array[BankShot] = []
var adults := 0
var orbital_time := 8.0
var aim := Vector2.ZERO
var countdown := 0.0
var wipes := 0


func clear() -> void:
    allies.clear()
    rebounds.clear()
    adults = 0
    orbital_time = 8.0
    aim = Vector2.ZERO
    countdown = 0.0
    wipes = 0
    queue_redraw()


func recruit(enemy: Enemy) -> void:
    adults += 1
    if adults % 8 != 0:
        return
    var ally := Ally.new()
    ally.position = enemy.position
    ally.species = enemy.spec.kind
    if allies.size() >= 3:
        allies.pop_front()
    allies.append(ally)


func bounce(point: Vector2, start: Vector2, damage: int, slot: int, previous: int) -> void:
    var shot := BankShot.new()
    shot.position = point
    shot.damage = damage
    shot.slot = slot
    shot.previous = previous
    var d := start.direction_to(point)
    if d == Vector2.ZERO:
        d = Vector2.UP
    var dx := (FIELD.end.x if d.x > 0 else FIELD.position.x) - point.x
    var dy := (FIELD.end.y if d.y > 0 else FIELD.position.y) - point.y
    var travel := minf(dx / d.x if d.x else INF, dy / d.y if d.y else INF)
    shot.edge = (point + d * maxf(0, travel)).clamp(FIELD.position, FIELD.end)
    rebounds.append(shot)


func _bank(delta: float, enemies: Array[Enemy], fx: Feedback) -> void:
    for i in range(rebounds.size() - 1, -1, -1):
        var shot := rebounds[i]
        if shot.returning and (not is_instance_valid(shot.target) or shot.target.hp <= 0 or not shot.target.is_inside_tree()):
            rebounds.remove_at(i)
            continue
        var goal := shot.target.position if shot.returning else shot.edge
        shot.position = shot.position.move_toward(goal, 1120.0 * delta)
        if shot.position != goal:
            continue
        if shot.returning:
            shot.target.take_damage(shot.damage, false, 0, shot.slot)
            rebounds.remove_at(i)
        else:
            shot.returning = true
            var used: Array[Enemy] = []
            for enemy in enemies:
                if enemy.get_instance_id() == shot.previous:
                    used.append(enemy)
                    break
            shot.target = Special.next_target(shot.edge, enemies, used, 1500)
            fx.beam(shot.edge, shot.edge - Vector2.UP * 8, MINT)


func _assist(delta: float, enemies: Array[Enemy], fx: Feedback) -> void:
    for i in range(allies.size() - 1, -1, -1):
        var ally := allies[i]
        ally.remaining -= delta
        if ally.remaining <= 0:
            allies.remove_at(i)
            continue
        ally.reload -= delta
        if ally.reload <= 0:
            ally.reload = 0.65
            var target := Special.next_target(ally.position, enemies, [], 370)
            if target:
                fx.beam(ally.position + Vector2.UP * 15, target.position + Vector2.UP * 18, MINT)
                target.take_damage(5)


func _cluster(enemies: Array[Enemy]) -> Vector2:
    # Sample at most 16 candidate centers once per strike.
    var best := -1
    var center := Vector2.ZERO
    for i in range(0, enemies.size(), ceili(enemies.size() / 16.0)):
        var point := enemies[i].position
        var count := 0
        for other in enemies:
            if other.position.distance_squared_to(point) <= 105 * 105:
                count += 1
        if count > best:
            center = point
            best = count
    return center


func advance(delta: float, enemies: Array[Enemy], skills: Array[String], fx: Feedback, effects: FX) -> void:
    if not allies.is_empty() or not rebounds.is_empty():
        _assist(delta, enemies, fx)
        _bank(delta, enemies, fx)
        queue_redraw()
    if wipes > 0:
        wipes -= 1
        effects.explode(Vector2(640, 365), 1, 565)
        for i in range(enemies.size() - 1, -1, -1):
            enemies[i].take_damage(35)
    if not "orbit" in skills:
        return
    orbital_time -= delta
    if countdown > 0:
        countdown = maxf(0, countdown - delta)
        if countdown == 0:
            effects.explode(aim, 0, 105)
            fx.beam(Vector2(aim.x, 62), aim, Color("ffcd75"))
            for i in range(enemies.size() - 1, -1, -1):
                if enemies[i].position.distance_squared_to(aim) <= 105 * 105:
                    enemies[i].take_damage(14)
        queue_redraw()
    elif orbital_time <= 0 and not enemies.is_empty():
        orbital_time = 9.0
        aim = _cluster(enemies)
        countdown = 0.65
        queue_redraw()


func _draw() -> void:
    for shot in rebounds:
        draw_circle(shot.position, 6, INK)
        draw_circle(shot.position, 4, MINT)
    for ally in allies:
        var p := ally.position + Vector2.UP * (15 + 3 * sin(ally.remaining * 5))
        draw_arc(p, 22, -PI / 2, TAU * ally.remaining / 12 - PI / 2, 32, MINT, 3, true)
        draw_circle(p, 16, INK)
        draw_circle(p, 14, Models.SKIN[ally.species])
        draw_circle(p, 10, Color("fff7de"))
        draw_circle(p, 6, INK)
        draw_line(p + Vector2(-4, 0), p + Vector2(4, 0), MINT, 2)
        draw_line(p + Vector2(0, -4), p + Vector2(0, 4), MINT, 2)
    if countdown > 0:
        draw_arc(aim, 105, 0, TAU, 48, Color("ffcc67"), 2, true)
        draw_arc(aim, 105 * countdown / 0.65, 0, TAU, 48, Color.WHITE, 2, true)
        for i in 4:
            var axis := Vector2.from_angle(PI * i / 2)
            draw_line(aim + axis * 78, aim + axis * 114, Color("ffcc67"), 5)
