extends RefCounted

const Book := preload("res://data/expedition/blueprints.gd")
const Wallet := preload("res://expedition/wallet.gd")
var book := Book.new()
var levels: Dictionary[String, int] = {}
var settings: Dictionary[String, int] = {}
var prestige := 0


func level(id: String) -> int:
    return levels.get(id, 0)


func limit(id: String) -> int:
    return level(id) + (1 if id == "crawler" else 0)


func active(id: String) -> int:
    return clampi(settings.get(id, limit(id)), 0, limit(id))


func adjust(id: String, step: int) -> void:
    settings[id] = clampi(active(id) + step, 0, limit(id))


func lock(plan: Book.Plan, cleared: int) -> String:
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
            return tr("Сначала • %s") % tr(book.plans[id].title)
    return ""


func buy(id: String, wallet: Wallet, cleared: int) -> bool:
    if not book.plans.has(id):
        return false
    var plan := book.plans[id]
    if not lock(plan, cleared).is_empty() or not wallet.pay(plan.cost(level(id))):
        return false
    levels[id] = level(id) + 1
    settings.erase(id)
    return true
