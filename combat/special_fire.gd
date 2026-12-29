extends RefCounted

const Enemy := preload("res://combat/enemy.gd")
const Turret := preload("res://combat/turret.gd")
const Feedback := preload("res://combat/feedback.gd")
const Fields := preload("res://combat/fields.gd")
const Kind := Turret.Spec.Kind
const Form := Turret.Form


static func instant(gun: Turret) -> bool:
    if gun.form in [Form.PLASMA, Form.SEEKER]:
        return false
    return gun.spec.kind in [Kind.ARC, Kind.DISC, Kind.RAIL, Kind.FIRE]


static func fire(tower: Turret, muzzle: Vector2, target: Enemy, enemies: Array[Enemy],
        skills: Array[String], fx: Feedback, fields: Fields) -> void:
    var point := target.position
    match tower.form:
        Form.FIELD:
            fields.add(Form.FIELD, point, 94, 1.5, 0.5, 1, Vector2.ZERO, 0, tower.slot)
        Form.SAW:
            fields.add(Form.SAW, point, 64, 0.94, 0.3, 2, Vector2.ZERO, 0, tower.slot)
        Form.NAPALM:
            fields.add(Form.NAPALM, point, 74, 2.4, 0.2, 3 if "smelter" in skills else 1, Vector2.ZERO, 0, tower.slot)
    if tower.spec.kind in [Kind.ARC, Kind.DISC]:
        _bounce(tower, muzzle, target, enemies, skills, fx)
    elif tower.spec.kind == Kind.RAIL:
        _rail(tower, muzzle, point, enemies, skills, fx, fields)
    else:
        _fire_cone(tower, muzzle, point, enemies, skills, fx)


static func _bounce(tower: Turret, muzzle: Vector2, target: Enemy, enemies: Array[Enemy],
        skills: Array[String], fx: Feedback) -> void:
    var disc := tower.spec.kind == Kind.DISC
    var lightning := tower.form == Form.LIGHTNING
    var count := 2 if disc else (6 if lightning else 3)
    if ("ricochet" if disc else "capacitor") in skills:
        count += 2
    var used: Array[Enemy] = []
    var current := target
    var previous := muzzle
    for jump in count:
        if current == null:
            break
        used.append(current)
        var hit := current.position
        var end := hit + Vector2.UP * 18
        if lightning:
            var elbow := previous.lerp(end, 0.5) + previous.direction_to(end).orthogonal() * 12
            fx.beam(previous, elbow, tower.tint())
            fx.beam(elbow, end, tower.tint())
        else:
            fx.beam(previous, end, tower.tint())
        previous = end
        if disc and current.spec.kind != Enemy.Spec.Kind.BOSS:
            current.position += tower.position.direction_to(hit) * (31 if "ricochet" in skills else 18)
        if not disc:
            current.contact.emit(Enemy.Element.ARC)
        current.take_damage(current.direct_damage(tower.power(), skills), tower.critical_volley(), 0, tower.slot)
        if jump + 1 >= count:
            break
        current = next_target(hit, enemies, used, 205.0 if lightning else 145.0)


static func next_target(point: Vector2, enemies: Array[Enemy], used: Array[Enemy], reach: float) -> Enemy:
    var best := reach * reach
    var chosen: Enemy
    for other in enemies:
        var dist := point.distance_squared_to(other.position)
        if dist < best and not other in used:
            chosen = other
            best = dist
    return chosen


static func _rail(tower: Turret, muzzle: Vector2, point: Vector2, enemies: Array[Enemy],
        skills: Array[String], fx: Feedback, fields: Fields) -> void:
    var axis := tower.position.direction_to(point)
    if axis == Vector2.ZERO:
        axis = Vector2.RIGHT
    var width := 36.0 if "capacitor" in skills else 18.0
    var axes: Array[Vector2] = [axis]
    if tower.form == Form.TRIPLE:
        axes.append(axis.rotated(0.34))
        axes.append(axis.rotated(-0.34))
    for ray in axes:
        var end := tower.position + ray * tower.attack_range
        fx.beam(muzzle, end + Vector2.UP * 18, tower.tint())
        if tower.form == Form.LASER:
            fields.add(Form.LASER, tower.position, width, 0.8, 0.25, 2, end, 0, tower.slot)
    for i in range(enemies.size() - 1, -1, -1):
        var enemy := enemies[i]
        var offset := enemy.position - tower.position
        if offset.length_squared() > tower.attack_range * tower.attack_range:
            continue
        for ray in axes:
            if ray.dot(offset) >= 0 and absf(ray.cross(offset)) <= width:
                enemy.contact.emit(Enemy.Element.RAIL)
                enemy.take_damage(enemy.direct_damage(tower.power(), skills), tower.critical_volley(), 0, tower.slot)
                break


static func _fire_cone(tower: Turret, muzzle: Vector2, point: Vector2, enemies: Array[Enemy],
        skills: Array[String], fx: Feedback) -> void:
    var axis := tower.position.direction_to(point)
    for i in range(enemies.size() - 1, -1, -1):
        var enemy := enemies[i]
        var offset := enemy.position - tower.position
        if offset.length_squared() > tower.attack_range * tower.attack_range or axis.dot(offset) < offset.length() * 0.84:
            continue
        enemy.ignite(2.1, 3 if "smelter" in skills else 1, tower.slot)
        fx.beam(muzzle, enemy.position + Vector2.UP * 18, tower.tint())
        enemy.take_damage(enemy.direct_damage(tower.power(), skills), tower.critical_volley(), 0, tower.slot)
