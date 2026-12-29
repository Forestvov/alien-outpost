extends RefCounted

const Materials := preload("res://data/expedition/materials.gd")
const Growth := preload("res://expedition/growth.gd")
const Sites := preload("res://run/defenses.gd")
const Modules := preload("res://run/modules.gd")


static func _integer(value: Variant, low: int = 0, high: int = 9007199254740991) -> bool:
    return value is int and value >= low and value <= high


static func _amount(value: Variant) -> bool:
    return (value is float or value is int) and is_finite(value) and value >= 0


static func valid(file: ConfigFile) -> bool:
    var tree := Growth.new()
    var rank: Variant = file.get_value("growth","prestige",-1)
    var cleared: Variant = file.get_value("run","cleared",-1)
    if not _integer(rank,0,5) or not _integer(cleared,0,3):
        return false
    tree.prestige = rank
    var levels: Variant = file.get_value("growth","levels",null)
    var settings: Variant = file.get_value("growth","settings",null)
    var wallet: Variant = file.get_value("growth","balances",null)
    if not levels is Dictionary or not settings is Dictionary or not wallet is Dictionary or not "scrap" in wallet:
        return false
    for id in levels:
        if not id is String or not tree.book.plans.has(id) or not _integer(levels[id],1,tree.book.plans[id].cap):
            return false
        tree.levels[id] = levels[id]
    for id in settings:
        if not id is String or not tree.book.plans.has(id) or not _integer(settings[id],0,tree.limit(id)):
            return false
    for id in wallet:
        if not id is String or not Materials.TYPES.has(id) or not _integer(wallet[id]):
            return false
        var gate: String = Materials.TYPES[id].unlock
        if gate == "prestige" and rank == 0:
            return false
        if gate != "prestige" and gate != "" and not tree.level(gate):
            return false
    if not _integer(file.get_value("run","hp",0),1,100+tree.level("plating")*20):
        return false
    for key: String in ["total_kills","earned","turret_damage"]:
        if not _integer(file.get_value("run",key,-1)):
            return false
    for key: String in ["elapsed","turret_range","pulse_time","lure"]:
        if not _amount(file.get_value("run",key,-1)):
            return false
    for key: String in ["repair","shield"]:
        if not _amount(file.get_value("run",key,0.0)):
            return false
    for key: String in ["spare","insurance","barrier"]:
        if not file.get_value("run",key,null) is bool:
            return false
    return _sites(file) and _draft(file) and _stats(file,rank)


static func _sites(file: ConfigFile) -> bool:
    if not file.get_value("sites","free",null) is bool:
        return false
    for i in Sites.PADS.size():
        var row: Variant = file.get_value("sites",str(i),null)
        if not row is Array:
            return false
        if row.is_empty():
            continue
        if row.size() != 4 or not _integer(row[0],0,Sites.OPTIONS.size()-1):
            return false
        if not _integer(row[1],1,3) or not _integer(row[2],0,2) or not _integer(row[3]):
            return false
        if row[3] and (row[1] != 3 or not row[3] in Sites.Turret.Evolution.PAIRS[row[0]]):
            return false
    return true


static func _draft(file: ConfigFile) -> bool:
    var owned: Variant = file.get_value("draft","owned",null)
    var choices: Variant = file.get_value("draft","choices",null)
    var awards: Variant = file.get_value("draft","awards",null)
    if not owned is Array or not choices is Array or not awards is Array:
        return false
    if owned.size()+awards.size() > Modules.IDS.size() or awards.is_empty() != choices.is_empty() or choices.size() > 3:
        return false
    for id in owned:
        if not id is String or not id in Modules.IDS or owned.count(id) != 1:
            return false
    for index in choices:
        if not _integer(index,0,Modules.IDS.size()-1) or Modules.IDS[index] in owned or choices.count(index) != 1:
            return false
    for value in awards:
        if not value is bool:
            return false
    return _integer(file.get_value("draft","rerolls",-1),0,5)


static func _stats(file: ConfigFile, rank: int) -> bool:
    for key: String in ["peak","overloads","prior_scrap","prior_kills","damage"]:
        if not _integer(file.get_value("stats",key,-1)):
            return false
    if not _amount(file.get_value("stats","prior_seconds",-1)):
        return false
    for key: String in ["pads","reactions","counts"]:
        var row: Variant = file.get_value("stats",key,null)
        if not row is Array or row.size() != (Sites.PADS.size() if key == "pads" else 5):
            return false
        for number in row:
            if not _integer(number):
                return false
    for key: String in ["species","achievements"]:
        var titles: Variant = file.get_value("stats",key,null)
        if not titles is Array:
            return false
        for title in titles:
            if not title is String:
                return false
    var history: Variant = file.get_value("stats","history",null)
    if not history is Array or history.size() != rank:
        return false
    for entry in history:
        if not entry is Dictionary or not _amount(entry.get("seconds")):
            return false
        for key: String in ["scrap","kills","cores"]:
            if not _integer(entry.get(key)):
                return false
    return true
