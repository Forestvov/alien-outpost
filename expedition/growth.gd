extends RefCounted

const Routes := preload("res://data/expedition/routes.gd")
const Book := preload("res://data/expedition/blueprints.gd")
const Wallet := preload("res://expedition/wallet.gd")
var book := Book.new()
var levels: Dictionary[String, int] = {}
var prestige := 0
var discovered: Dictionary[String, bool] = {}
var runner_sample := false
var boss_defeated := false


func _init() -> void:
    reveal()


func remember(id: String) -> void:
    # Old checkpoints and inherited purchases may start halfway down a path.
    while id and not discovered.has(id):
        discovered[id] = true
        id = Routes.parent(id)


func reveal() -> void:
    for id in levels:
        remember(id)
    for id in book.plans:
        if discovered.has(id):
            continue
        var parent := Routes.parent(id)
        if parent and not level(parent):
            continue
        if book.plans[id].branch == 5 and not prestige:
            continue
        if id == "instability" and level("bulk") < 2:
            continue
        if id == "bonus" and not runner_sample:
            continue
        if id == "bounty_pay" and not boss_defeated:
            continue
        if id in ["double", "fork"] and not level("runner"):
            continue
        discovered[id] = true


func level(id: String) -> int:
    return levels.get(id, 0)


func limit(id: String) -> int:
    return level(id) + (1 if id == "crawler" else 0)


func active(id: String) -> int:
    return limit(id)


class Quote:
    var count := 0
    var cost: Dictionary[String,int] = {}


func quote(id: String, wallet: Wallet, cleared: int, requested: int) -> Quote:
    var result := Quote.new()
    if not book.plans.has(id) or requested < 1:
        return result
    var plan := book.plans[id]
    if lock(plan,cleared):
        return result
    var n := level(id)
    for i in mini(requested,plan.cap-n):
        if id == "slots" and 6 + 2*(n+i) + level("dock") >= 12:
            break
        var next := result.cost.duplicate()
        var price := plan.cost(n+i)
        for key: String in price:
            next[key] = next.get(key,0) + price[key]
        if not wallet.covers(next):
            break
        result.cost = next
        result.count += 1
    return result


func lock(plan: Book.Plan, cleared: int) -> String:
    if not discovered.has(plan.id):
        return tr("Не исследовано")
    if plan.id == "resonance" and prestige == 5:
        return tr("Цикл завершён")
    if plan.id == "slots" and 6 + 2 * level("slots") + level("dock") >= 12:
        return tr("Все места открыты")
    if level(plan.id) >= plan.cap:
        return tr("Максимум")
    if prestige < plan.prestige:
        return tr("Нужен престиж %d") % plan.prestige
    if cleared < plan.wave:
        return tr("Пройди волну %d") % plan.wave
    for id in plan.needs:
        if not level(id):
            if not discovered.has(id):
                return tr("Открой соседние ветви")
            return tr("Сначала • %s") % tr(book.plans[id].title)
    return ""


func buy(id: String, wallet: Wallet, cleared: int) -> bool:
    if not book.plans.has(id):
        return false
    var plan := book.plans[id]
    if not lock(plan, cleared).is_empty() or not wallet.pay(plan.cost(level(id))):
        return false
    levels[id] = level(id) + 1
    reveal()
    return true
