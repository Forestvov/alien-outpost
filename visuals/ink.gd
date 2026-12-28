extends RefCounted

static func attach(camera: Camera3D) -> void:
    var face := QuadMesh.new()
    face.size = Vector2(2, 2)
    var ink := ShaderMaterial.new()
    ink.shader = preload("res://visuals/ink.gdshader")
    ink.set_shader_parameter("span", camera.far - camera.near)
    face.material = ink
    var overlay := MeshInstance3D.new()
    overlay.mesh = face
    overlay.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    overlay.position.z = -1
    camera.add_child(overlay)
