extends Node3D

const Geo := preload("res://visuals/facets.gd")
const INK := Color("311e40")
var flora: Array[MeshInstance3D] = []
var stage := 0
var ruins := MeshInstance3D.new()
var soil := MeshInstance3D.new()


func _ready() -> void:
    add_child(soil)
    add_child(ruins)
    var g := Geo.new()
    for pos: Vector2 in [Vector2(-331,-426),Vector2(350,392),Vector2(-398,128),Vector2(227,-380),Vector2(135,465)]:
        var p := Vector3(pos.x,-1.7,pos.y)
        g.disk(p,Vector2(42,33),Color("ae7091"))
        g.disk(p+Vector3(0,0.12,-4),Vector2(38,30),Color("56314f"))
        g.disk(p+Vector3(3,0.24,2),Vector2(31,22),Color("754665"))
        for j in 6:
            var offset := Vector2.from_angle(2.4*j)*Vector2(46,34)
            var r := 3+j%3*3
            g.drum(p+Vector3(offset.x,0,offset.y),r,r*0.68,r,Color("98628b"),5)
    # Broken geodes and bioluminescent moss around the crater lip.
    for i in 24:
        var a := i*2.4
        var p := Vector3(cos(a)*(460+i%5*11),0,sin(a)*(522+i%4*22))
        g.disk(p,Vector2(12+i%7,10),Color("472953"))
        for j in 3:
            var base := p+Vector3(j*7-7,1,sin(a+j)*5)
            var h := 6.0+fmod(i*13.0+j*7.0,13.0)
            var drift := Vector2((j-1)*5,sin(a)*3)
            g.band(base,Vector2.ONE*5,Vector2.ONE*3,h,Color("43668a"),5,true,drift)
            g.band(base+Vector3(drift.x,h,drift.y),Vector2.ONE*3,Vector2.ZERO,5,Color("6bfadd"),5)
    soil.mesh = g.finish()
    var sprig := Geo.new()
    for side: int in [-1,0,1]:
        var base := Vector3(side*9,0,0)
        var h := 42 if not side else 26
        sprig.band(base,Vector2.ONE*4,Vector2.ONE*2,h,INK,7,true,Vector2(side*6,0))
        var tip := base+Vector3(side*6,h,0)
        sprig.orb(tip,Vector3(10,14,9),Color("683481"))
        sprig.orb(tip+Vector3.UP*4,Vector3(8,11,8),Color("ed68be"))
        sprig.orb(tip+Vector3(2,7,5),Vector3.ONE*4,Color("e7ff63"))
    var mesh := sprig.finish()
    for i in 12:
        var plant := MeshInstance3D.new()
        plant.mesh = mesh
        add_child(plant)
        plant.position = Vector3((435+24*sin(i*8))*(1 if i%2 else -1),0,-409+int(i/2)*164)
        flora.append(plant)
    refit(0)


func refit(rank: int) -> void:
    stage = rank
    var g := Geo.new()
    for i in 5+rank*3:
        var dir := Vector2.from_angle(i*2.4)
        var p := Vector3(dir.x,0,dir.y)*(125+(i%3)*15)
        var color := Color("643f61") if i < 5 else Color("57ffe1")
        g.box(p,Vector3(14,3,7),color,i*1.1)
        if i >= 5:
            g.drum(p,6,2,10+rank*2,color,5)
    ruins.mesh = g.finish()


func animate(t: float) -> void:
    for i in flora.size():
        flora[i].rotation.z = 0.13*sin(t*1.8+i*2.6)
        flora[i].scale = Vector3.ONE*(0.62+0.07*stage+0.17*cos(i*5)+0.04*sin(t*2+i))
