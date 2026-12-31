extends Node2D

const Tower := preload("res://combat/turret.gd")
const Enemy := preload("res://combat/enemy.gd")
const Fields := preload("res://combat/fields.gd")
const Feedback := preload("res://combat/feedback.gd")
const Special := preload("res://combat/special_fire.gd")
const Kind := Tower.Spec.Kind
const Form := Tower.Form

class Flight:
    var center: Vector2
    var slot: int
    var form: Form
    var tint: Color
    var power: int
    var critical: bool
    var age := 0.0
    var next := 0.0
    var ticks := 0
    var origin: Vector2
    var infected: Array[Enemy] = []

var flights: Array[Flight] = []


func clear() -> void:
    flights.clear()
    queue_redraw()


func fire(gun: Tower, muzzle: Vector2, target: Enemy, enemies: Array[Enemy], fields: Fields,
        feedback: Feedback, skills: Array[String], bonus: int) -> void:
    var form := gun.form
    var point := target.position
    var crit := gun.critical_volley()
    var power := gun.power() + (bonus if crit else 0)
    var amount := target.direct_damage(power,skills)
    var damage := power * (2 if crit else 1)
    var tint := gun.tint()
    var slot := gun.slot
    if gun.spec.kind != Kind.HIVE:
        feedback.beam(muzzle,point,tint)
    match gun.spec.kind:
        Kind.GRAVITY:
            fields.add(Form.GRAVITY,point,164 if form == Form.TIDAL else 112,2.0 if form == Form.TIDAL else 1.15)
            if form == Form.CRUSH:
                fields.add(Form.CLUSTER,point,82,1.0,0,12,Vector2.ZERO,0,slot)
        Kind.ACID:
            fields.add(Form.SLUDGE if form != Form.SOLVENT else form,point,96 if form == Form.SLUDGE else 72,
                3.0 if form == Form.SLUDGE else 2.0,0.5,4 if form == Form.SOLVENT else 2,Vector2.ZERO,int(form == Form.SLUDGE),slot)
        Kind.ORBITAL:
            var axis := gun.position.direction_to(point)
            if axis.is_zero_approx():
                axis = Vector2.RIGHT
            for i in (2 if form == Form.CROSS else 1):
                var reach := (axis if not i else axis.orthogonal()) * 1200
                fields.add(Form.LASER,point-reach,9 if form == Form.FOCUS else 19,0.46,0.2,
                    damage * (2 if form == Form.FOCUS else 1),point+reach,0,slot)
        Kind.HIVE, Kind.BIO_GUN:
            var f := Flight.new()
            f.origin = gun.position
            f.center = point
            f.slot = slot
            f.form = form
            f.tint = tint
            f.critical = crit
            f.power = power
            if gun.spec.kind == Kind.BIO_GUN:
                f.infected.append(target)
                f.next = 0.32
            flights.append(f)
            if gun.spec.kind == Kind.HIVE:
                return
        Kind.QUANTUM:
            var used: Array[Enemy] = []
            var next := target
            for i in (8 if form == Form.RIFT else 4):
                if not next:
                    break
                feedback.beam(point,next.position,tint)
                point = next.position
                used.append(next)
                fields.add(Form.CLUSTER,point,78 if form == Form.COLLAPSE else 46,0.12*(i+1),0,damage,Vector2.ZERO,0,slot)
                next = Special.next_target(point,enemies,used,165)
    target.take_damage(amount,crit,0,slot)


func _orbit(f: Flight, i: int) -> Vector2:
    var count := 4 if f.form == Form.SWARM else 2
    return f.origin + (f.center-f.origin).limit_length(176) * minf(f.age*3,1.0) + Vector2.from_angle(i*TAU/count + f.age*4)*32


func advance(delta: float, enemies: Array[Enemy], feedback: Feedback) -> void:
    if flights.is_empty():
        return
    for f in flights:
        f.age += delta
        while f.age >= f.next and f.ticks < 3:
            f.ticks += 1
            f.next += 0.4
            if f.infected.is_empty():
                for i in (4 if f.form == Form.SWARM else 2):
                    var start := _orbit(f,i)
                    var victim := Special.next_target(start,enemies,[],194)
                    if victim:
                        feedback.beam(start,victim.position,f.tint)
                        victim.take_damage(f.power * (2 if f.form == Form.STINGER else 1),f.critical,0,f.slot)
            else:
                # A dead host can leave one last transmission at its last location.
                if is_instance_valid(f.infected.back()):
                    f.center = f.infected[-1].position
                for i in (3 if f.form == Form.PLAGUE else 1):
                    var other := Special.next_target(f.center,enemies,f.infected,108)
                    if other:
                        feedback.beam(f.center,other.position,f.tint)
                        f.center = other.position
                        f.infected.append(other)
                for host in f.infected:
                    if is_instance_valid(host) and host.hp > 0:
                        host.take_damage(f.power * (2 if f.form == Form.FEVER else 1),false,0,f.slot)
    for i in range(flights.size()-1,-1,-1):
        if flights[i].age >= 1.25:
            flights.remove_at(i)
    queue_redraw()


func _draw() -> void:
    for f in flights:
        if f.infected.is_empty():
            for i in (4 if f.form == Form.SWARM else 2):
                var p := _orbit(f,i) + Vector2.UP*17
                draw_line(p-Vector2(12,0),p+Vector2(12,0),Color("211732"),5)
                draw_circle(p,8,Color("211732"))
                draw_circle(p,5,f.tint)
                draw_circle(p+Vector2.UP*2,2,Color.WHITE)
        else:
            for host in f.infected:
                if is_instance_valid(host) and host.hp > 0:
                    draw_arc(host.position,18,0,TAU,18,f.tint,2)
