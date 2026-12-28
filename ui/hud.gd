extends CanvasLayer

const Turret := preload("res://combat/turret.gd")
const RunState := preload("res://run/run_state.gd")

const Defenses := preload("res://run/defenses.gd")
const Deck := preload("res://ui/flight_deck.gd")
const UI := preload("res://ui/palette.gd")
const Build := preload("res://ui/build_menu.gd")
const ResearchTree := preload("res://ui/research_tree.gd")
signal guide_requested
signal sound_requested
signal motion_requested
signal lab_requested
signal modules_requested
signal lure_requested
signal research_requested
signal pad_requested(index: int)
signal pulse_requested
signal upgrade_requested(upgrade: RunState.Upgrade)
signal restart_requested

const Laboratory := preload("res://ui/laboratory.gd")
const ModulePick := preload("res://ui/module_pick.gd")
const SynergyGuide := preload("res://ui/synergy_guide.gd")
var guide := SynergyGuide.new()
var guide_button: Button
var lab := Laboratory.new()
var pick := ModulePick.new()
var charge: Array[ColorRect] = []
var sound: Button
var motion: Button
var lure: Button
var modules: Button
var lab_button: Button
var pads: Array[Button] = []
var results: Panel
var summary: Label
var boss_bar: ProgressBar
var boss_title: Label
@onready var builder: Build = $Build
@onready var research: ResearchTree = $ResearchTree
@onready var damage_button: Button = %BuyDamage
@onready var range_button: Button = %BuyRange
@onready var restart_button: Button = %Restart
@onready var status_label: Label = %Status
@onready var health_meter: ProgressBar = %Meter


func _ready() -> void:
    _create_controls()
    lab_button = UI.button($Layout, Rect2(20, 67, 174, 36), "Лаборатория [B]", UI.MINT, func() -> void: lab_requested.emit())
    modules = UI.button($Layout, Rect2(20, 111, 174, 36), "Модули [M]", UI.GOLD, func() -> void: modules_requested.emit())
    lure = UI.button($Layout, Rect2(1084, 67, 176, 36), "Приманка [R]", Color("ff99aa"), func() -> void: lure_requested.emit())
    guide_button = UI.button($Layout, Rect2(20, 155, 174, 36), "Синергии [C]", Color("c9a4ff"), guide_requested.emit)
    sound = UI.button($Layout, Rect2(1084, 111, 84, 32), "", UI.PAPER, sound_requested.emit)
    motion = UI.button($Layout, Rect2(1174, 111, 86, 32), "", UI.PAPER, motion_requested.emit)
    $Layout/Stats.add_theme_stylebox_override("panel", Deck.panel())
    $Layout/Actions.add_theme_stylebox_override("panel", Deck.panel())
    var title: Label = $Layout/Stats/Row/Title
    var wordmark := FontVariation.new()
    wordmark.base_font = ThemeDB.fallback_font
    wordmark.variation_embolden = 1.1
    wordmark.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-0.15, 1), Vector2.ZERO)
    title.add_theme_font_override("font", wordmark)
    title.add_theme_color_override("font_color", Deck.LIME)
    var emblem: Control = $Layout/Stats/Row/Emblem
    emblem.draw.connect(Deck.emblem.bind(emblem))
    Deck.shortcut(lab_button, UI.MINT, Deck.Symbol.FLASK)
    Deck.shortcut(modules, UI.GOLD, Deck.Symbol.CHIP)
    Deck.shortcut(guide_button, Color("d1afff"), Deck.Symbol.LINK)
    Deck.shortcut(lure, Color("ff97ac"), Deck.Symbol.BAIT)
    Deck.button(%Research, Deck.LIME, false)
    for action: Button in [damage_button, range_button, %Pulse, restart_button]:
        Deck.button(action, Deck.CREAM if action != restart_button else Deck.LIME, false)
    sound.tooltip_text = tr("Звуки боя [S]")
    motion.tooltip_text = tr("Тряска камеры [V]")
    %Damage.mouse_filter = Control.MOUSE_FILTER_PASS
    %Damage.tooltip_text = tr("Розовая шкала — следующий залп корабля критический.\nКаждое орудие наносит двойной прямой урон раз в шесть залпов.\nКритическое убийство вызывает цепной взрыв.")
    for i in Turret.CRIT_PERIOD - 1:
        var segment := ColorRect.new()
        segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
        segment.position = Vector2(16 * i, 34)
        segment.size = Vector2(13, 3)
        %Damage.add_child(segment)
        charge.append(segment)
    add_child(lab)
    add_child(pick)
    add_child(guide)
    damage_button.pressed.connect(upgrade_requested.emit.bind(RunState.Upgrade.DAMAGE))
    range_button.pressed.connect(upgrade_requested.emit.bind(RunState.Upgrade.RANGE))
    restart_button.pressed.connect(restart_requested.emit)


func display_charge(volleys: int) -> void:
    var count := volleys % Turret.CRIT_PERIOD
    var tint := Color("ff5685") if count == charge.size() else UI.GOLD
    for i in charge.size():
        charge[i].color = tint if i < count else Color("423853")


func display_options(audio_enabled: bool, motion_enabled: bool) -> void:
    sound.text = tr("Звук +") if audio_enabled else tr("Звук −")
    motion.text = tr("Тряска +") if motion_enabled else tr("Тряска −")
    Deck.button(sound, UI.MINT if audio_enabled else Deck.CREAM)
    Deck.button(motion, UI.MINT if motion_enabled else Deck.CREAM)


func display_run(state: RunState) -> void:
    %Credits.text = tr("Лом  %d") % state.credits
    %Wave.text = tr("Волна %d   %d/%d") % [state.wave, state.kills, state.wave * 8]
    %Damage.text = tr("Урон  %d") % state.turret_damage
    %Range.text = tr("Дальность  %d") % int(state.turret_range)
    damage_button.text = tr("Улучшить урон (%d)") % state.price(RunState.Upgrade.DAMAGE)
    range_button.text = tr("Увеличить дальность (%d)") % state.price(RunState.Upgrade.RANGE)
    damage_button.disabled = state.game_over
    range_button.disabled = state.game_over
    restart_button.visible = state.game_over
    results.visible = state.game_over
    modules.visible = not state.game_over
    lure.visible = not state.game_over
    %Pulse.visible = not state.game_over and "pulse" in state.programs
    for pad in pads:
        pad.visible = not state.game_over


func display_health(hp: int, maximum: int) -> void:
    %Health.text = tr("Корпус  %d / %d") % [hp, maximum]
    health_meter.max_value = maximum
    health_meter.value = hp


func show_status(message: String, warning: bool = false) -> void:
    status_label.text = message
    status_label.modulate = Color(1.0, 0.56, 0.46) if warning else Color.WHITE


func _create_controls() -> void:
    for index in Defenses.PADS.size():
        var point: Vector2 = Defenses.PADS[index]
        var pad := UI.button($Layout, Rect2(point + Vector2(-30, 12), Vector2(60, 29)),
            "+", UI.MINT, _choose_pad.bind(index))
        pads.append(pad)
    boss_bar = ProgressBar.new()
    $Layout.add_child(boss_bar)
    boss_bar.position = Vector2(466, 61)
    boss_bar.size = Vector2(348, 28)
    boss_bar.show_percentage = false
    boss_bar.add_theme_stylebox_override("background", UI.panel(UI.INK, Color("f57998")))
    boss_bar.add_theme_stylebox_override("fill", UI.panel(Color("982654"), Color("fa6e93")))
    boss_title = UI.label(boss_bar, Rect2(0, 0, 348, 28), "", 16, Color.WHITE)
    boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    boss_bar.hide()
    results = Panel.new()
    $Layout.add_child(results)
    results.position = Vector2(346, 205)
    results.size = Vector2(588, 282)
    results.add_theme_stylebox_override("panel", UI.panel(UI.INK, Color("f57998"), 18))
    UI.label(results, Rect2(31, 15, 520, 48), "КОРАБЛЬ ПОТЕРЯН", 28, Color("ff7897"))
    UI.label(results, Rect2(31, 61, 534, 38), "Посылки съедены. Штраф за парковку остаётся в силе.", 17, UI.PAPER)
    summary = UI.label(results, Rect2(31, 101, 540, 85), "", 18, UI.GOLD)
    UI.button(results, Rect2(31, 201, 252, 50), "Исследования", UI.PAPER, research_requested.emit)
    UI.button(results, Rect2(302, 201, 252, 50), "Новый забег", UI.MINT, restart_requested.emit)
    results.hide()
    %Research.pressed.connect(research_requested.emit)
    %Pulse.pressed.connect(pulse_requested.emit)


func _choose_pad(index: int) -> void:
    pad_requested.emit(index)


func update_pads(sites: Defenses) -> void:
    for i in pads.size():
        var tower := sites.slots[i]
        var pad := pads[i]
        if not tower:
            pad.text = "+ %d" % (i + 1)
            pad.tooltip_text = tr("Установить оборону")
            Deck.button(pad, UI.MINT)
        elif tower.can_evolve():
            pad.text = "III +"
            pad.tooltip_text = tr("Площадка %d • %s • Выбрать эволюцию") % [i + 1, tower.title()]
            Deck.button(pad, UI.GOLD)
        else:
            pad.text = "↑ %d" % tower.level
            pad.tooltip_text = tr("Площадка %d • %s") % [i + 1, tower.title()]
            if tower.form != Turret.Form.NONE:
                pad.text = "III A" if tower.form == Turret.Evolution.PAIRS[tower.spec.kind][0] else "III B"
                pad.tooltip_text += "\n" + tr(Turret.Evolution.DETAILS[tower.form])
            Deck.button(pad, tower.tint().lightened(0.18))


func show_results(state: RunState, reward: int, saved: bool) -> void:
    var info := "Очки доступа   +%d   •   Изучи технологии перед стартом" % reward if saved else "Ошибка записи прогресса на диск"
    summary.text = "Волна   %d     /     Убито   %d\n%s" % [state.wave, state.total_kills, info]
    results.show()


func display_pulse(remaining: int) -> void:
    %Pulse.text = "Импульс [Q]" if remaining == 0 else "Зарядка  %d с" % remaining
    %Pulse.disabled = remaining > 0

func display_boss(title: String, health: int, maximum: int) -> void:
    boss_bar.visible = health > 0
    if health > 0 and (boss_bar.value != health or boss_bar.max_value != maximum):
        boss_bar.max_value = maximum
        boss_bar.value = health
        boss_title.text = "%s   %d / %d" % [title, health, maximum]


func update_modules(count: int) -> void:
    modules.text = "Модули  [M]   +%d" % count if count else "Модули  [M]"
    modules.add_theme_color_override("font_color", Color("792037") if count > 0 else Deck.INK)


func update_lure(seconds: int) -> void:
    lure.disabled = seconds > 0
    lure.text = "Приманка   %d с" % seconds if seconds > 0 else "Приманка  [R]"
