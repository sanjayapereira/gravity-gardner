extends CanvasLayer
## Top-left money display, top-right water bar, and in-game Pause button.

signal pause_pressed

@onready var _money_label: Label = $TopBar/MoneyBox/MoneyLabel
@onready var _water_bar: ProgressBar = $TopBar/WaterBox/WaterBar
@onready var _pause_btn: Button = $TopBar/PauseButton


func _ready() -> void:
	set_money(GameState.money)
	Events.money_changed.connect(_on_money_changed)

	if _pause_btn:
		_pause_btn.pressed.connect(func(): pause_pressed.emit())

	# Connect optional water signals if Person 2 defines them on Events.
	if Events.has_signal("water_changed"):
		Events.connect("water_changed", _on_water_changed)
	elif Events.has_signal("water_updated"):
		Events.connect("water_updated", _on_water_changed)


func set_money(amount: int) -> void:
	if _money_label:
		_money_label.text = "$%d" % amount


func set_water(current: float, max_value: float = 100.0) -> void:
	if _water_bar:
		_water_bar.max_value = maxf(max_value, 1.0)
		_water_bar.value = clampf(current, 0.0, _water_bar.max_value)


func _on_money_changed(amount: int) -> void:
	set_money(amount)


func _on_water_changed(current: float, max_value: float = 100.0) -> void:
	set_water(current, max_value)
