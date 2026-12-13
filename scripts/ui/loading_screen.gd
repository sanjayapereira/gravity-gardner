extends Control
## Cozy cartoon opening splash/loading screen.
## Preloads the main menu in the background while animating a non-clickable
## chunky cartoon progress bar, then smoothly fades into the main menu.

const MAIN_MENU_PATH := "res://scenes/ui/main_menu.tscn"
const LOAD_DURATION := 2.2
const HOLD_DURATION := 0.25
const FADE_DURATION := 0.45
const PLANET_SPIN_SPEED := 0.14
const COMPASS_BOB_SPEED := 3.2
const COMPASS_BOB_AMPLITUDE := 4.5

@onready var _planet_sprite: Sprite2D = $CenterContainer/MainVBox/PreviewHolder/PreviewCenter/PlanetSprite
@onready var _compass_arrow: Sprite2D = $CenterContainer/MainVBox/PreviewHolder/PreviewCenter/CompassArrow
@onready var _bar_container: Control = $CenterContainer/MainVBox/LoadingSection/BarContainer
@onready var _progress_bar: ProgressBar = $CenterContainer/MainVBox/LoadingSection/BarContainer/LoadingBar
@onready var _status_label: Label = $CenterContainer/MainVBox/LoadingSection/StatusLabel
@onready var _fade_overlay: ColorRect = $FadeOverlay

var _time := 0.0
var _compass_base_y := 0.0
var _bar_tween_done := false
var _transition_started := false


func _ready() -> void:
	get_tree().paused = false
	_fade_overlay.color.a = 0.0
	_progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	_progress_bar.show_percentage = false

	if _compass_arrow:
		_compass_base_y = _compass_arrow.position.y

	_update_status_text(0.0)
	_start_threaded_preload()
	_start_loading_animation()


func _process(delta: float) -> void:
	_time += delta

	if _planet_sprite:
		_planet_sprite.rotation += PLANET_SPIN_SPEED * delta

	if _compass_arrow:
		_compass_arrow.position.y = _compass_base_y + sin(_time * COMPASS_BOB_SPEED) * COMPASS_BOB_AMPLITUDE

	if _bar_tween_done and not _transition_started:
		_check_preload_and_transition()


func _start_threaded_preload() -> void:
	var err := ResourceLoader.load_threaded_request(MAIN_MENU_PATH)
	if err != OK:
		push_warning("LoadingScreen: Threaded load request returned %s; will fall back to direct load." % err)


func _start_loading_animation() -> void:
	_bar_container.pivot_offset = _bar_container.size / 2.0
	_bar_container.resized.connect(func():
		_bar_container.pivot_offset = _bar_container.size / 2.0
	)

	var tw := create_tween()
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(_set_progress, 0.0, 100.0, LOAD_DURATION)
	tw.tween_callback(_on_bar_filled)


func _set_progress(val: float) -> void:
	_progress_bar.value = val
	_update_status_text(val)


func _update_status_text(val: float) -> void:
	var pct := clampi(roundi(val), 0, 100)
	if pct >= 100:
		_status_label.text = "Ready!"
	elif pct >= 75:
		_status_label.text = "Sprouting stars... %d%%" % pct
	elif pct >= 35:
		_status_label.text = "Watering planet... %d%%" % pct
	else:
		_status_label.text = "Planting seeds... %d%%" % pct


func _on_bar_filled() -> void:
	_progress_bar.value = 100.0
	_update_status_text(100.0)
	_bar_container.pivot_offset = _bar_container.size / 2.0

	var pop := create_tween()
	pop.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(_bar_container, "scale", Vector2(1.06, 1.06), 0.12)
	pop.tween_property(_bar_container, "scale", Vector2.ONE, 0.16)
	await pop.finished

	_bar_tween_done = true


func _check_preload_and_transition() -> void:
	var status := ResourceLoader.load_threaded_get_status(MAIN_MENU_PATH)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return

	_transition_started = true
	var packed_scene: PackedScene = null
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		packed_scene = ResourceLoader.load_threaded_get(MAIN_MENU_PATH) as PackedScene

	await get_tree().create_timer(HOLD_DURATION).timeout
	if not is_inside_tree():
		return

	var fade := create_tween()
	fade.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	fade.tween_property(_fade_overlay, "color:a", 1.0, FADE_DURATION)
	await fade.finished

	if not is_inside_tree():
		return

	if packed_scene != null:
		get_tree().change_scene_to_packed(packed_scene)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_PATH)
