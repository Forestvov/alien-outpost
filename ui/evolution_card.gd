extends Button

const Turret := preload("res://combat/turret.gd")
const UI := preload("res://ui/palette.gd")
const Ink := preload("res://visuals/ink.gd")
const Models := preload("res://visuals/models.gd")
const Evolution := preload("res://data/defenses/evolution.gd")
var heading: Label
var details: Label
var action: Label
var view: SubViewport
var gun: MeshInstance3D
var mount: MeshInstance3D
var model_key := -1


func _ready() -> void:
    focus_mode = Control.FOCUS_NONE
    size = Vector2(399, 306)
    heading = UI.label(self, Rect2(6, 8, 387, 36), "", 21, UI.PAPER)
    details = UI.label(self, Rect2(17, 170, 365, 82), "", 16, UI.PAPER)
    details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    action = UI.label(self, Rect2(10, 258, 379, 35), "", 17, UI.MINT)
    for label: Label in [heading, details, action]:
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    if DisplayServer.get_name() == "headless":
        return
    var frame := SubViewportContainer.new()
    frame.position = Vector2(87, 42)
    frame.size = Vector2(225, 133)
    frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(frame)
    view = SubViewport.new()
    view.size = Vector2i(225, 133)
    view.own_world_3d = true
    view.transparent_bg = true
    view.msaa_3d = Viewport.MSAA_2X
    frame.add_child(view)
    view.render_target_update_mode = SubViewport.UPDATE_DISABLED
    var camera := Camera3D.new()
    view.add_child(camera)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 85
    camera.position = Vector3(101, 146, 174)
    camera.look_at(Vector3(7, 29, 0))
    camera.current = true
    Ink.attach(camera)
    gun = MeshInstance3D.new()
    mount = MeshInstance3D.new()
    view.add_child(gun)
    view.add_child(mount)


func present(kind: int, branch: int) -> void:
    disabled = false
    var form: Evolution.Form = Evolution.PAIRS[kind][branch]
    var color: Color = Evolution.COLORS[form]
    heading.text = tr(Evolution.TITLES[form])
    details.text = tr(Evolution.DETAILS[form])
    action.text = tr("ВЫБРАТЬ   •   %s") % ("A" if branch == 0 else "B")
    action.add_theme_color_override("font_color", color)
    UI.paint(self, color, false)
    add_theme_stylebox_override("hover", UI.panel(UI.INK.lerp(color, 0.26), color, 12))
    add_theme_stylebox_override("pressed", UI.panel(UI.INK.lerp(color, 0.34), UI.PAPER, 12))
    _model(kind, 3, form)


func preview(tower: Turret, grade: int, rate: float) -> void:
    disabled = true
    var tint := tower.tint()
    add_theme_stylebox_override("disabled", UI.panel(UI.INK.lerp(tint, 0.08), tint, 12))
    heading.text = "%s   •   %s" % [tr(tower.title()), tower.GRADES[grade]]
    var next := grade != tower.level
    details.text = tr("Урон %d    /    Интервал %.2f с") % [
        tower.power(tower.form, grade), tower.interval(grade) / (tower.haste * rate)]
    if grade == tower.EVOLUTION_LEVEL and next:
        details.text += "\n" + tr("Затем выбери одну из двух специализаций")
    elif tower.form:
        details.text += "\n" + tr("Ветка %s") % ("A" if tower.form == Evolution.PAIRS[tower.spec.kind][0] else "B")
    action.text = tr("СЛЕДУЮЩИЙ УРОВЕНЬ") if next else tr("УСТАНОВЛЕНО")
    action.add_theme_color_override("font_color", tint)
    _model(tower.spec.kind, grade, tower.form)


func _model(kind: int, grade: int, form: Evolution.Form) -> void:
    var key := (kind + 1) * 10 + grade + 100 * form
    if view and key != model_key:
        gun.mesh = Models.gun(kind, grade, false, form)
        mount.mesh = Models.gun(kind, grade, true, form)
        view.render_target_update_mode = SubViewport.UPDATE_ONCE
    model_key = key
