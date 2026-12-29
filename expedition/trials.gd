extends RefCounted

const Data := preload("res://data/expedition/assaults.gd")
const Arena := preload("res://world/arena.gd")
const Growth := preload("res://expedition/growth.gd")
enum Mode { FARM, COUNTDOWN, ASSAULT }
var mode := Mode.FARM
var cleared := 0
var remaining := 0
var clock := 0.0


func count(rank: int) -> int:
    return Data.COUNT[cleared] + 8 * rank


func prize(rank: int) -> int:
    return Data.REWARD[cleared] + rank * 50


func preview(tree: Growth) -> String:
    var names := PackedStringArray()
    for i: int in Data.ROSTERS[cleared]:
        var title: String = Arena.Fauna.SPECIES[i].title
        if not title in names:
            names.append(tr(title))
    var boss := tr("Нет")
    if cleared == 2:
        boss = tr(Arena.Director.chief(Data.BOSS_WAVES[tree.prestige]).title)
        boss += "  •  %d ОЗ" % Data.BOSS_HP[tree.prestige]
    var opens := PackedStringArray()
    for plan: Growth.Book.Plan in tree.book.plans.values():
        if plan.wave == cleared + 1 and plan.prestige <= tree.prestige:
            opens.append(tr(plan.title))
    if cleared == 2:
        opens.append(tr("Свободный режим") if tree.prestige == 5 else tr("Престиж"))
    return tr("Целей в отряде  •  %d     /     %s\n\n%s\nБосс  •  %s\n\nНаграда  •  %d лома и выбор модуля\nДоступ после победы  •  %s\n\nПоражение вернёт тебя на фарм. Все покупки сохранятся.") % [
        count(tree.prestige), ", ".join(names), tr(Data.NOTES[cleared]), boss, prize(tree.prestige), ", ".join(opens)]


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
