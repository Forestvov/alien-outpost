extends Node2D

const Reactor := preload("res://world/reactor.gd")
const Spec := preload("res://data/enemies/spec.gd")
enum Elite { NONE, RUSH, PLATED, CAPTAIN }
var elite := Elite.NONE
var armor_cap := 0
enum Element { COLD, HEAT, ARC, RAIL }
signal contact(element: Element)
signal died
signal struck(point: Vector2)
signal hit(point: Vector2, lost: int, blocked: int, lethal: bool, critical: bool, slot: int)
signal heal_nearby(point: Vector2)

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
var frozen := 0.0
var chilled := 0.0
var age := 0.0
var size_factor := 1.0
var rank := 0
var extra_salvage := 0
var vitality := 0
var trophy := 0
var bounty := 1
var giant := false
var lure_captain := false
var hatchling := false
var skill_timer := 3.0
var burn_slot := -1
var burn := 0.0
var burn_timer := 0.5
var burn_power := 1
var flash := 0.0
var blast_depth := 0


func setup(wave: int, spawn: Vector2, definition: Spec) -> void:
    spec = definition
    position = spawn
    max_hp = spec.health + int(wave / 3) + maxi(0, wave - 4) ** 2
    if spec.kind == Spec.Kind.BOSS:
        max_hp += 10 * (wave - 5)
    hp = max_hp
    armor = spec.armor
    armor_cap = armor
    speed = (24.0 + minf(wave * 1.4, 24.0)) * spec.pace
    damage = spec.contact + int(wave / 4)
    size_factor = [1.0, 0.82, 1.24, 2.0, 1.12, 1.28, 1.0, 0.93][spec.kind]


func mutate(level: int, bonus: int) -> void:
    rank = level
    extra_salvage = bonus
    size_factor *= 1.0 + 0.2 * rank
    max_hp = ceili(max_hp * (1.0 + 0.5 * rank))
    hp = max_hp


func promote(role: Elite) -> void:
    if elite != Elite.NONE or spec.kind == Spec.Kind.BOSS or role == Elite.NONE:
        return
    elite = role
    var captain := elite == Elite.CAPTAIN
    max_hp = ceili(max_hp * (2.5 if captain else 1.4))
    hp = max_hp
    size_factor *= 1.38 if captain else 1.12
    extra_salvage += 15 if captain else 6
    if elite == Elite.RUSH:
        speed *= 1.52
    else:
        armor += 6 if captain else 4
        armor_cap = armor
    queue_redraw()


func chill(duration: float) -> void:
    if chilled <= 0.0:
        queue_redraw()
    slow = maxf(slow, duration)
    chilled = maxf(chilled, duration)
    contact.emit(Element.COLD)


func ignite(duration: float, power: int, slot: int = -1) -> void:
    if burn <= 0.0:
        queue_redraw()
    burn = maxf(burn, duration)
    burn_slot = slot
    burn_power = power
    contact.emit(Element.HEAT)


func direct_damage(amount: int, skills: Array[String]) -> int:
    if "first" in skills and hp == max_hp and armor == armor_cap:
        amount += 2
    if "borer" in skills and armor > 0:
        amount += 3
    if "ember" in skills and burn > 0:
        amount += 2
    if slow > 0.0:
        amount += int("venom" in skills) + 2 * int("frostbite" in skills)
    if "hunter" in skills and (rank > 0 or spec.kind == Spec.Kind.BOSS):
        amount *= 2
    return amount


func pull_toward(point: Vector2, distance: float, hull: Vector2) -> void:
    if spec.kind == Spec.Kind.BOSS or position.is_equal_approx(point):
        return
    var next := position.move_toward(point, distance)
    # A tether cannot drag an attacker through the hull.
    var closest := Geometry2D.get_closest_point_to_segment(hull, position, next)
    if closest.distance_squared_to(hull) >= 46.0 * 46.0:
        position = next


func advance(delta: float, reactor: Reactor, movement: float = 1.0) -> void:
    age += delta
    flash = maxf(0, flash - delta)
    if chilled > 0.0:
        chilled = maxf(0, chilled - delta)
        if chilled == 0.0:
            queue_redraw()
    if burn > 0.0:
        burn -= delta
        if burn <= 0:
            queue_redraw()
        burn_timer -= delta
        if burn_timer <= 0:
            burn_timer += 0.5
            take_damage(burn_power, false, 0, burn_slot)
            if hp == 0:
                return
    if frozen > 0.0:
        var paused := minf(delta, frozen)
        slow = maxf(0.0, slow - paused)
        frozen -= paused
        delta -= paused
        if frozen == 0.0:
            queue_redraw()
        if delta <= 0.0:
            return
    skill_timer -= delta
    if skill_timer <= 0.0:
        skill_timer = 3
        if spec.kind == Spec.Kind.MEDIC or elite == Elite.CAPTAIN:
            heal_nearby.emit(position)
        elif spec.kind == Spec.Kind.BLINK and slow <= 0.0:
            position += position.direction_to(reactor.position) * clampf(position.distance_to(reactor.position) - 46.0, 0, 54)

    slow = maxf(0.0, slow - delta)
    var pace := speed * movement * (0.4 if slow > 0.0 else 1.0)
    if spec.rush and fmod(age, 3.2) > 2.6:
        pace *= 2.4
    var distance := position.distance_to(reactor.position)
    # Stop on the hull perimeter so attackers stay visible around the wreck.
    var ranged := spec.kind == Spec.Kind.SPITTER
    var stop := 150.0 if ranged else 46.0
    if distance > stop:
        position = position.move_toward(reactor.position, minf(pace * delta, distance - stop))
    attack_timer -= delta
    if attack_timer <= 0.0 and position.distance_to(reactor.position) < (155.0 if ranged else ATTACK_DISTANCE):
        reactor.take_damage(damage)
        attack_timer = 1.6 if ranged else ATTACK_INTERVAL
        struck.emit(position)
        if reactor.reflect:
            take_damage(3)


func take_damage(amount: int, critical: bool = false, chain_depth: int = 0, slot: int = -1) -> int:
    if hp <= 0 or amount <= 0:
        return 0
    if critical:
        amount *= 2
    var absorbed := mini(armor, amount)
    armor -= absorbed
    var lost := mini(hp, amount - absorbed)
    hp -= lost
    flash = 0.12
    hit.emit(position - Vector2(0, 48 * size_factor), lost, absorbed, hp == 0, critical, slot)
    if hp == 0:
        blast_depth = 1 if critical else chain_depth
        died.emit()
    else:
        queue_redraw()
    return lost + absorbed


func _draw() -> void:
    if frozen > 0:
        var center := Vector2(0, -19 * size_factor)
        draw_circle(center, 24 * size_factor, Color("74dbff54"))
        draw_arc(center, 24 * size_factor, 0, TAU, 6, Color("c2fbff"), 2.0)
    if burn > 0.0 or chilled > 0.0:
        var marker := Vector2(0, -53 * size_factor)
        if burn > 0.0:
            draw_circle(marker + Vector2.LEFT * 22, 5, Color("23152d"))
            draw_circle(marker + Vector2.LEFT * 22, 3.5, Color("ff7838"))
        if chilled > 0.0:
            draw_circle(marker + Vector2.RIGHT * 22, 5, Color("23152d"))
            draw_circle(marker + Vector2.RIGHT * 22, 3.5, Color("62edff"))
    if spec == null or spec.kind == Spec.Kind.BOSS:
        return
    if bounty > 1:
        var center := Vector2(0,-29*size_factor)
        draw_arc(center,24*size_factor,0,TAU,20,Color("ffe53d"),3)
        var badge := center+Vector2(-17*size_factor,-8)
        draw_circle(badge,13,Color("26132e"))
        draw_string(ThemeDB.fallback_font,badge+Vector2(-17,5),"×%d" % bounty,HORIZONTAL_ALIGNMENT_CENTER,34,13,Color("fff581"))
    if spec.rare:
        var gem := Vector2(18, -62) * size_factor
        draw_colored_polygon([gem+Vector2.UP*10,gem+Vector2.RIGHT*8,gem+Vector2.DOWN*10,gem+Vector2.LEFT*8],Color("29173d"))
        draw_colored_polygon([gem+Vector2.UP*7,gem+Vector2.RIGHT*5,gem+Vector2.DOWN*7,gem+Vector2.LEFT*5],Color("ffde55"))
    if elite != Elite.NONE:
        var tint: Color = [Color.WHITE, Color("ff765a"), Color("57eeff"), Color("ffdb54")][elite]
        draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.48))
        draw_arc(Vector2.ZERO, 29 * size_factor, 0, TAU, 30, tint, 3.2, true)
        draw_set_transform(Vector2.ZERO)
        var mark := Vector2(-21, -56) * size_factor
        draw_circle(mark, 11, Color("251831"), true, -1, true)
        draw_string(ThemeDB.fallback_font, mark + Vector2(-10, 5), ["","»","◆","★"][elite],
            HORIZONTAL_ALIGNMENT_CENTER, 20, 15, tint)
    if hp == max_hp and armor == 0:
        return
    var y := -56.0 * size_factor
    var width := 32.0 * size_factor
    draw_rect(Rect2(-width / 2 - 1, y - 1, width + 2, 6), Color("17102f"))
    draw_rect(Rect2(-width / 2, y, width * hp / max_hp, 4), Color("ff617e"))
    if armor > 0:
        draw_rect(Rect2(-width / 2, y - 4, width * armor / maxi(armor_cap, 1), 3), Color("5eecff"))
