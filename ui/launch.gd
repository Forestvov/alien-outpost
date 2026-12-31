extends Node

const Session := preload("res://scripts/expedition.gd")
const Game := preload("res://expedition.tscn")
const UI := preload("res://ui/palette.gd")
const Deck := preload("res://ui/flight_deck.gd")
const Courier := preload("res://visuals/courier.gd")
const Ink := preload("res://visuals/ink.gd")
const Moon := preload("res://visuals/moon.gd")
const English := preload("res://ui/english.gd")
const PATHS := [Session.Checkpoint.DEFAULT,"user://expedition_2.cfg","user://expedition_3.cfg"]
const SETTINGS := "user://display_v1.cfg"
const LIME := Color("cbff58")
var session: Session
var layer := CanvasLayer.new()
var screen := Control.new()
var settings := ConfigFile.new()
var slot_paths: Array[String] = [PATHS[0],PATHS[1],PATHS[2]]
var settings_path := SETTINGS
var disposable := false
var english := false
var sound := true
var motion := true
var smooth := true
var slots: Array[Button] = []
var hero: MeshInstance3D
var time := 0.0


func _ready() -> void:
    disposable = "--no-profile" in OS.get_cmdline_user_args()
    if disposable:
        slot_paths.fill("")
        settings_path = ""
    layer.layer = 20
    add_child(layer)
    layer.add_child(screen)
    screen.size = Vector2(1280,720)
    if not settings_path.is_empty() and FileAccess.file_exists(settings_path):
        settings.load(settings_path)
    english = settings.get_value("prefs","english",OS.get_locale_language() != "ru") == true
    sound = settings.get_value("prefs","sound",true) == true
    motion = settings.get_value("prefs","motion",true) == true
    smooth = settings.get_value("prefs","smooth",true) == true
    English.install()
    if disposable and "--play" in OS.get_cmdline_user_args():
        TranslationServer.set_locale("en" if english else "ru")
        _start(0)
    else:
        _menu()


func _button(rect: Rect2, text: String, tint: Color, action: Callable) -> Button:
    var button := UI.button(screen,rect,text,tint,action)
    Deck.button(button,tint)
    return button


func _title(rect: Rect2, text: String, pixels: int, tint: Color) -> void:
    var title := UI.label(screen,rect,text,pixels,tint)
    var font := FontVariation.new()
    font.base_font = ThemeDB.fallback_font
    font.variation_embolden = 1.4
    font.variation_transform = Transform2D(Vector2.RIGHT,Vector2(-0.15,1),Vector2.ZERO)
    title.add_theme_font_override("font",font)
    title.add_theme_color_override("font_outline_color",Color("221431"))
    title.add_theme_constant_override("outline_size",10)


func _menu() -> void:
    TranslationServer.set_locale("en" if english else "ru")
    for item in screen.get_children():
        screen.remove_child(item)
        item.queue_free()
    slots.clear()
    layer.show()
    var art := TextureRect.new()
    art.texture = load(Moon.GROUND_ART)
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.size = screen.size
    art.modulate = Color("9878bd")
    screen.add_child(art)
    var panel := Panel.new()
    screen.add_child(panel)
    panel.position = Vector2(679,56)
    panel.size = Vector2(545,610)
    panel.add_theme_stylebox_override("panel",UI.panel(Color("1d142ef7"),Color("aa83df"),26))
    _title(Rect2(113,64,495,119),"ALIEN",102,UI.PAPER)
    _title(Rect2(99,160,590,115),"OUTPOST",99,LIME)
    _preview()
    _title(Rect2(102,594,560,52),"CRASH SITE    /    0.10.8",25,UI.MINT)
    UI.label(screen,Rect2(717,84,465,52),"EXPEDITIONS" if english else "ЭКСПЕДИЦИИ",27,LIME)
    for i in 3:
        var file := Session.Checkpoint.new()
        file.path = slot_paths[i]
        var caption := "New expedition" if english else "Новая экспедиция"
        if file.read():
            caption = ("Prestige %d    /    Trials %d of 3" if english else "Престиж %d    /    Испытания %d из 3") % [
                file.data.get_value("growth","prestige"),file.data.get_value("run","cleared")]
        elif not file.writable:
            caption = "Save unavailable" if english else "Файл недоступен"
        var button := _button(Rect2(717,150+82*i,469,69),"0%d     •     %s" % [i+1,caption],LIME if i == 0 else UI.PAPER,_start.bind(i))
        button.disabled = not file.writable
        slots.append(button)
    UI.label(screen,Rect2(718,403,464,34),"OPTIONS" if english else "НАСТРОЙКИ",16,UI.GOLD)
    var labels := ["English   /   RU" if english else "Русский   /   EN","Sound" if english else "Звук",
        "Animation" if english else "Анимация","MSAA ×2"]
    for i in 4:
        var active: bool = [true,sound,motion,smooth][i]
        var suffix := "" if not i else ("   +" if active else "   −")
        _button(Rect2(718+(i%2)*241,445+int(i/2)*56,228,45),labels[i]+suffix,UI.MINT if active else Color("9587ac"),_toggle.bind(i))
    _button(Rect2(718,581,226,46),"Fullscreen  [F11]" if english else "На весь экран [F11]",UI.GOLD,_fullscreen)
    _button(Rect2(959,581,226,46),"Quit" if english else "Выйти",Deck.CORAL,get_tree().quit)


func _preview() -> void:
    if DisplayServer.get_name() == "headless":
        return
    var frame := SubViewportContainer.new()
    screen.add_child(frame)
    frame.position = Vector2(23,246)
    var view := SubViewport.new()
    view.size = Vector2i(640,354)
    view.transparent_bg = true
    view.own_world_3d = true
    frame.add_child(view)
    view.msaa_3d = Viewport.MSAA_2X if smooth else Viewport.MSAA_DISABLED
    var camera := Camera3D.new()
    view.add_child(camera)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 197
    camera.position = Vector3(300,380,560)
    camera.look_at(Vector3(0,39,0))
    camera.current = true
    Ink.attach(camera)
    hero = MeshInstance3D.new()
    view.add_child(hero)
    hero.mesh = Courier.build(3,3,true,false)
    var gun := MeshInstance3D.new()
    hero.add_child(gun)
    gun.mesh = Session.Arena.Models.gun(-1,1)
    gun.position.y = Session.Arena.Models.SHIP_MOUNT


func _process(delta: float) -> void:
    if not session and is_instance_valid(hero):
        time += delta if motion else 0
        hero.rotation.y = -0.15+0.22*sin(time*0.52)
        hero.position.y = 4*sin(time*1.6)


func _toggle(index: int) -> void:
    match index:
        0: english = not english
        1: sound = not sound
        2: motion = not motion
        3: smooth = not smooth
    _save_settings()
    _menu()


func _save_settings() -> void:
    if settings_path.is_empty():
        return
    for key: String in ["english","sound","motion","smooth"]:
        settings.set_value("prefs",key,get(key))
    settings.save(settings_path)


func _start(index: int) -> void:
    if session or index < 0 or index >= PATHS.size():
        return
    layer.hide()
    hero = null
    for item in screen.get_children():
        item.queue_free()
    slots.clear()
    session = Game.instantiate() as Session
    session.checkpoint.path = slot_paths[index]
    add_child(session)
    get_viewport().msaa_3d = Viewport.MSAA_2X if smooth else Viewport.MSAA_DISABLED
    if not sound:
        session._toggle_sound()
    if not motion:
        session._toggle_motion()


func _return() -> void:
    if not session or session._paused():
        return
    if session.trials.mode != session.Mode.FARM:
        session.hud.show_status("Finish the trial first" if english else "Сначала заверши испытание",true)
        return
    session._save()
    if not session.checkpoint.writable or not session.saved:
        return
    sound = session.arena.fx.sound.enabled
    motion = session.arena.fx.motion
    _save_settings()
    session.queue_free()
    session = null
    _menu()


func _fullscreen() -> void:
    var window := get_window()
    window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN


func _input(event: InputEvent) -> void:
    if not event is InputEventKey or not event.pressed or event.echo:
        return
    if event.physical_keycode == KEY_F11:
        _fullscreen()
    elif session and event.physical_keycode == KEY_ESCAPE and not session._paused():
        get_viewport().set_input_as_handled()
        _return()


func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and session:
        sound = session.arena.fx.sound.enabled
        motion = session.arena.fx.motion
        _save_settings()
