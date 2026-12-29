extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const BossForm := Enemy.Spec.BossForm
const Defense := preload("res://run/defenses.gd")
const Reactor := preload("res://world/reactor.gd")
const Feedback := preload("res://combat/feedback.gd")
const WARN := Color("ff6680")
const CAST := 2.4
const ATTACKS := ["Штраф • 9 ОЗ", "Выводок • 4 шмыга", "Помехи • 3 башни"]
signal summoned(point: Vector2)
signal warning(text: String)
signal cast_started
signal resolved(interrupted: bool)

var leader: Enemy
var wait := 1.8
var cast := 0.0
var required := 0
var initial := 0
var targets: Array[int] = []
var jammed: Array[int] = []
var hull := Vector2.ZERO


func clear() -> void:
    leader = null
    wait = 1.8
    cast = 0
    targets.clear()
    jammed.clear()
    queue_redraw()


func promote(enemy: Enemy, wave: int, index: int) -> void:
    if wave % 5 == 3 and index == 1:
        enemy.promote(Enemy.Elite.CAPTAIN)
        warning.emit(tr("Мини-босс • Бригадир лечит отряд каждые 3 с. Награда +15 лома."))
    elif wave >= 4 and index % 9 == 0:
        var rush := index % 18 == 9
        enemy.promote(Enemy.Elite.RUSH if rush else Enemy.Elite.PLATED)
        warning.emit(tr("Элита • Курьер ускорен на 52%") if rush else tr("Элита • Броненосец получил 4 брони"))


func _begin(sites: Defense) -> void:
    cast = CAST
    initial = leader.hp + leader.armor
    required = maxi(4, ceili(leader.max_hp * 0.12))
    targets.clear()
    if leader.spec.variant == BossForm.INSPECTOR:
        for i in sites.slots.size():
            if sites.slots[i]:
                targets.append(i)
        targets.sort_custom(func(i: int, j: int) -> bool:
            return leader.position.distance_squared_to(Defense.PADS[i]) < leader.position.distance_squared_to(Defense.PADS[j]))
        targets.resize(mini(3, targets.size()))
    cast_started.emit()


func hint() -> String:
    if cast <= 0 or not is_instance_valid(leader):
        return ""
    var remaining := maxi(0, required - initial + leader.hp + leader.armor)
    var ability := tr(ATTACKS[leader.spec.variant])
    if leader.spec.variant == BossForm.INSPECTOR:
        ability = tr("Помехи • башен %d") % targets.size() if targets else tr("Разряд • 6 ОЗ")
    return tr("%s   /   %.1f с   /   Для срыва %d урона") % [ability, cast, remaining]


func _finish(interrupted: bool, sites: Defense, ship: Reactor, fx: Feedback) -> void:
    wait = 5.0
    cast = 0
    resolved.emit(interrupted)
    if interrupted:
        leader.frozen = maxf(leader.frozen, 0.8)
        leader.queue_redraw()
        warning.emit(tr("Атака сорвана! Босс оглушён."))
    elif leader.spec.variant == BossForm.SORTER:
        summoned.emit(leader.position)
    elif leader.spec.variant == BossForm.INSPECTOR and targets:
        for i in targets:
            sites.slots[i].jam = 3.0
            jammed.append(i)
            fx.beam(leader.position, Defense.PADS[i], WARN)
    else:
        fx.beam(leader.position, ship.position, WARN)
        ship.take_damage(9 if leader.spec.variant == BossForm.DIRECTOR else 6)
    targets.clear()
    queue_redraw()


func advance(delta: float, boss: Enemy, sites: Defense, ship: Reactor, fx: Feedback) -> void:
    for j in range(jammed.size() - 1, -1, -1):
        var gun := sites.slots[jammed[j]]
        gun.jam = maxf(0, gun.jam - delta)
        if gun.jam == 0:
            jammed.remove_at(j)
        queue_redraw()
    if not boss:
        if cast > 0:
            cancel()
        return
    if leader != boss:
        leader = boss
        wait = 1.8
        hull = ship.position
    if cast > 0 and initial - boss.hp - boss.armor >= required:
        _finish(true, sites, ship, fx)
    elif cast > 0:
        cast = maxf(0, cast - maxf(0, delta - boss.frozen))
        if cast == 0:
            _finish(false, sites, ship, fx)
        queue_redraw()
    else:
        wait -= maxf(0, delta - boss.frozen)
        if wait <= 0:
            _begin(sites)
            queue_redraw()


func cancel() -> void:
    cast = 0
    leader = null
    targets.clear()
    queue_redraw()


func _draw() -> void:
    for i in jammed:
        var center: Vector2 = Defense.PADS[i] + Vector2.UP * 30
        draw_circle(center, 16, Color("2a163a"))
        for side in [-1, 1]:
            var line := Vector2(9, side * 9)
            draw_line(center - line, center + line, WARN, 5, true)
    if cast <= 0 or not is_instance_valid(leader):
        return
    var p := leader.position + Vector2.UP * 48
    var radius := 84.0 + 5.0 * sin(cast * 12)
    draw_arc(p, radius, 0, TAU, 56, Color("321731"), 7, true)
    draw_arc(p, radius, -PI / 2, TAU * cast / CAST - PI / 2, 56, WARN, 4, true)
    if leader.spec.variant == BossForm.SORTER:
        for i in 4:
            draw_circle(p + Vector2.from_angle(PI * i / 2) * radius, 7, WARN)
    elif targets.is_empty():
        draw_dashed_line(p, hull, WARN, 3, 10)
        draw_arc(hull, 55, 0, TAU, 36, WARN, 3)
    else:
        for i in targets:
            draw_dashed_line(p, Defense.PADS[i], WARN, 3, 10)
            draw_arc(Defense.PADS[i], 42, 0, TAU, 32, WARN, 3)
