extends CanvasLayer
## Centered Market Upgrades modal, hidden by default.

@onready var _boots_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/GridContainer/BootsButton
@onready var _can_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/GridContainer/CanButton
@onready var _anchor_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/GridContainer/AnchorButton
@onready var _planet_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/GridContainer/PlanetButton
@onready var _close_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CloseButton
@onready var _ui_click_sfx: AudioStreamPlayer = $UIClickSFX
@onready var _upgrade_sfx: AudioStreamPlayer = $UpgradeSFX


func _ready() -> void:
	visible = false
	_boots_btn.pressed.connect(_on_upgrade_pressed.bind("boots"))
	_can_btn.pressed.connect(_on_upgrade_pressed.bind("can"))
	_anchor_btn.pressed.connect(_on_upgrade_pressed.bind("anchor"))
	_planet_btn.pressed.connect(_on_upgrade_pressed.bind("planet"))
	_close_btn.pressed.connect(_on_close_pressed)


func open_menu() -> void:
	visible = true
	if _ui_click_sfx:
		_ui_click_sfx.play()


func close_menu() -> void:
	visible = false
	if _ui_click_sfx:
		_ui_click_sfx.play()


func toggle_menu() -> void:
	if visible:
		close_menu()
	else:
		open_menu()


func _on_upgrade_pressed(upgrade_id: String) -> void:
	if _upgrade_sfx:
		_upgrade_sfx.play()
	var manager := get_tree().current_scene.find_child("UpgradeManager", true, false)
	if manager and manager.has_method("buy_upgrade"):
		manager.buy_upgrade(upgrade_id)
	else:
		Events.upgrade_bought.emit(upgrade_id)


func _on_close_pressed() -> void:
	close_menu()
