extends RefCounted

const Arena := preload("res://world/arena.gd")
const State := preload("res://run/run_state.gd")
var peak := 0
var overloads := 0
var history: Array[Dictionary] = []
var species: Array[String] = []
var achievements: Array[String] = []
var samples: Array[Vector3] = []
var ledger: Array[Dictionary] = []
var rates: Dictionary[String,float] = {}
var revenue := 0.0
var kills := 0.0
var prior_seconds := 0.0
var prior_scrap := 0
var prior_kills := 0


func record(enemy: Arena.Enemy) -> void:
    if not enemy.hatchling and not enemy.spec.title in species:
        species.append(enemy.spec.title)
    if enemy.spec.kind == Arena.Director.Spec.Kind.BOSS:
        unlock("Проверка пройдена")


func unlock(title: String) -> void:
    if not title in achievements:
        achievements.append(title)


func tick(state: State, arena: Arena, collected: Dictionary[String,int]) -> void:
    peak = maxi(peak,arena.enemies.size())
    if not samples.is_empty() and state.elapsed - samples.back().x < 1:
        return
    samples.append(Vector3(state.elapsed,state.earned,state.total_kills))
    ledger.append(collected.duplicate())
    if samples.size() > 61:
        samples.pop_front()
        ledger.pop_front()
    var start := samples[0]
    var factor := 60.0 / maxf(1, state.elapsed-start.x)
    revenue = (state.earned-start.y)*factor
    rates["scrap"] = revenue
    for id in collected:
        rates[id] = (collected[id]-ledger.front().get(id,0))*factor
    kills = (state.total_kills-start.z)*factor
    if state.total_kills >= 1000 and overloads == 0:
        unlock("Без пробоин")
    if arena.synergies.counts.min() > 0:
        unlock("Пять реакций")
    if state.total_kills + prior_kills >= 100:
        unlock("Сотня")
    if peak >= 40:
        unlock("Не протолкнуться")


func archive(state: State, cores: int, technology: String, blueprint: String) -> void:
    history.append({"seconds":state.elapsed,"scrap":state.earned,"kills":state.total_kills,"cores":cores,
        "technology":technology,"blueprint":blueprint})
    prior_seconds += state.elapsed
    prior_scrap += state.earned
    prior_kills += state.total_kills
    revenue = 0
    kills = 0
    samples.clear()
    ledger.clear()
    rates.clear()


func write(file: ConfigFile, arena: Arena) -> void:
    for key: String in ["peak","overloads","history","species","achievements","prior_seconds","prior_scrap","prior_kills"]:
        file.set_value("stats",key,get(key))
    file.set_value("stats","damage",arena.total_damage)
    file.set_value("stats","pads",arena.pad_damage)
    file.set_value("stats","reactions",arena.synergies.totals)
    file.set_value("stats","counts",arena.synergies.counts)


func read(file: ConfigFile, arena: Arena) -> void:
    for key: String in ["peak","overloads","prior_seconds","prior_scrap","prior_kills"]:
        set(key,file.get_value("stats",key,get(key)))
    for key: String in ["history","species","achievements"]:
        get(key).assign(file.get_value("stats",key,[]))
    arena.total_damage = file.get_value("stats","damage",0)
    arena.pad_damage.assign(file.get_value("stats","pads",arena.pad_damage))
    arena.synergies.totals.assign(file.get_value("stats","reactions",arena.synergies.totals))
    arena.synergies.counts.assign(file.get_value("stats","counts",arena.synergies.counts))


func import_classic(path: String) -> void:
    if not FileAccess.file_exists(path):
        return
    var file := ConfigFile.new()
    if file.load(path) != OK or file.get_value("profile","version",0) != 1:
        return
    var samples_v1: Variant = file.get_value("fauna","samples",0)
    if not samples_v1 is int or samples_v1 <= 0:
        return
    for i in Arena.Fauna.SPECIES.size():
        var title: String = Arena.Fauna.SPECIES[i].title
        if samples_v1 >= Arena.Fauna.UNLOCK[i] and not title in species:
            species.append(title)
    unlock("Ветеран первой экспедиции")
