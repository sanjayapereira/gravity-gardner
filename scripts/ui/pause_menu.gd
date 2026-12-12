extends CanvasLayer
## In-game Pause Menu with Continue, Music ON/OFF, Music Volume slider, Restart, and Main Menu.

const MAIN_SCENE_PATH := "res://scenes/main/main.tscn"
const MAIN_MENU_PATH := "res://scenes/ui/main_menu.tscn"

@onready var _continue_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ContinueButton
@onready var _music_toggle_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/MusicControls/MusicToggleButton
@onready var _music_slider: HSlider = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/MusicControls/VolumeRow/MusicVolumeSlider
@onready var _restart_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/RestartButton
@onready var _menu_btn: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/MainMenuButton
@onready var _click_sfx: AudioStreamPlayer = $UIClickSFX

var _music_on := true


func _ready() -> void:
	visible = false
	_continue_btn.pressed.connect(close_pause)
	_restart_btn.pressed.connect(_on_restart_pressed)
	_menu_btn.pressed.connect(_on_main_menu_pressed)
	_music_toggle_btn.pressed.connect(_on_music_toggle_pressed)
	_music_slider.value_changed.connect(_on_music_volume_changed)

	_sync_music_controls()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if visible:
			close_pause()
		else:
			open_pause()
		get_viewport().set_input_as_handled()


func open_pause() -> void:
	if _click_sfx:
		_click_sfx.play()
	_sync_music_controls()
	visible = true
	get_tree().paused = true


func close_pause() -> void:
	if _click_sfx:
		_click_sfx.play()
	visible = false
	get_tree().paused = false


func _get_music_player() -> AudioStreamPlayer:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	return scene.find_child("MusicPlayer", true, false) as AudioStreamPlayer


func _sync_music_controls() -> void:
	var player := _get_music_player()
	if player:
		_music_on = not player.stream_paused
		_music_slider.set_value_no_signal(clampf(db_to_linear(player.volume_db), 0.0, 1.0))
	else:
		_music_on = not AudioServer.is_bus_mute(0)
		_music_slider.set_value_no_signal(clampf(db_to_linear(AudioServer.get_bus_volume_db(0)), 0.0, 1.0))
	_update_music_button_text()


func _update_music_button_text() -> void:
	_music_toggle_btn.text = "Music: ON" if _music_on else "Music: OFF"


func _on_music_toggle_pressed() -> void:
	if _click_sfx:
		_click_sfx.play()
	_music_on = not _music_on
	var player := _get_music_player()
	if player:
		player.stream_paused = not _music_on
	else:
		AudioServer.set_bus_mute(0, not _music_on)
	_update_music_button_text()


func _on_music_volume_changed(val: float) -> void:
	var db := -80.0 if val <= 0.001 else linear_to_db(val)
	var player := _get_music_player()
	if player:
		player.volume_db = db
	else:
		AudioServer.set_bus_volume_db(0, db)


func _on_restart_pressed() -> void:
	if _click_sfx:
		_click_sfx.play()
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_main_menu_pressed() -> void:
	if _click_sfx:
		_click_sfx.play()
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
