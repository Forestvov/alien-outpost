extends RefCounted

const Materials := preload("res://data/expedition/materials.gd")
const Data := preload("res://data/expedition/assaults.gd")
const Population := preload("res://expedition/population.gd")
const Arena := preload("res://world/arena.gd")
const Growth := preload("res://expedition/growth.gd")
enum Mode { FARM, COUNTDOWN, ASSAULT }
var mode := Mode.FARM
var cleared := 0
var remaining := 0
var clock := 0.0


func count(rank: int) -> int:
    return Data.COUNT[cleared] + 8 * rank


func prize(rank: int, skills: Array[String] = []) -> int:
    return Data.REWARD[cleared] + rank * 50 + (15 if "grant_run" in skills else 0)


func roster(tree: Growth) -> String:
    var names := PackedStringArray()
    var unknown := false
    for i: int in Data.ROSTERS[cleared]:
        if i and not tree.discovered.has(Population.IDS[i]):
            unknown = true
            continue
        var title := tr(Arena.Fauna.SPECIES[i].title)
        if not title in names:
            names.append(title)
    if unknown:
        names.append(tr("неизученные виды"))
    return ", ".join(names)


func warning(tree: Growth) -> String:
    var info := tr(Data.NOTES[cleared])
    if cleared == 2:
        var boss := Arena.Director.chief(Data.BOSS_WAVES[tree.prestige])
        info = tr("%s   •   %d ОЗ") % [tr(boss.title),Data.BOSS_HP[tree.prestige]] + "\n" + info
    return info


func discovery(tree: Growth) -> String:
    if cleared == 2:
        return tr("Свободный режим без новых сбросов") if tree.prestige == 5 else tr("Добровольный престиж и выбор наследия [W]")
    # Show the closest visible step of the material chain, never a hidden descendant.
    var target := "shell" if cleared == 0 else "spitter"
    var visible := target
    while not tree.discovered.has(visible):
        visible = Growth.Routes.parent(visible)
    var plan := tree.book.plans[visible]
    if visible != target:
        return tr("Путь к новому виду   •   изучи «%s» [T]") % tr(plan.title)
    var lock := tree.lock(plan,cleared+1)
    if lock:
        return tr("Новый вид   •   %s [T]   /   %s") % [tr(plan.title),lock]
    return tr("%s [T]   •   %s") % [tr(plan.title), Materials.format_cost(plan.cost(0))]


func start(rank: int) -> bool:
    if mode != Mode.FARM or cleared >= 3:
        return false
    mode = Mode.COUNTDOWN
    clock = 3.0
    remaining = count(rank)
    return true


func advance(delta: float, arena: Arena, rank: int) -> void:
    if mode == Mode.FARM or remaining <= 0:
        return
    clock -= delta
    while clock <= 0 and remaining > 0:
        mode = Mode.ASSAULT
        clock += Data.INTERVAL[cleared]
        var index := count(rank) - remaining
        remaining -= 1
        if cleared == 2 and index == 0:
            var wave: int = Data.BOSS_WAVES[rank]
            var boss := arena.spawn_enemy(wave, Arena.Director.chief(wave))
            boss.hp = Data.BOSS_HP[rank]
            boss.max_hp = boss.hp
            continue
        var roster: Array = Data.ROSTERS[cleared]
        var spec: Arena.Director.Spec = Arena.Fauna.SPECIES[roster[index % roster.size()]]
        var unit := arena.spawn_enemy(1 + cleared, spec)
        unit.hp += roundi(Data.HEALTH[cleared] * (1 + 0.45 * rank))
        unit.max_hp = unit.hp
        unit.speed *= 1.15 + rank * 0.04
        if cleared == 1 and index == 0:
            unit.promote(Arena.Enemy.Elite.CAPTAIN)
        elif cleared > 0 and index % 6 == 5:
            unit.promote(Arena.Enemy.Elite.PLATED if index % 12 == 5 else Arena.Enemy.Elite.RUSH)


func finish(won: bool) -> void:
    if won and mode == Mode.ASSAULT and remaining == 0:
        cleared += 1
    mode = Mode.FARM
    remaining = 0
    clock = 0
