extends RefCounted

# Chart glyphs use local coordinates around the socket center.
const INK := Color("171429")
const WHITE := Color("fff7dc")
const STEEL := Color("827baa")


static func _shape(c: CanvasItem, points: PackedVector2Array, color: Color) -> void:
    c.draw_colored_polygon(points, color)
    points.append(points[0])
    c.draw_polyline(points, INK, 2.3, true)


static func _eye(c: CanvasItem, p: Vector2, radius: float) -> void:
    c.draw_circle(p,radius+2,INK)
    c.draw_circle(p,radius,WHITE)
    c.draw_circle(p+Vector2(2,0),radius*0.65,INK)
    c.draw_circle(p+Vector2(3,-2),radius*0.21,WHITE)


static func _alien(c: CanvasItem, id: String, tint: Color) -> void:
    for side: int in [-1,1]:
        var foot := Vector2(10*side,16)
        c.draw_line(Vector2(5*side,4),foot,tint,6,true)
        c.draw_line(foot,foot+Vector2(6*side,-3),tint,5,true)
        if id in ["runner","medic","blink"]:
            var tip := Vector2(side*13,-18)
            c.draw_line(Vector2.ZERO,tip,tint,3,true)
            c.draw_circle(tip,3,WHITE)
    c.draw_circle(Vector2.ZERO,16,INK)
    c.draw_circle(Vector2.ZERO,14,tint)
    c.draw_circle(Vector2(0,3),11,tint.darkened(0.27))
    if id in ["shell","brood"]:
        _shape(c,[Vector2(-19,1),Vector2(-12,-14),Vector2(0,-20),Vector2(12,-14),Vector2(19,1)],STEEL)
    if id in ["crawler","spitter","elite"]:
        _eye(c,Vector2(0,-3),9)
    else:
        _eye(c,Vector2(-7,-3),5)
        _eye(c,Vector2(6,-4),7)
    c.draw_arc(Vector2(1,2),6,0.55,2.4,8,INK,2.5,true)
    if id == "medic":
        c.draw_line(Vector2(-6,-15),Vector2(6,-15),WHITE,4,true)
        c.draw_line(Vector2(0,-21),Vector2(0,-9),WHITE,4,true)
    elif id == "brood":
        _eye(c,Vector2(12,10),7)
    elif id == "blink":
        c.draw_arc(Vector2.ZERO,21,-1.7,1.3,18,WHITE,3,true)
    elif id == "spitter":
        c.draw_circle(Vector2(14,8),5,WHITE)
        c.draw_circle(Vector2(21,3),3,tint)
    if id == "elite":
        _shape(c,[Vector2(-12,-13),Vector2(-15,-23),Vector2(0,-17),Vector2(15,-23),Vector2(12,-13)],Color.GOLD)


static func draw(c: CanvasItem, id: String, tint: Color) -> void:
    var zero := Vector2.ZERO
    if id.ends_with("_hp") or (id.ends_with("_pay") and id != "bounty_pay"):
        _alien(c,id.get_slice("_",0),tint)
        var p := Vector2(13,12)
        c.draw_circle(p,11,INK)
        if id.ends_with("_hp"):
            c.draw_line(p+Vector2.UP*7,p+Vector2.DOWN*7,WHITE,4,true)
            c.draw_line(p+Vector2.LEFT*7,p+Vector2.RIGHT*7,WHITE,4,true)
        else:
            c.draw_circle(p,7,tint)
            c.draw_circle(p,3,INK)
        return
    if id.ends_with("_pack"):
        _alien(c,id.trim_suffix("_pack"),tint)
        _eye(c,Vector2(14,12),8)
        _eye(c,Vector2(-12,10),6)
        return
    match id:
        "gravity","acid","orbital","hive","bio_gun","quantum":
            var k := ["gravity","acid","orbital","hive","bio_gun","quantum"].find(id)
            var sides := k+3
            for i in sides:
                var axis := Vector2.from_angle(TAU*i/sides-PI*0.5)
                c.draw_line(axis*8,axis*21,tint,3)
                c.draw_circle(axis*19,5,tint)
                c.draw_circle(axis*19,2,WHITE)
            c.draw_circle(zero,11,INK)
            c.draw_arc(zero,10,0,TAU,20,tint,3)
            if k%2:
                _eye(c,zero,8)
            else:
                c.draw_circle(zero,5,WHITE)
        "sprout","geode","beacon":
            _alien(c,{"sprout":"runner","geode":"shell","beacon":"spitter"}[id],Color("ffd660"))
            _shape(c,[Vector2(-9,-16),Vector2(0,-26),Vector2(9,-16),Vector2(0,-7)],WHITE)
        "ship":
            for side: int in [-1,1]:
                var x := side*24
                _shape(c,[Vector2(0,-17),Vector2(x,5),Vector2(x,18),Vector2(0,8)],STEEL)
                c.draw_line(Vector2(side*14,9),Vector2(side*14,22),tint,6,true)
            _shape(c,[Vector2(0,-33),Vector2(11,-8),Vector2(9,17),Vector2(-9,17),Vector2(-11,-8)],WHITE)
            c.draw_circle(Vector2(0,-6),8,INK)
            c.draw_circle(Vector2(0,-6),5,tint)
            c.draw_line(Vector2(0,19),Vector2(0,30),tint,7,true)
        "runner","crawler","shell","medic","brood","blink","spitter","elite":
            _alien(c,id,tint)
        "arc","charge","instability","fusion":
            _shape(c,[Vector2(-1,-22),Vector2(17,-22),Vector2(4,-4),Vector2(16,-4),Vector2(-13,23),Vector2(-5,5),Vector2(-17,5)],tint)
        "cryo","icewave":
            for i in 6:
                var axis := Vector2.from_angle(PI*i/3.0)
                c.draw_line(zero,axis*21,tint,3,true)
                for side: int in [-1,1]:
                    c.draw_line(axis*11,axis*16+axis.orthogonal()*side*6,WHITE,2,true)
        "magnetism","collector":
            c.draw_arc(Vector2(0,2),13,0,PI,20,tint,9,true)
            for x: int in [-13,13]:
                c.draw_line(Vector2(x,3),Vector2(x,-12),tint,9,true)
                c.draw_line(Vector2(x,-11),Vector2(x,-18),WHITE,9,true)
        "bulk":
            _alien(c,"crawler",tint)
            for x: int in [-18,18]:
                c.draw_polyline([Vector2(x-5,-11),Vector2(x,-18),Vector2(x+5,-11)],WHITE,3,true)
        "slots","dock","socket":
            for x: int in [-17,3]:
                for y: int in [-17,3]:
                    c.draw_rect(Rect2(x,y,14,14),tint if x*y > 0 else WHITE,false,3)
        "fire","yield","lethal":
            _shape(c,[Vector2(0,20),Vector2(-15,12),Vector2(-17,-9),Vector2(-9,-5),Vector2(2,-23),Vector2(9,-6),Vector2(14,-12),Vector2(17,9)],tint)
            c.draw_circle(Vector2(0,8),7,WHITE)
        "mirror","disc","orbit_link":
            c.draw_circle(zero,15,tint,false,5,true)
            c.draw_circle(zero,7,WHITE)
            c.draw_line(Vector2(-19,12),Vector2(19,-12),INK,4,true)
        "pierce","bank","hunt":
            c.draw_line(Vector2(-16,17),Vector2(16,-17),WHITE,5,true)
            c.draw_polyline([Vector2(-1,-17),Vector2(16,-17),Vector2(16,0)],tint,6,true)
            if id == "bank":
                c.draw_line(Vector2(-16,17),Vector2(-21,-6),tint,4,true)
        "shield","pulse","nova":
            for r in [5,12,19]:
                c.draw_circle(zero,r,tint if r != 12 else WHITE,false,2.6,true)
        "limit","pack","trade","cargo_hold","broker","fabricator":
            _shape(c,[Vector2(-18,-10),Vector2(0,-19),Vector2(18,-10),Vector2(18,10),Vector2(0,19),Vector2(-18,10)],tint)
            c.draw_polyline([Vector2(-18,-10),zero,Vector2(18,-10)],INK,3,true)
            c.draw_line(zero,Vector2(0,19),INK,3,true)
        "pace","drive","engine","recharge","flux","foundry":
            for i in 2:
                var x := -18+i*17
                c.draw_polyline([Vector2(x,-15),Vector2(x+13,0),Vector2(x,15)],WHITE if i else tint,7,true)
        "plating","lifeline":
            _shape(c,[Vector2(0,-20),Vector2(18,-13),Vector2(14,9),Vector2(0,22),Vector2(-14,9),Vector2(-18,-13)],tint)
            _shape(c,[Vector2(0,-12),Vector2(11,-8),Vector2(8,5),Vector2(0,14)],INK)
        "cannon","mortar","rail","sniper","reactor_gun","scatter":
            c.draw_line(Vector2(-17,16),Vector2(15,16),STEEL,8,true)
            var aim := Vector2(0.85,-0.53) if id != "mortar" else Vector2(0.4,-0.92)
            var at := Vector2(-7,5)
            c.draw_line(at,at+aim*31,INK,19,true)
            c.draw_line(at,at+aim*30,WHITE,12,true)
            c.draw_line(at+aim*21,at+aim*29,tint,17,true)
            c.draw_circle(at,12,INK)
            c.draw_circle(at,9,tint)
            c.draw_circle(at,4,INK)
        "salvage","mill","recycle","bounty_pay","forge","mint":
            for i in 3:
                var p := Vector2(-10+i*8,10-i*9)
                _shape(c,[p+Vector2(-11,-4),p+Vector2(10,-6),p+Vector2(14,3),p+Vector2(-8,6)],tint)
                c.draw_line(p+Vector2(-8,-2),p+Vector2(8,-4),WHITE,2,true)
        "group","wing","double","factory","bot":
            for point: Vector2 in [Vector2(-11,8),Vector2(11,8),Vector2(0,-10)]:
                c.draw_circle(point,10,tint,false,3,true)
                c.draw_circle(point,4,WHITE)
        "culture","bonus","rare","leech","spores","toxin","graft","incubator":
            for side: int in [-1,1]:
                for i in 7:
                    var x := side * 11 * cos(i*PI/3.0)
                    var y := -18+i*6
                    c.draw_line(Vector2(0,y),Vector2(x,y),STEEL,2,true)
                    c.draw_circle(Vector2(x,y),3.7,WHITE if side == 1 else tint)
        "repair_drone","collector_core":
            c.draw_line(Vector2(-17,0),Vector2(17,0),tint,11,true)
            c.draw_line(Vector2(0,-17),Vector2(0,17),tint,11,true)
            c.draw_circle(zero,4,WHITE)
        "fork","salvo","blast","cascade":
            for i in [-1,0,1]:
                var axis := Vector2.UP.rotated(i*0.7)
                c.draw_line(Vector2(0,12),axis*20,tint,4,true)
                c.draw_circle(axis*20,4,WHITE)
        _:
            var count := 4 + id.length() % 5
            c.draw_arc(zero,13,0,TAU,32,tint,3,true)
            c.draw_circle(zero,5,WHITE)
            for i in count:
                var axis := Vector2.from_angle(i*TAU/count)
                c.draw_line(axis*9,axis*21,tint,3,true)
