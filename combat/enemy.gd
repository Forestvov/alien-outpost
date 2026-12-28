extends Node2D

const Reactor := preload("res://world/reactor.gd")
const Spec := preload("res://data/enemies/spec.gd")
signal died
signal struck(point: Vector2)

const ATTACK_DISTANCE := 52.0
const ATTACK_INTERVAL := 0.9
var spec: Spec
var max_hp := 1
var hp := max_hp
var speed: float
var damage: int
var attack_timer := 0.0
var armor := 0
var slow := 0.0
var age := 0.0
var size_factor := 1.0


func setup(wave: int, spawn: Vector2, definition: Spec) -> void:
    spec = definition
    position = spawn
    max_hp = spec.health + int(wave / 3) + maxi(0, wave - 4) ** 2
    if spec.kind == Spec.Kind.BOSS:
        max_hp += 10 * (wave - 5)
    hp = max_hp
    armor = spec.armor
    speed = (24.0 + minf(wave * 1.4, 24.0)) * spec.pace
    damage = spec.contact + int(wave / 4)
    size_factor = [1.0, 0.82, 1.24, 2.0][spec.kind]


func advance(delta: float, reactor: Reactor) -> void:
    age += delta
    slow = maxf(0.0, slow - delta)
    var pace := speed * (0.4 if slow > 0.0 else 1.0)
    if spec.rush and fmod(age, 3.2) > 2.6:
        pace *= 2.4
    var distance := position.distance_to(reactor.position)
    # Stop on the hull perimeter so attackers stay visible around the wreck.
    if distance > 46.0:
        position = position.move_toward(reactor.position, minf(pace * delta, distance - 46.0))
    attack_timer -= delta
    if attack_timer <= 0.0 and position.distance_to(reactor.position) < ATTACK_DISTANCE:
        reactor.take_damage(damage)
        attack_timer = ATTACK_INTERVAL
        struck.emit(position)
        if reactor.reflect:
            take_damage(3)


func take_damage(amount: int) -> void:
    if hp <= 0 or amount <= 0:
        return
    var absorbed := mini(armor, amount)
    armor -= absorbed
    hp = maxi(0, hp - (amount - absorbed))
    if hp == 0:
        died.emit()
    else:
        queue_redraw()


func _draw() -> void:
    if spec == null or spec.kind == Spec.Kind.BOSS:
        return
    var y := -49.0 * size_factor
    var width := 32.0 * size_factor
    draw_rect(Rect2(-width / 2 - 1, y - 1, width + 2, 6), Color("17102f"))
    draw_rect(Rect2(-width / 2, y, width * hp / max_hp, 4), Color("ff617e"))
    if armor > 0:
        draw_rect(Rect2(-width / 2, y - 4, width * armor / spec.armor, 3), Color("5eecff"))
