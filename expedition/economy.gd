extends RefCounted

const Materials := preload("res://data/expedition/materials.gd")
const Growth := preload("res://expedition/growth.gd")
const Enemy := preload("res://combat/enemy.gd")
var rng := RandomNumberGenerator.new()
var streak := 0
var last := -10.0


func available(tree: Growth, id: String) -> bool:
    var gate: String = Materials.TYPES[id].unlock
    return gate.is_empty() or (tree.prestige > 0 if gate == "prestige" else tree.level(gate) > 0)


func reveal(tree: Growth, wallet: Growth.Wallet) -> void:
    for key: String in Materials.TYPES:
        if available(tree, key) and not wallet.balances.has(key):
            wallet.balances[key] = 0


func source(enemy: Enemy) -> String:
    if enemy.hatchling:
        return "young"
    return enemy.spec.drop_table


func harvest(enemy: Enemy, tree: Growth, wallet: Growth.Wallet, time: float, distance: float) -> int:
    return roll(source(enemy),tree,wallet,time,distance,enemy.elite,enemy.rank,enemy.spec.kind == Enemy.Spec.Kind.BOSS)


func rand_missing(chance: float) -> bool:
    var draw := rng.randf()
    return chance <= 0 or (chance < 1 and draw >= chance)


func roll(name: String, tree: Growth, wallet: Growth.Wallet, time: float, distance: float,
        elite: Enemy.Elite = Enemy.Elite.NONE, rank: int = 0, boss: bool = false) -> int:
    var table: Dictionary = Materials.DROPS.get(name, {})
    var double := 2 if rng.randf() < tree.level("double") * Materials.DOUBLE_CHANCE else 1
    var scrap := 0
    var units := 0
    for key: String in table:
        if not available(tree, key) or rand_missing(table[key][1]):
            continue
        var amount: int = table[key][0] + tree.level(Materials.TYPES[key].extract)
        if key == "scrap":
            scrap += amount
        else:
            if rng.randf() < tree.level("bonus") * Materials.BONUS_CHANCE:
                amount += 1
            amount += tree.level("collector_core")
            units += amount
            wallet.deposit(key, amount * double)
    streak = streak + 1 if time - last <= Materials.STREAK_SECONDS else 1
    last = time
    if streak % Materials.STREAK_EVERY == 0:
        scrap += Materials.STREAK_BONUS * tree.level("chainpay")
    var magnet := tree.level("magnetism")
    if tree.level("collector") or distance <= Materials.MAGNET_RADIUS + magnet * Materials.MAGNET_STEP:
        scrap += magnet
    if boss or elite != Enemy.Elite.NONE:
        scrap += tree.level("bounty_pay") * (Materials.BOSS_CONTRACT if boss else Materials.ELITE_CONTRACT)
    scrap += units * (tree.level("recycle") + int(tree.prestige >= 1))
    scrap += tree.level("forge")
    if boss:
        scrap += Materials.CORE_BOUNTY * tree.level("bounty_core")
    # The arena also carries classic laboratory bonuses. Only add the incremental modifiers.
    scrap += rank * Materials.RANK_BONUS
    if elite != Enemy.Elite.NONE:
        scrap += Materials.CAPTAIN_BONUS if elite == Enemy.Elite.CAPTAIN else Materials.ELITE_BONUS
    return roundi(scrap * (1.0 + Materials.PERCENT * tree.level("yield"))) * double
