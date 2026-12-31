extends Node2D

const Enemy := preload("res://combat/enemy.gd")
const Turret := preload("res://combat/turret.gd")
const Projectile := preload("res://combat/projectile.gd")
const Reactor := preload("res://world/reactor.gd")
const Director := preload("res://run/wave_director.gd")
const Defenses := preload("res://run/defenses.gd")
const ENEMY_SCENE := preload("res://combat/enemy.tscn")
const PROJECTILE_SCENE := preload("res://combat/projectile.tscn")

const ReactionFX := preload("res://visuals/reaction_fx.gd")
const Synergies := preload("res://combat/synergies.gd")
const Chain := preload("res://combat/chain.gd")
const FX := preload("res://visuals/combat_fx.gd")
const Models := preload("res://visuals/models.gd")
const Cue := preload("res://audio/combat_audio.gd").Cue
const Feedback := preload("res://combat/feedback.gd")
const Form := Turret.Form
const Fields := preload("res://combat/fields.gd")
const Impacts := preload("res://combat/evolved_impacts.gd")
const Special := preload("res://combat/special_fire.gd")
const Fauna := preload("res://progression/fauna.gd")
signal harvested(enemy: Enemy)
signal enemy_killed(boss: bool, bonus: int, sample: bool)

@onready var fields: Fields = $Fields
@onready var reactions: ReactionFX = $Reactions
const Events := preload("res://run/transmissions.gd")
var signals_log := Events.new()
const Encounters := preload("res://combat/encounters.gd")
var encounters := Encounters.new()
const Support := preload("res://combat/support.gd")
var support := Support.new()
var synergies := Synergies.new()
var chain := Chain.new()
@onready var fx: FX = $CombatFX
var fauna := Fauna.new()
@onready var feedback: Feedback = $Feedback

var defenses := Defenses.new()
var skills: Array[String] = []
var enemies: Array[Enemy] = []
var shots: Array[Projectile] = []
var effects: Array[Vector4] = []
var colors: Array[Color] = []
var boss: Enemy
var hatchling_limit := 0
var crit_chance := 0.0
var crit_bonus := 0
var fire_multiplier := 1.0
var movement_scale := 1.0
var hybrid_period := 0
var hybrid_heat := false
var hybrid_chain := false
var current_damage := 1
var total_damage := 0
var pad_damage: Array[int] = []
var advanced := preload("res://combat/advanced_fire.gd").new()
var preview := -1

@onready var reactor: Reactor = $Reactor
@onready var turret: Turret = $Turret
@onready var enemy_layer: Node2D = $Enemies
@onready var shot_layer: Node2D = $Projectiles


func _ready() -> void:
    add_child(advanced)
    add_child(encounters)
    encounters.summoned.connect(_summon)
    encounters.cast_started.connect(func() -> void: fx.sound.emphasize(Cue.RAIL, 3))
    encounters.resolved.connect(_cast_result)
    reactor.damaged.connect(func(_amount: int) -> void: fx.hull_hit(false))
    reactor.blocked.connect(func() -> void: fx.hull_hit(true))
    add_child(support)
    synergies.fields = fields
    synergies.arc.connect(feedback.beam)
    synergies.triggered.connect(_on_reaction)
    turret.position = reactor.position
    turret.fired.connect(launch)
    fx.collector = reactor.position + Vector2.UP * 47
    chain.detonated.connect(fx.explode)
    fields.bomb_exploded.connect(func(point: Vector2, radius: float) -> void:
        fx.explode(point, 0, radius))


func clear_threats() -> void:
    for shot in shots:
        shot.free()
    shots.clear()
    enemies.clear()
    for enemy in enemy_layer.get_children():
        enemy.free()
    boss = null
    encounters.clear()
    for tower in defenses.slots:
        if tower:
            tower.jam = 0
    chain.pending.clear()
    fields.clear()
    advanced.clear()
    synergies.pending.clear()
    synergies.recent.clear()
    support.rebounds.clear()
    support.countdown = 0
    support.wipes = 0


func reset(attack_range: float, programs: Array[String] = []) -> void:
    clear_threats()
    signals_log.reset()
    support.clear()
    total_damage = 0
    pad_damage.resize(Defenses.PADS.size())
    pad_damage.fill(0)
    feedback.clear()
    fx.clear()
    chain.pending.clear()
    fields.clear()
    advanced.clear()
    synergies.clear()
    reactions.clear()
    position = Vector2.ZERO
    effects.clear()
    colors.clear()
    defenses.reset()
    skills = programs.duplicate()
    turret.sync_modules(skills)
    boss = null
    preview = -1
    reactor.reset(skills)
    turret.cooldown = 0.0
    turret.flash = 0.0
    turret.shot_count = 0
    turret.last_report = -1
    turret.extra_critical = false
    turret.aim = Vector2.RIGHT
    turret.split_period = 2 if "salvo" in skills else (4 if "fork" in skills else 0)
    turret.attack_range = attack_range
    queue_redraw()


func begin_wave(wave: int) -> void:
    reactor.barrier = "shield" in skills
    if "patch" in skills:
        reactor.repair(8)
    if "repair" in skills:
        reactor.repair(5)
    defenses.automate(wave, skills, self, launch)
    sync_weapons()


func sync_weapons() -> void:
    turret.sync_modules(skills)
    for tower in defenses.slots:
        if tower:
            tower.sync_modules(skills)


func add_module(id: String) -> void:
    skills.append(id)
    if id == "insurance":
        reactor.insurance = true
    if id == "repair":
        reactor.repair(35)
    sync_weapons()


func fire_rate() -> float:
    var boost := 1.0 + (1.0 - float(reactor.hp) / reactor.capacity if "budget" in skills else 0.0)
    return boost * signals_log.rate() * fire_multiplier


func spawn_enemy(wave: int, spec: Director.Spec = Director.CRAWLER) -> Enemy:
    var enemy := ENEMY_SCENE.instantiate() as Enemy
    enemy.setup(wave, _spawn_position(), spec)
    var index := Fauna.SPECIES.find(spec)
    if index >= 0:
        enemy.mutate(maxi(0, fauna.ranks[index]), fauna.bonus(index))
    if signals_log.active == Events.Event.ORE:
        enemy.armor += 3
        enemy.armor_cap = enemy.armor
        enemy.extra_salvage += 4
    enemy.contact.connect(synergies.contact.bind(enemy))
    enemy.hit.connect(_on_hit.bind(enemy))
    enemy.heal_nearby.connect(_heal_nearby)
    enemy.died.connect(_on_enemy_died.bind(enemy))
    enemy.struck.connect(_on_strike)
    enemy.tree_exiting.connect(_unregister_enemy.bind(enemy))
    enemies.append(enemy)
    enemy_layer.add_child(enemy)
    if spec.kind == Director.Spec.Kind.BOSS:
        boss = enemy
    return enemy


func _summon(point: Vector2) -> void:
    for i in 4:
        var child := spawn_enemy(3, Director.RUNNER)
        child.position = point + Vector2.from_angle(i * PI / 2) * 48
        child.hatchling = true
        child.size_factor = 0.8
        child.hp = 5
        child.max_hp = 5
        child.rank = 0
        child.extra_salvage = 1 if signals_log.active == Events.Event.ORE else -3


func _on_reaction(kind: Synergies.Reaction, center: Vector2, damage: int) -> void:
    reactions.show_reaction(kind, center, damage)
    match kind:
        Synergies.Reaction.CONDUCTION:
            fx.sound.play(Cue.ARC)
        Synergies.Reaction.SHATTER:
            fx.sound.play(Cue.CRYO)
        _:
            fx.sound.play(Cue.BLAST)
            fx.kick(1.6)


func _on_hit(point: Vector2, hp: int, armor: int, lethal: bool, critical: bool, slot: int, enemy: Enemy) -> void:
    total_damage += hp + armor
    if slot >= 0:
        pad_damage[slot] += hp + armor
    feedback.show_hit(point, hp, armor, lethal, critical)
    if critical or armor > 0 or lethal:
        var tint := Color("71eaff") if armor else Color("ffca47")
        fx.impact(enemy.position, Color("ff508f") if critical else tint, 26 if critical else 15)
    if critical:
        fx.sound.emphasize(Cue.CRITICAL, 1)
        fx.kick(1.7)
    elif not lethal:
        fx.sound.play(Cue.HIT)


func _cast_result(interrupted: bool) -> void:
    fx.sound.emphasize(Cue.CRITICAL if interrupted else Cue.BLAST, 3)
    if is_instance_valid(boss):
        fx.impact(boss.position, Color("69ffda") if interrupted else Color("ff4968"), 51)


func _on_strike(point: Vector2) -> void:
    _effect(point, 26, -1)
    if point.distance_to(reactor.position) > 90:
        feedback.beam(point, reactor.position, Color("bdff36"))


func _heal_nearby(point: Vector2) -> void:
    for ally in enemies:
        if ally.hp < ally.max_hp and ally.position.distance_squared_to(point) < 150 * 150:
            ally.hp = mini(ally.hp + 2, ally.max_hp)
            ally.queue_redraw()
            feedback.beam(point, ally.position, Color("53ffa7"))


func _unregister_enemy(enemy: Enemy) -> void:
    enemies.erase(enemy)
    if boss == enemy:
        boss = null
        encounters.cancel()


func _on_enemy_died(enemy: Enemy) -> void:
    var is_boss := enemy == boss
    enemy_layer.remove_child(enemy)
    enemy.queue_free()
    fx.shatter(enemy.position, enemy.spec.kind, enemy.size_factor)
    chain.schedule(enemy.position, enemy.blast_depth)
    if is_boss:
        fx.explode(enemy.position, 0, 115)
        fx.kick(4.0)
    if "genes" in skills and not is_boss and not enemy.hatchling:
        support.recruit(enemy)
    if "winterfall" in skills and enemy.frozen > 0:
        _area(enemy.position, 135, 0, 4, null, true)
        _effect(enemy.position, 135, 2)
    if "spores" in skills:
        _area(enemy.position, 100, 0, 2.0)
    if enemy.spec.kind == Director.Spec.Kind.BROOD:
        for side in [-1, 1]:
            if hatchling_limit > 0 and enemies.size() >= hatchling_limit:
                break
            var child := spawn_enemy(1)
            child.position = enemy.position + Vector2(18 * side, 0)
            child.hatchling = true
            child.size_factor = 0.6
            child.rank = 0
            child.max_hp = 1
            child.hp = 1
            child.speed = 55
            child.extra_salvage = 1 if signals_log.active == Events.Event.ORE else -3
    harvested.emit(enemy)
    enemy_killed.emit(is_boss, enemy.extra_salvage, not enemy.hatchling)


func launch(origin: Vector2, target: Enemy, source: Turret = null) -> void:
    if not is_instance_valid(target) or target.hp == 0:
        return
    var gun := source if source else turret
    # Match the orthographic muzzle in screen space without changing flight time.
    var barrel := Vector2(gun.aim.x, gun.aim.y * 2.0).normalized()
    var mount_height := 35.0 if source else Models.SHIP_MOUNT + Models.SHIP_BARREL
    var muzzle := gun.position + Vector2(barrel.x * 36, barrel.y * 18 - mount_height * 0.866)
    if gun.shot_count != gun.last_report:
        gun.extra_critical = crit_chance > 0 and randf() < crit_chance
        gun.last_report = gun.shot_count
        fx.muzzle(muzzle, gun.aim, int(gun.spec.kind) if gun.spec else -1,
            gun.tint() if gun.spec else Color("58faff"), gun.critical_volley(), gun.level if gun.spec else 1, int(gun.form))
        if source and source.form != Form.NONE and hybrid_period and source.shot_count % hybrid_period == 0:
            _hybrid(muzzle,target,source.slot)
            if hybrid_chain:
                var other := Special.next_target(target.position,enemies,[target],145)
                if other:
                    _hybrid(target.position,other,source.slot)
    if source and source.spec.kind >= Turret.Spec.Kind.GRAVITY:
        advanced.fire(source,muzzle,target,enemies,fields,feedback,skills,crit_bonus)
        return
    if source and Special.instant(source):
        Special.fire(source, muzzle, target, enemies, skills, feedback, fields)
        return
    var shot := PROJECTILE_SCENE.instantiate() as Projectile
    shot.position = origin
    shot.target = target
    shot.source = source
    shot.critical = gun.critical_volley()
    shot.crit_bonus = crit_bonus
    shot.visual_offset = muzzle - origin + Vector2(0, 16)
    if source and source.spec:
        shot.tint = source.tint()
        shot.form = source.form
    shots.append(shot)
    shot_layer.add_child(shot)
    if source and source.spec.kind == Turret.Spec.Kind.GUN and "scatter" in skills:
        var left := 2
        for other in enemies:
            var axis := other.position - origin
            if other != target and axis.length() <= 150 and axis.normalized().dot(gun.aim) >= 0.72:
                var pellet := PROJECTILE_SCENE.instantiate() as Projectile
                pellet.position = origin
                pellet.source = source
                pellet.target = other
                pellet.tint = Color("ffc06c")
                shots.append(pellet)
                shot_layer.add_child(pellet)
                left -= 1
                if left == 0:
                    break


func _hybrid(origin: Vector2, target: Enemy, slot: int) -> void:
    feedback.beam(origin,target.position,Color("ff833c") if hybrid_heat else Color("5cefff"))
    if hybrid_heat:
        target.ignite(2.5,2,slot)
    else:
        target.chill(2.5)


func pulse() -> void:
    var radius := 800.0 if "nova" in skills else Synergies.PULSE_RADIUS
    _area(reactor.position, radius, 3, 5.0 if "icewave" in skills else 0.0, null, true)
    _effect(reactor.position, radius, 2)


func _area(center: Vector2, radius: float, damage: int, slow: float, exclude: Enemy = null, cold: bool = false, slot: int = -1) -> void:
    for i in range(enemies.size() - 1, -1, -1):
        var enemy := enemies[i]
        if enemy != exclude and enemy.position.distance_squared_to(center) <= radius * radius:
            if cold and slow > 0:
                enemy.chill(slow)
            else:
                enemy.slow = maxf(enemy.slow, slow)
            if damage > 0:
                enemy.take_damage(damage, false, 0, slot)


func _impact(shot: Projectile) -> void:
    var tower := shot.source
    if not tower and "pierce" in skills:
        var axis := reactor.position.direction_to(shot.position)
        var victim: Enemy
        var distance := 180.0
        for other in enemies:
            var offset := other.position - shot.position
            var forward := offset.dot(axis)
            if forward > 0 and forward < distance and absf(offset.cross(axis)) < 22:
                victim = other
                distance = forward
        if victim:
            feedback.beam(shot.position, victim.position, Color("7dfaff"))
            victim.take_damage(current_damage)
    if "bounce" in skills and (not tower or tower.spec.kind == Turret.Spec.Kind.GUN):
        var start := tower.position if tower else reactor.position
        support.bounce(shot.position, start, tower.power() if tower else current_damage, tower.slot if tower else -1, shot.target.get_instance_id())
    var fragments := tower != null and tower.spec.kind in [Turret.Spec.Kind.GUN, Turret.Spec.Kind.SNIPER] and "shrapnel" in skills
    if tower and tower.spec.kind == Turret.Spec.Kind.MORTAR:
        synergies.mortar(shot.position, tower.get_instance_id())
    if shot.form != Form.NONE:
        Impacts.apply(shot, enemies, skills, fields, feedback, reactor.position)
    if tower and tower.spec and tower.spec.splash > 0.0:
        var spec := tower.spec
        var radius := spec.splash * (1.5 if "fuse" in skills else 1.0)
        _area(shot.position, radius, spec.power + tower.level - 1, spec.chill, shot.target, true, tower.slot)
        if spec.kind == Turret.Spec.Kind.MORTAR:
            fx.explode(shot.position, 0, radius)
        else:
            _effect(shot.position, radius, 2)
    elif shot.form in [Form.BURST, Form.WARHEAD, Form.PLASMA]:
        var radius := 105.0 if shot.form == Form.WARHEAD else 65.0
        var splash := 6 if shot.form == Form.WARHEAD else (3 if shot.form == Form.PLASMA else 2)
        _area(shot.position, radius, splash, 0, shot.target, false, tower.slot)
        if fragments:
            _area(shot.position, 70, 2, 0, shot.target, false, tower.slot)
        if shot.form == Form.WARHEAD:
            fx.explode(shot.position, 0, radius)
        else:
            _effect(shot.position, radius, 1 if shot.form == Form.PLASMA else -1)
    elif fragments:
        _area(shot.position, 70, 2, 0, shot.target, false, tower.slot)
        _effect(shot.position, 70, -1)
    elif not tower and "blast" in skills:
        _area(shot.position, 65, 1, 0.0, shot.target)
        _effect(shot.position, 65, -1)
    else:
        _effect(shot.position, 15, 2)


func advance(delta: float, damage: int) -> void:
    current_damage = damage
    feedback.boss_visible = boss != null
    feedback.advance(delta)
    reactions.advance(delta)
    fx.advance(delta)
    position = fx.offset
    synergies.advance(delta)
    if signals_log.discharge(delta):
        reactor.take_damage(3)
        fx.explode(reactor.position, 0, 360)
        for i in range(enemies.size() - 1, -1, -1):
            feedback.beam(enemies[i].position - Vector2(30, 95), enemies[i].position, Color("7ae3ff"))
            enemies[i].take_damage(9)
    encounters.advance(delta, boss, defenses, reactor, feedback)
    chain.advance(delta, enemies)
    fields.advance(delta, enemies, reactor.position)
    advanced.advance(delta,enemies,feedback)
    for i in range(effects.size() - 1, -1, -1):
        effects[i].w += delta * 4.0
        if effects[i].w >= 1.0:
            effects.remove_at(i)
            colors.remove_at(i)
    var movement := signals_log.movement() * movement_scale
    for i in range(enemies.size() - 1, -1, -1):
        enemies[i].advance(delta, reactor, movement)
    support.advance(delta, enemies, skills, feedback, fx)
    var boost := fire_rate()
    turret.advance(delta * boost, enemies)
    for tower in defenses.slots:
        if tower:
            if tower.jam > 0:
                tower.flash = 0
                continue
            tower.advance(delta * boost, enemies)
    for i in range(shots.size() - 1, -1, -1):
        var shot := shots[i]
        if shot.advance(delta, damage, skills):
            if shot.impact:
                _impact(shot)
                if shot.form == Form.SEEKER and Impacts.retarget(shot, enemies, skills):
                    continue
            shots.remove_at(i)
            shot.free()
    synergies.resolve(enemies)
    queue_redraw()


func _spawn_position() -> Vector2:
    var side := randi() % 4
    match side:
        0: return Vector2(randf_range(250, 1030), 121)
        1: return Vector2(1080, randf_range(180, 590))
        2: return Vector2(randf_range(250, 1030), 590)
        3: return Vector2(200, randf_range(180, 590))
    return Vector2.ZERO


# Pack short-lived rings as position, radius and age. Keep lights out of the hot path.
func _effect(point: Vector2, radius: float, kind: int) -> void:
    if effects.size() >= 80:
        return
    effects.append(Vector4(point.x, point.y - 14, radius, 0.0))
    colors.append(Color("8afa42") if kind == 1 else (Color("55faff") if kind == 2 else Color("ff8549")))


func _draw() -> void:
    if preview >= 0:
        var weapon := turret if preview == Defenses.PADS.size() else defenses.slots[preview]
        if weapon:
            var color := weapon.tint() if weapon.spec else Color("75ffe6")
            draw_circle(weapon.position, weapon.attack_range, Color(color, 0.045))
            draw_arc(weapon.position, weapon.attack_range, 0, TAU, 96, Color(color, 0.7), 1.5, true)
    for i in effects.size():
        var ring := effects[i]
        var p := Vector2(ring.x, ring.y)
        var color := Color(colors[i], 1.0 - ring.w)
        var r := ring.z * (0.15 + 0.85 * ring.w)
        draw_arc(p, r, 0, TAU, 30, color, 3.0, true)
        for j in 7:
            var d := Vector2.from_angle(j * TAU / 7)
            draw_line(p + d * r, p + d * (r + 9), color, 2.5)
