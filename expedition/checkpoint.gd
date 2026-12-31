extends RefCounted

const VERSION := 2
const Sites := preload("res://run/defenses.gd")
const State := preload("res://run/run_state.gd")
const Modules := preload("res://run/modules.gd")
const DEFAULT := "user://expedition_v2.cfg"
const Validation := preload("res://expedition/validation.gd")
var path := DEFAULT
var writable := true
var data := ConfigFile.new()


func read() -> bool:
    if path.is_empty() or not FileAccess.file_exists(path):
        return false
    writable = data.load(path) == OK and data.get_value("save", "version", 0) == VERSION
    writable = writable and Validation.valid(data)
    return writable


func store() -> bool:
    if path.is_empty():
        return true
    if not writable:
        return false
    data.set_value("save", "version", VERSION)
    var temp := path + ".tmp"
    return data.save(temp) == OK and DirAccess.rename_absolute(temp, path) == OK


func capture(state: State, sites: Sites, modules: Modules) -> void:
    for key: String in ["elapsed", "earned", "total_kills", "turret_damage", "turret_range", "pulse_time"]:
        data.set_value("run", key, state.get(key))
    for key: String in ["owned", "awards", "choices", "rerolls"]:
        data.set_value("draft", key, modules.get(key))
    data.set_value("sites", "free", sites.free_build)
    data.set_value("sites", "free_upgrade", sites.free_upgrade)
    for i in sites.slots.size():
        var tower := sites.slots[i]
        var row: Array[int] = []
        if tower:
            row.assign([tower.spec.kind, tower.level, tower.calibration, tower.form])
        data.set_value("sites", str(i), row)


func restore(state: State, sites: Sites, modules: Modules, arena: Node2D, fire: Callable) -> void:
    for key: String in ["elapsed", "earned", "total_kills", "turret_damage", "turret_range", "pulse_time"]:
        state.set(key, data.get_value("run", key, state.get(key)))
    for key: String in ["owned", "awards", "choices"]:
        modules.get(key).assign(data.get_value("draft", key, []))
    modules.rerolls = data.get_value("draft", "rerolls", 2)
    sites.free_build = data.get_value("sites", "free", true)
    sites.free_upgrade = data.get_value("sites","free_upgrade",data.get_value("run","cleared",0) >= 2)
    for i in sites.slots.size():
        var row: Array = data.get_value("sites", str(i), [])
        if row.size() != 4:
            continue
        sites.install(i, row[0], arena, fire)
        var tower := sites.slots[i]
        tower.level = row[1]
        tower.calibration = row[2]
        tower.form = row[3]
