extends RefCounted

# Every branch has a foundation, two switchable programs and a capstone.
const BRANCHES := ["Вооружение", "Защита корабля", "Экономика", "Способности", "Автоматизация", "Ксенотехнологии"]
const IDS := [
    "fork", "blast", "hunt", "salvo",
    "patch", "shield", "mirror", "revive",
    "grant", "trade", "bounty", "cargo",
    "pulse", "icewave", "nova", "charge",
    "bot", "siege", "winter", "factory",
    "leech", "venom", "spores", "symbiosis"
]
const NAMES := [
    "Раздвоитель", "Осколки", "Добивание", "Перекрёстный огонь",
    "Ремкомплект", "Купол", "Отдача", "Запасной корпус",
    "Снабжение", "Скидка", "Премия", "Чёрный ящик",
    "Импульс • Q", "Мороз", "Вспышка", "Перезарядка",
    "Дрон-монтажник", "Обстрел", "Стужа", "Автосервис",
    "Биосинтез", "Токсин", "Споры", "Симбиоз"
]
const DETAILS := [
    "Каждый четвёртый выстрел корабля поражает ещё одну цель в радиусе.",
    "Орудие корабля наносит 1 ед. урона соседям цели в радиусе 65.",
    "Орудие корабля наносит двойной урон целям с третью здоровья или меньше.",
    "Второй ствол корабля срабатывает на каждом втором выстреле.",
    "В начале каждой новой волны корабль восстанавливает 8 ед. корпуса.",
    "Первый удар в каждой волне поглощает силовое поле.",
    "Существо получает 3 ед. урона при каждой атаке корабля.",
    "Раз за забег смертельный удар оставляет 30 ед. корпуса.",
    "В начале новой волны прибывает контейнер с 10 ед. лома.",
    "Цена каждой платной постройки снижена на 10 ед. лома.",
    "Каждая пятая цель приносит ещё 5 ед. лома.",
    "После поражения сохрани 20% лома для следующего забега, максимум 40.",
    "Нажми Q, чтобы нанести 3 ед. урона всем врагам в радиусе 235. Зарядка — 24 с.",
    "Импульс дополнительно замедляет уцелевших врагов на 5 с.",
    "Импульс охватывает всю карту.",
    "Каждое убийство сокращает ожидание следующего импульса на 1 с.",
    "Каждую третью волну дрон ставит пулемёт на свободную площадку.",
    "Дрон вместо пулемёта устанавливает мортиру.",
    "Дрон вместо пулемёта устанавливает криопушку.",
    "При каждой смене волны дрон бесплатно улучшает одну из самых слабых башен.",
    "Каждое десятое уничтоженное существо восстанавливает 5 ед. корпуса.",
    "Замедленные цели получают ещё 1 ед. урона от попаданий.",
    "Погибая, существо замедляет соседей в радиусе 100 на 2 с.",
    "После убийства босса восстанови 30 ед. корпуса и получи ещё 2 очка исследований."
]
const COSTS := [1, 2, 2, 4]
const VERSION := 1
const Fauna := preload("res://progression/fauna.gd")
var fauna := Fauna.new()

var path := "user://research_v1.cfg"
var best_wave := 0
var best_kills := 0
var best_damage := 0
var points := 0
var carry := 0
var known: Array[String] = []
var selected: Array[String] = []
var writable := true


func load_profile() -> void:
    if path.is_empty() or not FileAccess.file_exists(path):
        return
    var file := ConfigFile.new()
    if file.load(path) != OK or file.get_value("profile", "version", 0) != VERSION:
        writable = false
        return
    var saved = file.get_value("profile", "known", [])
    var modes = file.get_value("profile", "selected", [])
    var funds = file.get_value("profile", "points", 0)
    var reserve = file.get_value("profile", "carry", 0)
    if not (saved is Array and modes is Array and funds is int and reserve is int):
        writable = false
        return
    fauna.read(file)
    best_wave = _record(file, "wave")
    best_kills = _record(file, "kills")
    best_damage = _record(file, "damage")
    points = maxi(0, funds)
    carry = clampi(reserve, 0, 40)
    for id in IDS:
        if id in saved and available(id):
            known.append(id)
            if is_mode(id) and (id in modes or not sibling(id) in selected):
                selected.erase(sibling(id))
                selected.append(id)


func _record(file: ConfigFile, key: String) -> int:
    var number: Variant = file.get_value("records", key, 0)
    return maxi(number, 0) if number is int else 0


func save_profile() -> bool:
    if path.is_empty():
        return true
    if not writable:
        return false
    var file := ConfigFile.new()
    fauna.write(file)
    file.set_value("records", "wave", best_wave)
    file.set_value("records", "kills", best_kills)
    file.set_value("records", "damage", best_damage)
    file.set_value("profile", "version", VERSION)
    file.set_value("profile", "points", points)
    file.set_value("profile", "carry", carry)
    file.set_value("profile", "known", known)
    file.set_value("profile", "selected", selected)
    var temp := path + ".tmp"
    return file.save(temp) == OK and DirAccess.rename_absolute(temp, path) == OK


func is_mode(id: String) -> bool:
    return IDS.find(id) % 4 in [1, 2]


func sibling(id: String) -> String:
    var i := IDS.find(id)
    return IDS[i + 1 if i % 4 == 1 else i - 1]


func available(id: String) -> bool:
    var i := IDS.find(id)
    if i < 0:
        return false
    var start := i - i % 4
    if i % 4 == 3:
        return IDS[start + 1] in known or IDS[start + 2] in known
    return i == start or IDS[start] in known


func active(id: String) -> bool:
    return id in known and (not is_mode(id) or id in selected)


func buy(id: String) -> bool:
    if not available(id) or active(id) or not writable:
        return false
    var cost: int = 0 if id in known else COSTS[IDS.find(id) % 4]
    if points < cost:
        return false
    var previous := selected.duplicate()
    var learned := not id in known
    points -= cost
    if learned:
        known.append(id)
    if is_mode(id):
        selected.erase(sibling(id))
        selected.append(id)
    if save_profile():
        return true
    selected.assign(previous)
    if learned:
        known.erase(id)
    points += cost
    writable = false
    return false


func build() -> Array[String]:
    var result: Array[String] = []
    for id in known:
        if active(id):
            result.append(id)
    return result
