extends RefCounted

var balances: Dictionary[String, int] = {"scrap": 0}


func amount(id: String) -> int:
    return balances.get(id, 0)


func deposit(id: String, quantity: int) -> void:
    if quantity > 0:
        balances[id] = amount(id) + quantity


func covers(price: Dictionary) -> bool:
    if price.is_empty():
        return false
    for id: String in price:
        if not price[id] is int or price[id] <= 0 or amount(id) < price[id]:
            return false
    return true


func pay(price: Dictionary) -> bool:
    if not covers(price):
        return false
    for id: String in price:
        balances[id] -= price[id]
    return true
