extends RefCounted

const Materials := preload("res://data/expedition/materials.gd")
const Growth := preload("res://expedition/growth.gd")
const Trials := preload("res://expedition/trials.gd")
const Systems := preload("res://expedition/systems.gd")
const State := preload("res://run/run_state.gd")
const MAX_RANK := 5
# Each candidate is useful at rank I without another ordinary purchase.
const TECHNOLOGIES := ["plating","salvage","runner","cannon","scope","pace","drive","slots","pulse","shield"]
const FEATURES := [
    "Начальная колония",
    "I   Обмен лома [K] и переработка материалов",
    "II   Модификаторы [K], дуплет и стартовый модуль",
    "III   Генная вспышка орды и гигантизм I",
    "IV   Автосборка [K] и бесплатный дрон",
    "V   Гибридные турели [K] и регенерация барьера"
]


class Transfer:
    var rank: int
    var award: int
    var cores: int
    var technology: String
    var blueprint: String
    var levels: Dictionary[String,int] = {}

    func scrap() -> int:
        return 60 * levels.get("cargo_hold",0)

    func damage() -> int:
        return 1 + levels.get("reactor_gun",0) + levels.get("cannon",0)

    func reach() -> float:
        return State.START_RANGE + 35.0 * levels.get("scope",0)

    func hull() -> int:
        return Systems.hull_capacity(levels.get("plating",0))

    func sites() -> int:
        return Systems.site_count(levels.get("slots",0),levels.get("dock",0))


func ready(tree: Growth, trials: Trials) -> bool:
    return tree.prestige < MAX_RANK and trials.cleared == 3 and trials.mode == Trials.Mode.FARM


func payout(tree: Growth) -> int:
    return Materials.CORE_BASE + tree.prestige + tree.level(Materials.TYPES.core.extract)


func choices(tree: Growth, weapons: bool) -> Array[String]:
    var options: Array[String] = []
    for id: String in (Systems.TOWERS if weapons else TECHNOLOGIES):
        if not id or not tree.level(id):
            continue
        if id == "shield" and tree.prestige + 1 == MAX_RANK:
            continue
        options.append(id)
    return options


func preview(tree: Growth, wallet: Growth.Wallet, technology: String, blueprint: String) -> Transfer:
    if tree.prestige >= MAX_RANK:
        return null
    if technology and not technology in choices(tree,false):
        return null
    if blueprint and not blueprint in choices(tree,true):
        return null
    var result := Transfer.new()
    result.rank = tree.prestige + 1
    result.award = payout(tree)
    result.cores = wallet.amount("core") + result.award
    result.technology = technology
    result.blueprint = blueprint
    for id in tree.levels:
        if tree.book.plans[id].branch == 5:
            result.levels[id] = tree.level(id)
    for id: String in [technology,blueprint]:
        if id:
            result.levels[id] = 1
    if result.rank >= 2:
        result.levels["fork"] = 1
    if result.rank >= 3:
        result.levels["bulk"] = 1
    return result


func advance(tree: Growth, trials: Trials, wallet: Growth.Wallet, selection: Transfer) -> bool:
    if not selection or not ready(tree,trials):
        return false
    var next := preview(tree,wallet,selection.technology,selection.blueprint)
    if not next or next.rank != selection.rank or next.levels != selection.levels:
        return false
    if next.cores != selection.cores or next.award != selection.award:
        return false
    for id: String in wallet.balances.keys():
        if not Materials.TYPES[id].permanent:
            wallet.balances.erase(id)
    wallet.deposit("core",next.award)
    tree.levels.assign(next.levels)
    tree.prestige = next.rank
    tree.reveal()
    trials.cleared = 0
    return true
