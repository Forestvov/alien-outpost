extends RefCounted

const Turret := preload("res://combat/turret.gd")
const Spec := preload("res://data/defenses/spec.gd")
const TOWER := preload("res://combat/turret.tscn")
const OPTIONS := [
    preload("res://data/defenses/gun.tres"),
    preload("res://data/defenses/mortar.tres"),
    preload("res://data/defenses/cryo.tres"),
    preload("res://data/defenses/arc.tres"),
    preload("res://data/defenses/rail.tres"),
    preload("res://data/defenses/fire.tres"),
    preload("res://data/defenses/disc.tres"),
    preload("res://data/defenses/sniper.tres")
]
const PADS := [
    Vector2(405, 365), Vector2(518, 229), Vector2(762, 229),
    Vector2(875, 365), Vector2(762, 501), Vector2(518, 501),
    Vector2(302, 209), Vector2(640, 142), Vector2(978, 209),
    Vector2(978, 519), Vector2(640, 577), Vector2(302, 519)
]
var slots: Array[Turret] = []
var free_build := true
var available_slots := PADS.size()


func reset() -> void:
    for tower in slots:
        if tower:
            tower.free()
    slots.clear()
    slots.resize(PADS.size())
    free_build = true


func price(index: int, kind: int, skills: Array[String]) -> int:
    if index < 0 or index >= slots.size():
        return -1
    var tower := slots[index]
    if tower:
        if kind != -1 or tower.level >= Turret.MAX_LEVEL:
            return -1
        return tower.spec.price + 15 * (tower.level - 1)
    if kind < 0 or kind >= OPTIONS.size():
        return -1
    if free_build:
        return 0
    return OPTIONS[kind].price - (10 if "trade" in skills else 0)


func install(index: int, kind: int, layer: Node2D, fire: Callable) -> void:
    if slots[index]:
        slots[index].level += 1
        return
    var tower := TOWER.instantiate() as Turret
    tower.slot = index
    tower.configure(OPTIONS[kind], PADS[index])
    tower.fired.connect(fire.bind(tower))
    slots[index] = tower
    layer.add_child(tower)


func automate(wave: int, skills: Array[String], layer: Node2D, fire: Callable) -> void:
    if "bot" in skills and wave % 3 == 0:
        var index := slots.find(null)
        if index >= 0 and index < available_slots:
            var kind := 1 if "siege" in skills else (2 if "winter" in skills else 0)
            install(index, kind, layer, fire)
    if "factory" in skills:
        var lowest: Turret
        for tower in slots:
            if tower and tower.level < Turret.MAX_LEVEL and (not lowest or tower.level < lowest.level):
                lowest = tower
        if lowest:
            lowest.level += 1
