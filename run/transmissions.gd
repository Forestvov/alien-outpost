extends RefCounted

const State := preload("res://run/run_state.gd")
const Ship := preload("res://world/reactor.gd")
const Modules := preload("res://run/modules.gd")
enum Event { REDSHIFT, GRAVITY, STATIC, ORE, PARTS, CONTRABAND, HITCHHIKERS }
const TITLES := ["Красное смещение", "Тяжёлый воздух", "Грозовой фронт", "Живая руда",
    "Разбор на месте", "Посылка без адреса", "Пассажиры с багажом"]
const LINES := [
    "Ускоритель времени протекает. Курьеры уже опоздали на вчера.",
    "Местная гравитация удвоилась. Даже мысли теперь идут пешком.",
    "Спутник перепутал громоотвод с адресом доставки.",
    "Геологи уверяют, что руда почти не кусается.",
    "Покупатель готов сам открутить обшивку. Прямо в полёте.",
    "Наклейку «не вскрывать» заклеили второй такой же.",
    "Медики согласны подвезти аптечку. За ними кое-кто бежит."
]
const BENEFITS := ["Все орудия стреляют на 40% чаще.", "Враги движутся на 40% медленнее.",
    "Раз в 6 с разряд наносит всем врагам 9 урона.", "За каждую новую цель получишь ещё 4 лома.",
    "Получи 65 лома сразу.", "Дополнительный выбор модуля во вкладке M.", "Восстанови до 35 ОЗ корпуса."]
const COSTS := ["Враги движутся на 25% быстрее.", "Все орудия стреляют на 20% реже.",
    "Каждый разряд бьёт и по кораблю на 3 ОЗ.", "У новых целей 3 дополнительные единицы брони.",
    "Отдай 16 ОЗ корпуса. Нужно хотя бы 17 ОЗ.", "Заплати 45 лома за растаможку.", "10 незваных гостей атакуют сразу."]
const LABELS := ["Разгон", "Тяжесть", "Гроза", "Руда"]
var rng := RandomNumberGenerator.new()
var bag: Array[int] = []
var current := -1
var active := -1
var timer := 0.0
var previous := -1


func reset() -> void:
    rng.randomize()
    bag.clear()
    previous = -1
    begin(1)


func begin(wave: int) -> void:
    current = -1
    active = -1
    timer = 0.0
    if wave % 2:
        return
    if bag.is_empty():
        for i in TITLES.size():
            bag.append(i)
    var index := rng.randi_range(0, bag.size() - 1)
    if bag[index] == previous:
        index = (index + 1) % bag.size()
    current = bag.pop_at(index)
    previous = current


func eligible(state: State, ship: Ship, draft: Modules) -> bool:
    if current < 0 or state.game_over or ship.hp <= 0:
        return false
    match current:
        Event.PARTS:
            return ship.hp > 16
        Event.CONTRABAND:
            return state.credits >= 45 and draft.pending + draft.owned.size() < Modules.IDS.size()
    return true


func choose(accept: bool, state: State, ship: Ship, draft: Modules) -> bool:
    if current < 0 or state.game_over or ship.hp <= 0 or (accept and not eligible(state, ship, draft)):
        return false
    var choice := current
    current = -1
    if not accept:
        state.earn(5)
    elif choice == Event.PARTS:
        ship.pay(16)
        state.earn(65)
    elif choice == Event.CONTRABAND:
        state.credits -= 45
        draft.award()
    elif choice == Event.HITCHHIKERS:
        ship.repair(35)
    else:
        active = choice
        timer = 6.0
    state.changed.emit()
    return true


func movement() -> float:
    return 1.25 if active == Event.REDSHIFT else (0.6 if active == Event.GRAVITY else 1.0)


func rate() -> float:
    return 1.4 if active == Event.REDSHIFT else (0.8 if active == Event.GRAVITY else 1.0)


func discharge(delta: float) -> bool:
    if active != Event.STATIC:
        return false
    timer -= delta
    if timer > 0:
        return false
    timer += 6.0
    return true
