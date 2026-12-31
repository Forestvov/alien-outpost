extends RefCounted

const Growth := preload("res://expedition/growth.gd")
const Arena := preload("res://world/arena.gd")
const State := preload("res://run/run_state.gd")
const Sites := preload("res://run/defenses.gd")
const EXCHANGE := {"bio":60, "shell":120, "ion":180}
const MODS := ["Темп","Крит","Мощь"]
var primary := 0
var secondary := 1
var builder := false
var heat := false
var cooldown := 0.0


static func price(tree: Growth, id: String) -> int:
    return int(EXCHANGE[id] * (0.75 if tree.level("broker") else 1.0))


func exchange(tree: Growth, wallet: Growth.Wallet, id: String) -> bool:
    if tree.prestige < 1 or not EXCHANGE.has(id) or not wallet.balances.has(id):
        return false
    if not wallet.pay({"scrap":price(tree,id)}):
        return false
    wallet.deposit(id,5 + 2 * tree.level("mint"))
    return true


func change(tree: Growth, action: String) -> bool:
    match action:
        "primary","secondary":
            if tree.prestige < 2 or (action == "secondary" and not tree.level("socket")):
                return false
            if action == "primary":
                primary = (primary + 1) % MODS.size()
                if primary == secondary:
                    secondary = (secondary+1) % MODS.size()
            else:
                secondary = (secondary+1) % MODS.size()
                if secondary == primary:
                    secondary = (secondary+1) % MODS.size()
        "builder":
            if tree.prestige < 4:
                return false
            builder = not builder
        "heat":
            if tree.prestige < 5:
                return false
            heat = not heat
        _:
            return false
    return true


func apply(tree: Growth, arena: Arena) -> void:
    arena.hybrid_period = (3 if tree.level("fusion") else 5) if tree.prestige >= 5 else 0
    arena.hybrid_heat = heat
    arena.hybrid_chain = tree.level("cascade") > 0
    if tree.prestige < 2:
        return
    var strength := 1 + tree.level("flux")
    for slot in (2 if tree.level("socket") else 1):
        match primary if slot == 0 else secondary:
            0: arena.fire_multiplier += 0.15 * strength
            1: arena.crit_chance += 0.08 * strength
            2: arena.crit_bonus += 3 * strength


# Paid automation never spends the initial free placement or the manual kit.
func advance(delta: float, tree: Growth, state: State, arena: Arena) -> bool:
    if not builder or tree.prestige < 4 or arena.defenses.free_build:
        return false
    cooldown -= delta
    if cooldown > 0:
        return false
    cooldown = 3.0 if tree.level("foundry") else 6.0
    var sites := arena.defenses
    var choice := -1
    var grade := Sites.Turret.MAX_LEVEL
    for i in sites.available_slots:
        var tower := sites.slots[i]
        if not tower:
            choice = i
            break
        if tower.can_upgrade(sites.grade_cap) and tower.level < grade:
            grade = tower.level
            choice = i
    if choice < 0:
        return false
    var active := sites.slots[choice]
    var cost := Sites.upgrade_price(active) if active else sites.price(choice,0,state.programs)
    if tree.level("fabricator"):
        cost = ceili(cost * 0.75)
    if state.credits < cost + 150 or not state.wallet.pay({"scrap":cost}):
        return false
    if active:
        active.level += 1
    else:
        sites.install(choice,0,arena,arena.launch)
    arena.sync_weapons()
    return true


func save(file: ConfigFile) -> void:
    for key: String in ["primary","secondary","builder","heat","cooldown"]:
        file.set_value("protocols",key,get(key))


func restore(file: ConfigFile) -> void:
    for key: String in ["primary","secondary","builder","heat","cooldown"]:
        set(key,file.get_value("protocols",key,get(key)))
