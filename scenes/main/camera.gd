extends Camera2D

@export var min_zoom := 0.5          # zoomed out (see more)
@export var max_zoom := 2.5          # zoomed in (see detail)
@export var zoom_step := 0.1         # per mouse wheel notch
@export var zoom_smoothing := 8.0    # higher = snappier
@export var follow_gardener := false # optional: camera tracks the gardener
@export var gardener: Node2D

var target_zoom := 1.0
var shake := 0.0

func _ready() -> void:
	target_zoom = zoom.x
	Events.storm_started.connect(func():
		shake = 12.0)
	

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			target_zoom += zoom_step
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			target_zoom -= zoom_step
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
			target_zoom += zoom_step * 2.0
		elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
			target_zoom -= zoom_step * 2.0
		elif event.keycode == KEY_0:
			target_zoom = 1.0          # reset
	target_zoom = clampf(target_zoom, min_zoom, max_zoom)

func _process(delta: float) -> void:
	# smooth zoom
	var z := lerpf(zoom.x, target_zoom, zoom_smoothing * delta)
	zoom = Vector2(z, z)

	# optional follow
	if follow_gardener and gardener:
		global_position = global_position.lerp(gardener.global_position, 5.0 * delta)
	else:
		global_position = Vector2.ZERO

	# screen shake for storms
	shake = move_toward(shake, 0.0, 20.0 * delta)
	offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
