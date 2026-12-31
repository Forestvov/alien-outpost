extends Node2D

const Population := preload("res://expedition/population.gd")
const State := preload("res://run/run_state.gd")
const Arena := Population.Arena
const Enemy := Arena.Enemy
enum Event { METEOR, GOLD, STORM, CARAVAN, POD, TIME }
const TITLES := ["Метеоритный дождь", "Золотая орда", "Магнитная буря", "Караван", "Грузовая капсула", "Разлом времени"]
const HINTS := ["Метеоры бьют по пришельцам", "Золотые цели дают тройную добычу", "Разряды оглушают стаю",
    "Перехвати перевозчиков • добыча ×4", "Доставка лома и открытых материалов", "Враги движутся вдвое медленнее"]
var rng := RandomNumberGenerator.new()
var bag: Array[int] = []
var current := -1
var timer := 52.0
var remaining := 0.0
var pulse := 0.0
var target := Vector2.ZERO
var batch := 0
var flank := 0.0
var spacing := 0.0


func reset() -> void:
    batch = 0
    bag.clear()
    timer = 52.0
    stop()


func stop() -> void:
    current = -1
    remaining = 0
    queue_redraw()


func begin(id: int, arena: Arena, state: State) -> void:
    current = id
    remaining = 12.0
    timer = 58.0
    pulse = 1.0
    target = arena.reactor.position
    if id == Event.POD:
        state.earn(100 + state.wave*30)
        for key in state.wallet.balances:
            if key not in ["core","scrap"]:
                state.wallet.deposit(key,6)
        state.changed.emit()
        arena.fx.impact(target,Color("58ffe7"),92)
    queue_redraw()


func advance(delta: float, arena: Arena, state: State) -> void:
    timer -= delta
    spacing -= delta
    if spacing <= 0:
        spacing = 0.1
        _separate(arena.enemies)
    if timer <= 0:
        if bag.is_empty():
            for i in Event.size():
                bag.insert(rng.randi_range(0,bag.size()),i)
        begin(bag.pop_back(),arena,state)
    if current < 0:
        return
    remaining -= delta
    if remaining <= 0:
        stop()
        return
    pulse -= delta
    if pulse <= 0 and not arena.enemies.is_empty():
        pulse = 1.35
        var unit := arena.enemies[rng.randi_range(0,arena.enemies.size()-1)]
        target = unit.position
        if current == Event.METEOR:
            arena.feedback.beam(target+Vector2(-94,-160),target,Color("ffb74a"))
            arena.fx.explode(target,0,85)
            arena._area(target,85,12,0)
        elif current == Event.STORM:
            for other in arena.enemies:
                if target.distance_squared_to(other.position) < 14400:
                    other.frozen = maxf(other.frozen,0.65)
                    arena.feedback.beam(target+Vector2.UP*74,other.position,Color("74eaff"))
    queue_redraw()


func pack(arena: Arena, pop: Population, tree: Population.Growth, count: int) -> void:
    batch += 1
    var style := batch % 12
    if style == 4 or style == 8 or current == Event.CARAVAN and style == 1:
        flank = rng.randf_range(0,TAU)
    var rush := style in [4,5,6]
    var convoy := current == Event.CARAVAN
    var first := arena.enemies.size()
    pop.spawn(arena,tree,count + (3 if rush else 0),"",false,true)
    var added := arena.enemies.size()-first
    if added == 0:
        batch -= 1
        return
    for i in added:
        var unit := arena.enemies[first+i]
        if convoy or (batch > 1 and (rush or style in [8,9,10])):
            var spread := 0.16 if convoy else 0.84
            var angle := flank + spread*((i+0.5)/added-0.5)
            if not convoy and not rush and i%2:
                angle += PI
            unit.position = arena.reactor.position + Vector2.from_angle(angle)*Vector2(470,263)*(0.94+0.05*(i%4))
        if current == Event.GOLD and i%3 == 0:
            unit.bounty = 3
        elif convoy and i%4 == 0:
            unit.bounty = 4
            unit.armor += 5
            unit.armor_cap = unit.armor
        if style == 0:
            unit.rank += 1
            unit.max_hp += unit.spec.health
            unit.hp = unit.max_hp
            unit.size_factor *= 1.14
        if style == 6 and i == 0 and batch >= 18:
            unit.promote(Enemy.Elite.CAPTAIN)
        if batch%24 == 0 and i == 0:
            unit.giant = true
            unit.bounty *= 5
            unit.max_hp *= 6
            unit.hp = unit.max_hp
            unit.speed *= 0.72
            unit.size_factor = minf(3.4,unit.size_factor*2.15)
        unit.queue_redraw()


# Keep nearby units apart with a small lateral step. Never push attackers off the hull.
func _separate(enemies: Array[Enemy]) -> void:
    var occupied: Dictionary[Vector2i,Enemy] = {}
    for unit in enemies:
        if unit.frozen > 0:
            continue
        var cell := Vector2i(unit.position / Vector2(30,21))
        var previous := occupied.get(cell) as Enemy
        if previous:
            var axis := previous.position.direction_to(unit.position)
            if axis.is_zero_approx():
                axis = Vector2.RIGHT
            var offset := axis * 2.2
            unit.position += offset
            if previous.frozen <= 0:
                previous.position -= offset
        occupied[cell] = unit


func _draw() -> void:
    if current < 0:
        return
    var alpha := minf(1,remaining)
    if current == Event.POD and remaining > 10:
        var point := Vector2(640,265)-Vector2.UP*minf(0,(11.2-remaining)*360)
        draw_rect(Rect2(point-Vector2(21,17),Vector2(42,34)),Color("281836"))
        draw_rect(Rect2(point-Vector2(16,12),Vector2(32,24)),Color("79ffcf"))
        draw_line(point-Vector2(16,0),point+Vector2(16,0),Color("281836"),4)
    if current == Event.TIME:
        draw_arc(Vector2(640,365),fmod(remaining,2)*250,0,TAU,64,Color("79cfff",0.34*alpha),4)
