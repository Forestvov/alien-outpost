extends RefCounted

const Enemy := preload("res://combat/enemy.gd")
const Fields := preload("res://combat/fields.gd")
const Tower := preload("res://combat/turret.gd")
const Kind := Tower.Spec.Kind
const Form := Tower.Form
const Element := Enemy.Element

enum Reaction { THERMAL, CONDUCTION, COLLAPSE, SHATTER, DETONATION }
const NAMES := ["Термошок", "Проводник", "Коллапс", "Раскол", "Подрыв напалма"]
const COLORS := [Color("ff9766"), Color("62edff"), Color("cf91ff"), Color("a5c4ff"), Color("ff6885")]
const RADII := [86.0, 150.0, 130.0, 155.0, 110.0]
const DAMAGE := [4, 3, 7, 6, 6]
const PULSE_RADIUS := 235.0
const RECOVERY := 0.8
const SEPARATION := 100.0

class Event:
    var kind: Reaction
    var center: Vector2
    var primary: int
    var remaining := RECOVERY

signal triggered(kind: Reaction, center: Vector2, damage: int)
signal arc(start: Vector2, end: Vector2, tint: Color)

var pending: Array[Event] = []
var recent: Array[Event] = []
var counts: Array[int] = []
var totals: Array[int] = []
var fields: Fields


func _init() -> void:
    counts.resize(NAMES.size())
    totals.resize(NAMES.size())
    clear()


func clear() -> void:
    counts.fill(0)
    totals.fill(0)
    recent.clear()
    pending.clear()


func advance(delta: float) -> void:
    for i in range(recent.size() - 1, -1, -1):
        recent[i].remaining -= delta
        if recent[i].remaining <= 0.0:
            recent.remove_at(i)


func contact(element: Element, enemy: Enemy) -> void:
    match element:
        Element.COLD, Element.HEAT:
            if enemy.burn > 0.0 and enemy.chilled > 0.0:
                _queue(Reaction.THERMAL, enemy.position)
        Element.ARC:
            if enemy.chilled > 0.0:
                _queue(Reaction.CONDUCTION, enemy.position, enemy.get_instance_id())
            _field_hit(Form.NAPALM, Reaction.DETONATION, enemy.position)
        Element.RAIL:
            if enemy.frozen > 0.0:
                _queue(Reaction.SHATTER, enemy.position, enemy.get_instance_id())


func mortar(point: Vector2, owner_id: int) -> void:
    _field_hit(Form.GRAVITY, Reaction.COLLAPSE, point, owner_id)


func _field_hit(form: Form, kind: Reaction, point: Vector2, source: int = 0) -> void:
    for zone in fields.zones:
        if zone.form != form or zone.spent or (source != 0 and source == zone.owner_id):
            continue
        if point.distance_squared_to(zone.center) <= zone.radius * zone.radius:
            if _queue(kind, zone.center):
                zone.spent = true
                fields.queue_redraw()
                return


func _queue(kind: Reaction, center: Vector2, primary: int = 0) -> bool:
    # Each local group pays for one reaction, even under a multi-hit cone or field.
    for event in recent:
        if event.kind == kind and event.center.distance_squared_to(center) < SEPARATION * SEPARATION:
            return false
    var event := Event.new()
    event.kind = kind
    event.center = center
    event.primary = primary
    pending.append(event)
    recent.append(event)
    return true


func resolve(enemies: Array[Enemy]) -> void:
    # Finish the triggering volley first. Secondary damage never applies elements.
    for event in pending:
        var damage := _burst(event, enemies) if event.primary == 0 else _spread(event, enemies)
        counts[event.kind] += 1
        totals[event.kind] += damage
        triggered.emit(event.kind, event.center, damage)
    pending.clear()


func _burst(event: Event, enemies: Array[Enemy]) -> int:
    var radius: float = RADII[event.kind]
    var total := 0
    for i in range(enemies.size() - 1, -1, -1):
        var enemy := enemies[i]
        if event.center.distance_squared_to(enemy.position) <= radius * radius:
            total += enemy.take_damage(DAMAGE[event.kind])
    return total


func _spread(event: Event, enemies: Array[Enemy]) -> int:
    var shattered := event.kind == Reaction.SHATTER
    var limit := 4 if shattered else 3
    var radius: float = RADII[event.kind]
    var nearest: Array[Enemy] = []
    var distances: Array[float] = []
    var primary: Enemy
    for enemy in enemies:
        if enemy.get_instance_id() == event.primary:
            primary = enemy
            continue
        var distance := event.center.distance_squared_to(enemy.position)
        if distance > radius * radius:
            continue
        var index := distances.bsearch(distance, false)
        if index < limit:
            nearest.insert(index, enemy)
            distances.insert(index, distance)
            if nearest.size() > limit:
                nearest.pop_back()
                distances.pop_back()
    var total := primary.take_damage(DAMAGE[event.kind]) if primary else 0
    for other in nearest:
        arc.emit(event.center + Vector2.UP * 18, other.position + Vector2.UP * 18, COLORS[event.kind])
        total += other.take_damage(5 if shattered else 3)
    return total


class Pair:
    var first := -1
    var second := -1
    var overlap := -INF


# Find a pair with the widest shared targeting lane. Slot -2 represents the ship pulse.
static func loadout(slots: Array[Tower], programs: Array[String], ship: Vector2) -> Array[Pair]:
    var ice: Array[int] = []
    var flame: Array[int] = []
    var electricity: Array[int] = []
    var mortars: Array[int] = []
    var gravity: Array[int] = []
    var frozen: Array[int] = []
    var rail: Array[int] = []
    var napalm: Array[int] = []
    for i in slots.size():
        var tower := slots[i]
        if not tower:
            continue
        match tower.spec.kind:
            Kind.CRYO:
                ice.append(i)
                if tower.form == Form.ZERO:
                    frozen.append(i)
            Kind.ARC:
                electricity.append(i)
            Kind.MORTAR:
                mortars.append(i)
                if tower.form == Form.GRAVITY:
                    gravity.append(i)
            Kind.GRAVITY:
                gravity.append(i)
            Kind.RAIL, Kind.ORBITAL:
                rail.append(i)
            Kind.FIRE:
                if tower.form != Form.PLASMA:
                    flame.append(i)
                if tower.form == Form.NAPALM:
                    napalm.append(i)
    if "icewave" in programs:
        ice.append(-2)
    return [_pair(ice, flame, slots, ship), _pair(ice, electricity, slots, ship),
        _pair(gravity, mortars, slots, ship), _pair(frozen, rail, slots, ship),
        _pair(napalm, electricity, slots, ship)]


static func _pair(first: Array[int], second: Array[int], slots: Array[Tower], ship: Vector2) -> Pair:
    var result := Pair.new()
    for a in first:
        var center := ship if a == -2 else slots[a].position
        var radius := PULSE_RADIUS if a == -2 else slots[a].attack_range
        for b in second:
            if a == b:
                continue
            var shared := radius + slots[b].attack_range - center.distance_to(slots[b].position)
            if shared > result.overlap:
                result.first = a
                result.second = b
                result.overlap = shared
    return result
