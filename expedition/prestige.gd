extends RefCounted

const Materials := preload("res://data/expedition/materials.gd")
const Growth := preload("res://expedition/growth.gd")
const Trials := preload("res://expedition/trials.gd")
const MAX_RANK := 5
const FEATURES := [
    "Начальная колония",
    "Переработка • каждый добытый материал даёт ещё 1 лом",
    "Вооружение • старт с дуплетом и дополнительным модулем",
    "Мутации • первый ранг гигантизма открыт бесплатно",
    "Автоматика • бесплатный боевой дрон",
    "Абсолютная оборона • встроенный регенерирующий барьер"
]


func ready(tree: Growth, trials: Trials) -> bool:
    return tree.prestige < MAX_RANK and trials.cleared == 3 and trials.mode == Trials.Mode.FARM


func payout(tree: Growth) -> int:
    return Materials.CORE_BASE + tree.prestige + tree.level(Materials.TYPES.core.extract)


func preview(tree: Growth) -> String:
    return tr("Квантовые ядра  +%d     •     Откроется постоянное дерево [K]\n\n%s\nПредыдущие бонусы продолжают действовать. Противники волн усилятся.\n\nСброс  •  лом, материалы, обычные технологии, состав стаи, модули, установки и три испытания.\n\nОстанутся  •  ядра, постоянные технологии, журнал видов, достижения, история циклов и статистика.") % [
        payout(tree), tr(FEATURES[tree.prestige + 1])]


func advance(tree: Growth, trials: Trials, wallet: Growth.Wallet) -> bool:
    if not ready(tree, trials):
        return false
    var award := payout(tree)
    for id: String in wallet.balances.keys():
        if not Materials.TYPES[id].permanent:
            wallet.balances.erase(id)
    wallet.deposit("core", award)
    for id: String in tree.levels.keys():
        if tree.book.plans[id].branch != 5:
            tree.levels.erase(id)
    tree.settings.clear()
    tree.prestige += 1
    if tree.prestige >= 2:
        tree.levels["fork"] = 1
    if tree.prestige >= 3:
        tree.levels["bulk"] = 1
        tree.settings["bulk"] = 0
    trials.cleared = 0
    return true
