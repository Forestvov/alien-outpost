extends RefCounted

const Growth := preload("res://expedition/growth.gd")
const Fauna := preload("res://progression/fauna.gd")
const Arena := preload("res://world/arena.gd")
const IDS := Growth.Book.SPECIES
const RARES := {
    "runner": preload("res://data/enemies/sprout.tres"),
    "shell": preload("res://data/enemies/geode.tres"),
    "spitter": preload("res://data/enemies/beacon.tres")
}
const RARE_CHANCE := 0.05
const INSTABILITY := 0.10
var rng := RandomNumberGenerator.new()
var opening := true
var generation := 0
var lure_id := ""
var hunt := false


func reset_lure() -> void:
    opening = true
    generation = 0
    lure_id = ""
    hunt = false


func cycle_lure(tree: Growth, step: int) -> void:
    var options: Array[String] = [""]
    for id: String in IDS:
        if tree.limit(id) > 0:
            options.append(id)
    lure_id = options[posmod(options.find(lure_id) + step,options.size())]


func lure_name(tree: Growth) -> String:
    return tr(tree.book.plans[lure_id].title) if lure_id else tr("По весам")


func cap(tree: Growth) -> int:
    return capacity(tree.active("limit"))


static func capacity(rank: int) -> int:
    return 48 + 18 * rank


static func group_size(rank: int) -> int:
    return 4 + 2 * rank


# A species rank adds traffic even in a single-species farm.
static func interval(tree: Growth, change: String = "", n: int = 0) -> float:
    var pace := n if change == "pace" else tree.active("pace")
    var group := group_size(n if change == "group" else tree.active("group"))
    var extra := 0
    for id: String in IDS:
        var active := n if change == id else tree.active(id)
        extra += maxi(0,active - int(id == "crawler"))
    return 60.0 * group / (group * (40 + 8 * pace) + 10 * extra)


static func extra_count(tree: Growth) -> int:
    var count := 0
    for id: String in IDS:
        count += tree.level(id+"_pack")
    return count


static func total_size(tree: Growth, change: String = "", n: int = 0) -> int:
    return group_size(n if change == "group" else tree.level("group")) + extra_count(tree)


static func share(id: String, tree: Growth, value: int) -> float:
    var total := 0.0
    var selected := 0.0
    for i in IDS.size():
        var amount := weight(i,tree,value if IDS[i] == id else -1)
        if IDS[i] == id:
            selected = amount
        total += amount
    var base := selected / total if total else float(id == "crawler")
    return (base * group_size(tree.level("group")) + tree.level(id+"_pack")) / total_size(tree)


static func health(base: int, bulk: int, vitality: int) -> int:
    return ceili(base * (1.0 + 0.5 * bulk)) + base * vitality


static func weight(i: int, tree: Growth, override_weight: int = -1) -> float:
    var active := tree.active(IDS[i]) if override_weight < 0 else override_weight
    return active * (1.0 if i == 0 else 1.0 + 0.3 * tree.level("rare"))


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


func spawn(arena: Arena, tree: Growth, count: int, target: String = "", captain: bool = false,
        horde: bool = false) -> void:
    var species := IDS.find(target) if tree.limit(target) > 0 else -1
    var chance := tree.active("instability") * INSTABILITY
    var extras: Array[int] = []
    if horde:
        for i in IDS.size():
            for n in tree.level(IDS[i]+"_pack"):
                extras.append(i)
    var planned := count + extras.size()
    var batch := mini(planned, maxi(0, cap(tree) - arena.enemies.size()))
    var angle := randf() * TAU
    for j in batch:
        # Sample without replacement so a nearly full field never favors catalog order.
        var i := species
        if not extras.is_empty():
            var pick := rng.randi_range(0,planned-j-1)
            if pick < extras.size():
                i = extras[pick]
                extras.remove_at(pick)
        if i < 0:
            i = sample(tree)
        var id: String = IDS[i]
        var spec: Fauna.Spec = Fauna.SPECIES[i]
        if RARES.has(id):
            var rare: Fauna.Spec = RARES[id]
            var odds := tree.active(rare.drop_table) * RARE_CHANCE
            if odds > 0 and rng.randf() < odds:
                spec = rare
        var unit := arena.spawn_enemy(1,spec)
        # Stagger the front and back of each pack. Leave the HUD corners clear.
        var direction := Vector2.from_angle(angle + TAU*j/batch + randf_range(-0.09,0.09))
        var radius := Vector2(493,284) * randf_range(0.94,1.08)
        unit.position = arena.reactor.position + direction * radius
        unit.speed *= 0.74
        var rank := tree.active("bulk")
        if chance > 0 and rng.randf() < chance:
            rank += 1
        if tree.prestige >= 3:
            generation += 1
            if generation >= (5 if tree.level("graft") else 8):
                generation = 0
                rank += 1 + tree.level("incubator")
        unit.mutate(rank, unit.extra_salvage)
        unit.vitality = tree.active(id+"_hp")
        unit.trophy = tree.level(id+"_pay")
        unit.max_hp = health(spec.health,rank,unit.vitality)
        unit.hp = unit.max_hp
        unit.size_factor *= 1.0 + 0.08 * unit.vitality + (0.18 if spec.rare else 0.0)
        # Keep the species draw sequence comparable when hunting is toggled.
        var elite := rng.randf() < tree.active("elite") * 0.04
        if captain and j == 0:
            unit.lure_captain = true
            unit.promote(Arena.Enemy.Elite.CAPTAIN)
        elif elite:
            unit.promote(Arena.Enemy.Elite.RUSH if rng.randf() < 0.5 else Arena.Enemy.Elite.PLATED)
