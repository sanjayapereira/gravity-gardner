extends Control
## Cozy animated Main Menu with large horizon planet, orbital title glow,
## click-pop pill buttons, How To Play modal, audio mute toggle, and looping music.

const MAIN_SCENE_PATH := "res://scenes/main/main.tscn"
const PLANET_SPIN_SPEED := 0.08
const GARDENER_WALK_SPEED := 0.35
const PLANET_SURFACE_RADIUS := 568.0
const ARROW_HEAD_OFFSET := 40.0

@onready var _planet_sprite: Sprite2D = $PlanetAnchor/PlanetDisplay/PlanetSprite
@onready var _gardener_sprite: Sprite2D = $PlanetAnchor/PlanetDisplay/GardenerSprite
@onready var _compass_arrow: Sprite2D = $PlanetAnchor/PlanetDisplay/CompassArrow
@onready var _play_btn: Button = $CenterContainer/VBoxContainer/ButtonsBox/PlayButton
@onready var _how_to_btn: Button = $CenterContainer/VBoxContainer/ButtonsBox/HowToPlayButton
@onready var _quit_btn: Button = $CenterContainer/VBoxContainer/ButtonsBox/QuitButton
@onready var _audio_toggle_btn: Button = $AudioToggleButton
@onready var _how_to_overlay: Control = $HowToPlayOverlay
@onready var _got_it_btn: Button = $HowToPlayOverlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/GotItButton
@onready var _click_sfx: AudioStreamPlayer = $UIClickSFX
@onready var _menu_music: AudioStreamPlayer = $MenuMusic

var _time := 0.0
var _gardener_angle := -PI / 2.0
var _button_tweens: Dictionary = {}


func _ready() -> void:
	get_tree().paused = false
	_how_to_overlay.visible = false

	if OS.has_feature("web"):
		_quit_btn.visible = false

	_setup_click_pop(_play_btn)
	_setup_click_pop(_how_to_btn)
	_setup_click_pop(_quit_btn)
	_setup_click_pop(_audio_toggle_btn)
	_setup_click_pop(_got_it_btn)

	_play_btn.pressed.connect(_on_play_pressed)
	_how_to_btn.pressed.connect(_on_how_to_pressed)
	_quit_btn.pressed.connect(_on_quit_pressed)
	_audio_toggle_btn.pressed.connect(_on_audio_toggle_pressed)
	_got_it_btn.pressed.connect(_on_got_it_pressed)

	_update_audio_label()

	if _menu_music:
		_menu_music.finished.connect(_on_music_finished)
		if not _menu_music.playing:
			_menu_music.play()


func _process(delta: float) -> void:
	_time += delta
	if _planet_sprite:
		_planet_sprite.rotation += PLANET_SPIN_SPEED * delta

	_gardener_angle = wrapf(_gardener_angle + GARDENER_WALK_SPEED * delta, -PI, PI)
	var outward := Vector2.from_angle(_gardener_angle)
	var upright_rot := _gardener_angle + PI / 2.0

	if _gardener_sprite:
		_gardener_sprite.position = outward * PLANET_SURFACE_RADIUS
		_gardener_sprite.rotation = upright_rot
	if _compass_arrow:
		var bob := sin(_time * 3.0) * 4.0
		_compass_arrow.position = outward * (PLANET_SURFACE_RADIUS + ARROW_HEAD_OFFSET + bob)
		_compass_arrow.rotation = upright_rot


func _setup_click_pop(btn: Button) -> void:
	if btn == null:
		return
	btn.pivot_offset = btn.size / 2.0
	btn.resized.connect(func(): btn.pivot_offset = btn.size / 2.0)
	btn.mouse_entered.connect(_tween_button_scale.bind(btn, Vector2(1.07, 1.07), 0.16, Tween.TRANS_BACK))
	btn.mouse_exited.connect(_tween_button_scale.bind(btn, Vector2.ONE, 0.16, Tween.TRANS_BACK))
	btn.button_down.connect(_tween_button_scale.bind(btn, Vector2(0.92, 0.92), 0.08, Tween.TRANS_QUAD))
	btn.button_up.connect(func():
		var target := Vector2(1.07, 1.07) if btn.is_hovered() else Vector2.ONE
		_tween_button_scale(btn, target, 0.18, Tween.TRANS_BACK)
	)


func _tween_button_scale(btn: Button, target: Vector2, duration: float, trans: int) -> void:
	btn.pivot_offset = btn.size / 2.0
	var existing: Tween = _button_tweens.get(btn)
	if existing and existing.is_valid():
		existing.kill()
	var tw := create_tween()
	tw.set_trans(trans).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", target, duration)
	_button_tweens[btn] = tw


func _play_click() -> void:
	if _click_sfx:
		_click_sfx.play()


func _on_play_pressed() -> void:
	_play_click()
	await get_tree().create_timer(0.12).timeout
	if is_inside_tree():
		get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_how_to_pressed() -> void:
	_play_click()
	_how_to_overlay.visible = true


func _on_got_it_pressed() -> void:
	_play_click()
	_how_to_overlay.visible = false


func _on_quit_pressed() -> void:
	_play_click()
	await get_tree().create_timer(0.1).timeout
	if is_inside_tree():
		get_tree().quit()


func _on_audio_toggle_pressed() -> void:
	var muted := not AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, muted)
	_update_audio_label()
	if not muted:
		_play_click()


func _update_audio_label() -> void:
	var muted := AudioServer.is_bus_mute(0)
	_audio_toggle_btn.text = "SFX/Music: OFF" if muted else "SFX/Music: ON"


func _on_music_finished() -> void:
	if _menu_music:
		_menu_music.play()
