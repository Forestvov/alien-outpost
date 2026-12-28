extends CanvasLayer

const RunState := preload("res://run/run_state.gd")

signal upgrade_requested(upgrade: RunState.Upgrade)
signal restart_requested

@onready var damage_button: Button = %BuyDamage
@onready var range_button: Button = %BuyRange
@onready var restart_button: Button = %Restart
@onready var status_label: Label = %Status
@onready var health_meter: ProgressBar = %Meter


func _ready() -> void:
    damage_button.pressed.connect(upgrade_requested.emit.bind(RunState.Upgrade.DAMAGE))
    range_button.pressed.connect(upgrade_requested.emit.bind(RunState.Upgrade.RANGE))
    restart_button.pressed.connect(restart_requested.emit)


func display_run(state: RunState) -> void:
    %Credits.text = tr("Ресурсы  %d") % state.credits
    %Wave.text = tr("Волна  %d") % state.wave
    %Damage.text = tr("Урон  %d") % state.turret_damage
    %Range.text = tr("Дальность  %d") % int(state.turret_range)
    damage_button.text = tr("Улучшить урон (%d)") % state.price(RunState.Upgrade.DAMAGE)
    range_button.text = tr("Увеличить дальность (%d)") % state.price(RunState.Upgrade.RANGE)
    damage_button.disabled = state.game_over
    range_button.disabled = state.game_over
    restart_button.visible = state.game_over


func display_health(hp: int, maximum: int) -> void:
    %Health.text = tr("Реактор  %d / %d") % [hp, maximum]
    health_meter.max_value = maximum
    health_meter.value = hp


func show_status(message: String, warning: bool = false) -> void:
    status_label.text = message
    status_label.modulate = Color(1.0, 0.56, 0.46) if warning else Color.WHITE
