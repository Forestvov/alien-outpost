extends RefCounted

# Batched flat-shaded geometry. Bake the palette into each triangle once.
var surface := SurfaceTool.new()


func _init() -> void:
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func finish() -> ArrayMesh:
    var material := StandardMaterial3D.new()
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.vertex_color_use_as_albedo = true
    material.vertex_color_is_srgb = true
    surface.set_material(material)
    return surface.commit()


func triangle(a: Vector3, b: Vector3, c: Vector3, tint: Color, shade: float = 1.0) -> void:
    surface.set_color(Color(tint.r * shade, tint.g * shade, tint.b * shade))
    surface.add_vertex(a)
    surface.add_vertex(b)
    surface.add_vertex(c)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, shade: float = 1.0) -> void:
    triangle(a, b, c, tint, shade)
    triangle(a, c, d, tint, shade)


func band(base: Vector3, low: Vector2, high: Vector2, height: float, tint: Color,
        sides: int = 12, lit: bool = true, drift: Vector2 = Vector2.ZERO) -> void:
    for i in sides:
        var a := TAU * i / sides
        var b := TAU * (i + 1) / sides
        var u := Vector2.from_angle(a)
        var v := Vector2.from_angle(b)
        var p := u * low
        var q := v * low
        var r := v * high + drift
        var s := u * high + drift
        var shade := 1.0
        if lit:
            shade = clampf(0.75 - 0.24 * cos(a + 0.38) + 0.09 * sin(b), 0.48, 1.0)
        quad(base + Vector3(p.x, 0, p.y), base + Vector3(q.x, 0, q.y),
            base + Vector3(r.x, height, r.y), base + Vector3(s.x, height, s.y), tint, shade)


func drum(base: Vector3, radius: float, top: float, height: float, tint: Color, sides: int = 12) -> void:
    band(base, Vector2.ONE * radius, Vector2.ONE * top, height, tint, sides)
    if top > 0:
        disk(base + Vector3.UP * height, Vector2.ONE * top, tint, sides)


func disk(base: Vector3, radius: Vector2, tint: Color, sides: int = 16) -> void:
    band(base, radius, Vector2.ZERO, 0, tint, sides, false)


func orb(center: Vector3, radii: Vector3, tint: Color, count: int = 10) -> void:
    var r := Vector2(radii.x, radii.z)
    for i in 6:
        var a := PI * (float(i) / 6.0 - 0.5)
        var b := a + PI / 6.0
        var shade := 0.67 + 0.33 * float(i) / 5.0
        band(center + Vector3.UP * radii.y * sin(a), r * cos(a), r * cos(b),
            radii.y * (sin(b) - sin(a)), tint.darkened(1.0 - shade), count, i < 5)


func box(center: Vector3, size: Vector3, tint: Color, yaw: float = 0.0) -> void:
    var x := Vector3.RIGHT.rotated(Vector3.UP, yaw) * size.x * 0.5
    var y := Vector3.UP * size.y * 0.5
    var z := Vector3.BACK.rotated(Vector3.UP, yaw) * size.z * 0.5
    var a := center - x - z
    var b := center + x - z
    var c := center + x + z
    var d := center - x + z
    quad(a + y, b + y, c + y, d + y, tint)
    quad(d - y, c - y, c + y, d + y, tint, 0.75)
    quad(b - y, c - y, c + y, b + y, tint, 0.53)
    quad(a - y, b - y, b + y, a + y, tint, 0.55)
    quad(d - y, a - y, a + y, d + y, tint, 0.86)
