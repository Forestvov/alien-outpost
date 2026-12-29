extends RefCounted

# A separate RNG keeps the selection UI independent of the spawn sequence.
const IDS := ["overdrive", "fuse", "frostbite", "capacitor", "lens", "ricochet",
    "smelter", "salvager", "repair", "shrapnel", "hunter", "repeater",
    "bounce", "genes", "tax", "orbit", "budget", "market", "doom", "winterfall", "first", "borer", "ember", "grant_run", "honey", "magnet", "insurance", "crit", "repairbot", "exchange"]
const TITLES := ["Форсаж", "Подрыв", "Хрупкий лёд", "Сверхпроводник", "Дальномер", "Бумеранг",
    "Дожигатель", "Разборщик", "Латка", "Картечь", "Тяжёлый калибр", "Дублёр",
    "Запрещённая физика", "Плохая генетика", "Налог на смерть", "Орбитальная доставка", "Бюджетный реактор", "Чёрный рынок", "Конец света по подписке", "Вечная зима", "Встречный груз", "Бур", "Огневой контакт", "Чаевые", "Густой хладагент", "Маяк", "Второй пилот", "Красная кнопка", "Медпочта", "Обменный пункт"]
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
    "Каждый третий выстрел башни может поразить вторую цель.",
    "Снаряды корабля и пулемётов отскакивают от края поля, поражая ещё одну цель.",
    "Каждый восьмой взрослый враг возвращается на 12 с и стреляет за нас. До трёх союзников.",
    "Каждое десятое убийство приносит пятикратную награду за цель.",
    "Раз в 9 с спутник бьёт по скоплению врагов. Урон 14 в радиусе 105.",
    "Каждый потерянный процент корпуса ускоряет все орудия на 1%.",
    "Во вкладке М можно купить урон или дальность корабля за 12 ОЗ. Последнее ОЗ защищено.",
    "Каждую сотню убийств все враги получают 35 урона от взрыва.",
    "Замороженные цели при гибели охлаждают соседей в радиусе 135 на 4 с.",
    "Первое прямое попадание по цели с полным здоровьем наносит ещё 2 урона.",
    "Пока у цели есть броня, прямые попадания наносят ещё 3 урона.",
    "Прямые попадания по горящим врагам наносят ещё 2 урона.",
    "При установке и в начале каждой волны получай 15 лома.",
    "Криопушка удерживает холод на основной цели на 2 с дольше.",
    "Приманка перезаряжается за 10 с вместо 18 с.",
    "Один раз за забег восстанавливает 25 ОЗ при смертельном ударе.",
    "Критический залп каждого орудия происходит раз в четыре выстрела вместо шести.",
    "Каждое 15-е убийство восстанавливает 6 ОЗ.",
    "Сразу получи ещё три бесплатные смены предложений на этот забег."]

const LEVELS := ["Обычный", "Редкий", "Эпический", "Легендарный"]
const TINTS := [Color("e5e6f4"), Color("65caff"), Color("d695ff"), Color("ffd25d")]
const WEIGHTS := [55, 28, 13, 4]
const RARITY := [1, 0, 1, 1, 0, 0, 1, 0, 0, 1, 2, 2, 3, 3, 1, 3, 2, 2, 3, 2, 0, 1, 1, 0, 0, 0, 2, 2, 1, 0]
const HINTS := ["Все орудия", "Мортира • криопушка", "Холод • споры", "Катушка • рельсотрон", "Перекрытие зон огня", "Диски", "Огнемёт • напалм", "Экономика", "Корпус • риск", "Пулемёт • гарпун", "Боссы • мутации", "Все башни", "Корабль • пулемёт", "Плотный рой", "Экономика", "Плотный рой", "Риск • низкий запас ОЗ", "Корпус • ремонт", "Долгий забег", "Абсолютный ноль • катушка", "Дальний бой", "Панцирники • боссы", "Огнемёт • напалм", "Экономика", "Криопушка • термошок", "Приманка • R", "Корпус • аварийный запас", "Цепные взрывы", "Корпус • приманка", "Выбор модулей"]
const SPECIALIZED := ["fuse","frostbite","capacitor","lens","ricochet","smelter","shrapnel","repeater","winterfall","ember","honey"]
var owned: Array[String] = []
var choices: Array[int] = []
var awards: Array[bool] = []
var pending: int:
    get: return awards.size()
var rerolls := 2
var rng := RandomNumberGenerator.new()


func reset() -> void:
    owned.clear()
    choices.clear()
    awards.clear()
    rerolls = 2
    rng.randomize()


func award(boss: bool = false) -> void:
    if pending + owned.size() >= IDS.size():
        return
    awards.append(boss)
    if choices.is_empty():
        _deal()


func _pool() -> Array[int]:
    var pool: Array[int] = []
    for i in IDS.size():
        if not IDS[i] in owned:
            pool.append(i)
    return pool


func _draw(pool: Array[int], general: bool, premium: bool) -> int:
    var allowed: Array[int] = []
    var tiers: Array[int] = []
    var weight := 0
    for i in pool:
        if general and IDS[i] in SPECIALIZED:
            continue
        var tier: int = RARITY[i]
        if premium and tier < 2:
            continue
        allowed.append(i)
        if not tier in tiers:
            tiers.append(tier)
            weight += WEIGHTS[tier]
    if allowed.is_empty():
        if premium:
            return _draw(pool, false, general)
        return _draw(pool, false, false)
    var roll := rng.randi_range(1, weight)
    for tier in tiers:
        roll -= WEIGHTS[tier]
        if roll <= 0:
            var valid: Array[int] = []
            for i in allowed:
                if RARITY[i] == tier:
                    valid.append(i)
            return valid[rng.randi_range(0, valid.size() - 1)]
    return allowed[0]


func _deal() -> void:
    choices.clear()
    var pool := _pool()
    while not pool.is_empty() and choices.size() < 3:
        var first := choices.is_empty()
        var id := _draw(pool, first, first and awards[0])
        choices.append(id)
        pool.erase(id)


func reroll() -> bool:
    if pending == 0 or rerolls <= 0 or IDS.size() - owned.size() <= 3:
        return false
    var old := choices.duplicate()
    _deal()
    # Guarantee at least one new option even when only four remain.
    if old.all(func(i: int) -> bool: return i in choices):
        var pool := _pool()
        for i in choices:
            pool.erase(i)
        choices[2] = _draw(pool, false, false)
    rerolls -= 1
    return true


func take(index: int) -> bool:
    if pending == 0 or not choices.has(index):
        return false
    owned.append(IDS[index])
    if IDS[index] == "exchange":
        rerolls += 3
    awards.pop_front()
    choices.clear()
    if pending > 0:
        _deal()
    return true
