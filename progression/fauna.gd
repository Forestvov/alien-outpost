extends RefCounted

const Spec := preload("res://data/enemies/spec.gd")
# Core species always follow the wave director. Optional species arrive as extra contacts.
const SPECIES := [
    preload("res://data/enemies/crawler.tres"),
    preload("res://data/enemies/runner.tres"),
    preload("res://data/enemies/shell.tres"),
    preload("res://data/enemies/medic.tres"),
    preload("res://data/enemies/brood.tres"),
    preload("res://data/enemies/spitter.tres"),
    preload("res://data/enemies/blink.tres")
]
const UNLOCK := [0, 0, 0, 4, 12, 24, 45]
const TRAITS := [
    "Идёт прямо к корпусу", "Ускоряется каждые 3 секунды", "Панцирь поглощает 2 урона",
    "Лечит соседей каждые 3 с", "Оставляет двух детёнышей",
    "Бьёт с дистанции 155", "Прыгает на 54 ближе к цели"
]
const MAX_RANK := 3
var samples := 0
var density := 0
var ranks: Array[int] = [0, 0, 0, -1, -1, -1, -1]


func read(file: ConfigFile) -> void:
    var count: Variant = file.get_value("fauna", "samples", 0)
    var setting: Variant = file.get_value("fauna", "density", 0)
    samples = maxi(0, count) if count is int else 0
    density = clampi(setting, 0, 2) if setting is int else 0
    for i in ranks.size():
        var rank: Variant = file.get_value("fauna", str(SPECIES[i].kind), ranks[i])
        if rank is int:
            ranks[i] = clampi(rank, minimum(i), limit(i))


func write(file: ConfigFile) -> void:
    file.set_value("fauna", "samples", samples)
    file.set_value("fauna", "density", density)
    for i in ranks.size():
        file.set_value("fauna", str(SPECIES[i].kind), ranks[i])


func minimum(index: int) -> int:
    return 0 if index < 3 else -1


func threshold(index: int, rank: int) -> int:
    return UNLOCK[index] + [0, 6, 18, 36][rank]


func limit(index: int) -> int:
    for rank in range(MAX_RANK, -1, -1):
        if samples >= threshold(index, rank):
            return rank
    return -1


func adjust(index: int, step: int) -> bool:
    if index < 0 or index >= ranks.size() or absi(step) != 1:
        return false
    var rank := ranks[index] + step
    if rank < minimum(index) or rank > limit(index):
        return false
    ranks[index] = rank
    return true


func gain() -> String:
    samples += 1
    for i in range(3, SPECIES.size()):
        if samples == UNLOCK[i]:
            return SPECIES[i].title
    return ""


func optional(contact: int) -> Spec:
    var choices: Array[int] = []
    for i in range(3, SPECIES.size()):
        if ranks[i] >= 0:
            choices.append(i)
    if choices.is_empty():
        return null
    return SPECIES[choices[contact % choices.size()]]


func bonus(index: int) -> int:
    return (3 if index >= 3 else 0) + maxi(0, ranks[index]) * 3
