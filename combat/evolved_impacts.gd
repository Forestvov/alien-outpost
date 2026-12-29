extends RefCounted

const Enemy := preload("res://combat/enemy.gd")
const Projectile := preload("res://combat/projectile.gd")
const Feedback := preload("res://combat/feedback.gd")
const Fields := preload("res://combat/fields.gd")
const Special := preload("res://combat/special_fire.gd")
const Form := Projectile.Form


static func apply(shot: Projectile, enemies: Array[Enemy], skills: Array[String],
        fields: Fields, fx: Feedback, hull: Vector2) -> void:
    var point := shot.position
    var target := shot.target
    match shot.form:
        Form.CLUSTER:
            for i in 3:
                var center := point + Vector2.from_angle(i * TAU / 3) * 62
                fields.add(Form.CLUSTER, center, 53, 0.20 + i * 0.09, 0, 3, Vector2.ZERO, 0, shot.source.slot)
        Form.GRAVITY:
            fields.add(Form.GRAVITY, point, 130, 1.4, 0, 0, Vector2.ZERO, shot.source.get_instance_id())
        Form.SHARDS:
            var used: Array[Enemy] = [target]
            for i in 3:
                var other := Special.next_target(point, enemies, used, 145)
                if not other:
                    break
                used.append(other)
                fx.beam(point + Vector2.UP * 18, other.position + Vector2.UP * 18, shot.tint)
                other.chill(2.4)
                other.take_damage(3, false, 0, shot.source.slot)
        Form.ZERO:
            var radius := shot.source.spec.splash * (1.5 if "fuse" in skills else 1.0)
            for enemy in enemies:
                if point.distance_squared_to(enemy.position) <= radius * radius:
                    var duration := 0.3 if enemy.spec.kind == Enemy.Spec.Kind.BOSS else 1.0
                    enemy.frozen = maxf(enemy.frozen, duration)
                    enemy.queue_redraw()
        Form.SEEKER:
            if target.hp > 0 and target.spec.kind != Enemy.Spec.Kind.BOSS:
                target.position += shot.source.position.direction_to(point) * (31 if "ricochet" in skills else 18)
        Form.WINCH:
            if target.hp > 0:
                target.pull_toward(shot.source.position, 105, hull)
                target.slow = maxf(target.slow, 2.0)
                fx.beam(shot.source.position + Vector2.UP * 30, target.position + Vector2.UP * 18, shot.tint)


static func retarget(shot: Projectile, enemies: Array[Enemy], skills: Array[String]) -> bool:
    shot.visited.append(shot.target)
    if shot.visited.size() >= (7 if "ricochet" in skills else 5):
        return false
    var next := Special.next_target(shot.position, enemies, shot.visited, 210)
    if not next:
        return false
    shot.target = next
    shot.impact = false
    shot.visual_offset = Vector2.ZERO
    shot.queue_redraw()
    return true
