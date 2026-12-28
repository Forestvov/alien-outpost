extends RefCounted

# A separate RNG keeps the selection UI independent of the spawn sequence.
const IDS := ["overdrive", "fuse", "frostbite", "capacitor", "lens", "ricochet",
    "smelter", "salvager", "repair", "shrapnel", "hunter", "repeater"]
const TITLES := ["Форсаж", "Подрыв", "Хрупкий лёд", "Сверхпроводник", "Дальномер", "Бумеранг",
    "Дожигатель", "Разборщик", "Латка", "Картечь", "Тяжёлый калибр", "Дублёр"]
const TEXT := [
    "Все установки стреляют на 25% чаще.",
    "Взрывы мортир и криозарядов охватывают на 50% больший радиус.",
    "Прямые попадания наносят ещё 2 урона замедленным целям.",
    "Катушка бьёт ещё две цели. Рельсотрон удваивает ширину луча.",
    "Радиус всех башен увеличен на 60. Работает и на новые постройки.",
    "Диски рикошетят ещё дважды и сильнее отбрасывают врагов.",
    "Горение наносит тройной урон. Урон от термошока не меняется.",
    "Каждое убийство приносит 2 дополнительных единицы лома.",
    "Починить 35 ед. корпуса сейчас и ещё 5 в начале каждой волны.",
    "Прямые попадания пулемёта и гарпуна ранят соседние цели.",
    "Прямой урон по боссам и увеличенным особям удвоен.",
    "Каждый третий выстрел башни может поразить вторую цель."
]
var owned: Array[String] = []
var choices: Array[int] = []
var pending := 0
var rng := RandomNumberGenerator.new()


func reset() -> void:
    owned.clear()
    choices.clear()
    pending = 0
    rng.randomize()


func award() -> void:
    pending = mini(IDS.size() - owned.size(), pending + 1)
    if choices.is_empty():
        _deal()


func _deal() -> void:
    choices.clear()
    var pool: Array[int] = []
    for i in IDS.size():
        if not IDS[i] in owned:
            pool.append(i)
    var universal: Array[int] = []
    for i in pool:
        if IDS[i] in ["overdrive", "lens", "salvager", "repair", "hunter", "repeater"]:
            universal.append(i)
    if not universal.is_empty():
        var first := universal[rng.randi_range(0, universal.size() - 1)]
        choices.append(first)
        pool.erase(first)
    while not pool.is_empty() and choices.size() < 3:
        choices.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))


func take(index: int) -> bool:
    if pending == 0 or not choices.has(index):
        return false
    owned.append(IDS[index])
    pending -= 1
    choices.clear()
    if pending > 0:
        _deal()
    return true
