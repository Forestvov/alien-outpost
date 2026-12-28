extends RefCounted

const Geometry := preload("res://visuals/facets.gd")
const GROUND_ART := "res://visuals/crater.png"
const INK := Color("271930")
const BRASS := Color("ffb747")
const STRIP := Color("6bffe1")
var geo := Geometry.new()


static func ground() -> MeshInstance3D:
    # Overscan the illustrated ground for the camera kick. Z projects at 1:2.
    var plane := PlaneMesh.new()
    plane.size = Vector2(1312, 1476)
    var paint := StandardMaterial3D.new()
    paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    # A source checkout may launch before the editor has imported the PNG.
    if FileAccess.file_exists(GROUND_ART) and not DirAccess.dir_exists_absolute("res://.godot/imported"):
        var image := Image.new()
        if image.load_png_from_buffer(FileAccess.get_file_as_bytes(GROUND_ART)) == OK:
            paint.albedo_texture = ImageTexture.create_from_image(image)
    else:
        paint.albedo_texture = load(GROUND_ART) as Texture2D
    paint.albedo_color = Color("efe7ff")
    plane.material = paint
    var floor_mesh := MeshInstance3D.new()
    floor_mesh.mesh = plane
    floor_mesh.position.y = -2
    return floor_mesh


func build(pads: Array) -> ArrayMesh:
    # Broken skid trails lead back to the engines.
    for side: int in [-1, 1]:
        var tail := Vector3(-89, -1.6, -62 + side * 46)
        for i in 12:
            var size := 1.0 - i * 0.075
            var point := tail - Vector3(15, 0, 12) * i
            geo.disk(point, Vector2(19, 16) * sqrt(size), Color("714067"), 9)
            geo.disk(point + Vector3(1, 0.2, 1), Vector2(18, 12) * sqrt(size), Color("52335a"), 9)
            if i % 2:
                geo.drum(point + Vector3(-4, 0, 22 * size), 6 * size, 4 * size, 7 * size, Color("cb8296"), 6)
    # The driver is liable for damage to municipal property.
    var post := Vector3(108, 0, -49)
    geo.disk(post, Vector2(14, 8), Color("60365a"))
    geo.band(post, Vector2.ONE * 3.5, Vector2.ONE * 3.5, 43, INK, 8, true, Vector2(13, 0))
    geo.drum(post, 9, 6, 6, Color("9392b4"), 9)
    for i in 3:
        var p := Vector3(-85 - 19 * i, 9, 67 + 22 * sin(4 * i))
        var turn := 0.2 + i * 0.67
        geo.disk(p - Vector3.UP * 9, Vector2(15, 13), Color("614160"))
        geo.box(p, Vector3(20, 17, 18), Color("d28758"), turn)
        geo.box(p, Vector3(6, 18, 19), Color("ffcd82"), turn)
        geo.box(p + Vector3.UP * 9, Vector3(11, 0.7, 7), Color("fff6d2"), turn + 0.25)
    for pad: Vector2 in pads:
        _pad(Vector3(pad.x - 640, 0, (pad.y - 360) * 2))
    return geo.finish()


func _pad(p: Vector3) -> void:
    geo.disk(p + Vector3(4, -1, 5), Vector2(48, 47), Color("60365a"), 24)
    geo.drum(p, 44, 44, 5, INK, 16)
    geo.drum(p + Vector3.UP * 5, 43, 40, 4, Color("a99abe"), 16)
    geo.disk(p + Vector3.UP * 9.3, Vector2.ONE * 35, INK, 20)
    geo.disk(p + Vector3.UP * 9.7, Vector2.ONE * 29, Color("514662"), 20)
    for j in 8:
        var a := j * PI * 0.25
        var center := p + Vector3(38 * cos(a), 10, 38 * sin(a))
        if j % 2 == 0:
            geo.box(center, Vector3(10, 4, 19), INK, -a)
            geo.box(center + Vector3.UP * 2.4, Vector3(5, 1, 13), STRIP, -a)
        else:
            geo.drum(center, 2.5, 2.5, 1, INK, 6)
    for i in 3:
        geo.box(p + Vector3((i - 1) * 10, 10, -20), Vector3(5, 1, 8), BRASS, 0.43)


# Sign face is drawn in its local XZ plane and then tilted toward the camera.
static func parking_sign() -> MeshInstance3D:
    var g := Geometry.new()
    g.drum(Vector3.ZERO, 19, 19, 3, INK, 32)
    g.disk(Vector3.UP * 3.2, Vector2.ONE * 17, Color("f54755"), 32)
    g.disk(Vector3.UP * 3.4, Vector2.ONE * 13, Color("fff3dc"), 32)
    g.box(Vector3(-4, 3.7, 0), Vector3(4, 0.3, 18), INK)
    g.disk(Vector3(0, 4, -3), Vector2(7, 6), INK)
    g.disk(Vector3(0, 4.2, -3), Vector2(3, 2.5), Color("fff3dc"))
    g.box(Vector3.UP * 4.6, Vector3(33, 0.4, 4), Color("f54755"), -0.75)
    var sign := MeshInstance3D.new()
    sign.mesh = g.finish()
    sign.position = Vector3(121, 43, -49)
    sign.rotation.x = PI / 3
    sign.rotate_object_local(Vector3.UP, -0.22)
    return sign
