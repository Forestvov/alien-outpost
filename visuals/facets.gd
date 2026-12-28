extends RefCounted

# Batch hard edges and smooth ellipsoids into one surface per model.
var surface := SurfaceTool.new()


func _init() -> void:
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func finish() -> ArrayMesh:
    var material := ShaderMaterial.new()
    material.shader = preload("res://visuals/regolith.gdshader")
    surface.set_material(material)
    return surface.commit()


func triangle(a: Vector3, b: Vector3, c: Vector3, tint: Color, shade: float = 1.0) -> void:
    var normal := (b - a).cross(c - a)
    if normal.is_zero_approx():
        return
    surface.set_normal(normal.normalized())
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
            shade = clampf(0.98 - 0.085 * cos(a + 0.38) + 0.035 * sin(b), 0.9, 1.0)
        quad(base + Vector3(p.x, 0, p.y), base + Vector3(q.x, 0, q.y),
            base + Vector3(r.x, height, r.y), base + Vector3(s.x, height, s.y), tint, shade)


func drum(base: Vector3, radius: float, top: float, height: float, tint: Color, sides: int = 12) -> void:
    band(base, Vector2.ONE * radius, Vector2.ONE * top, height, tint, sides)
    if top > 0:
        disk(base + Vector3.UP * height, Vector2.ONE * top, tint, sides)


func disk(base: Vector3, radius: Vector2, tint: Color, sides: int = 16) -> void:
    band(base, radius, Vector2.ZERO, 0, tint, sides, false)


func orb(center: Vector3, radii: Vector3, tint: Color, count: int = 10) -> void:
    surface.set_color(tint)
    var rings := 10 if count >= 14 else 6
    var upper: Array[Vector3] = []
    var lower: Array[Vector3] = []
    for i in rings + 1:
        var latitude := PI * (float(i) / rings - 0.5)
        for j in count:
            var u := Vector2.from_angle(j * TAU / count) * cos(latitude)
            upper.append(Vector3(u.x, sin(latitude), u.y))
        if i > 0:
            for j in count:
                var k := (j + 1) % count
                if i > 1:
                    _round_face(center, radii, lower[j], lower[k], upper[k])
                if i < rings:
                    _round_face(center, radii, lower[j], upper[k], upper[j])
        lower = upper
        upper = []


func _round_face(center: Vector3, radii: Vector3, a: Vector3, b: Vector3, c: Vector3) -> void:
    surface.set_normal((a / radii).normalized())
    surface.add_vertex(center + a * radii)
    surface.set_normal((b / radii).normalized())
    surface.add_vertex(center + b * radii)
    surface.set_normal((c / radii).normalized())
    surface.add_vertex(center + c * radii)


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


func tube(center: Vector3, length: float, radius: float, tint: Color) -> void:
    var left := center - Vector3.RIGHT * length * 0.5
    var right := center + Vector3.RIGHT * length * 0.5
    for i in 14:
        var a := Vector2.from_angle(i * TAU / 14) * radius
        var b := Vector2.from_angle((i + 1) * TAU / 14) * radius
        var u := Vector3(0, a.x, a.y)
        var v := Vector3(0, b.x, b.y)
        quad(left + u, left + v, right + v, right + u, tint)
        triangle(left, left + u, left + v, tint)
        triangle(right, right + u, right + v, tint)
