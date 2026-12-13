extends Camera2D

@export var planet: Node2D
@export var gardener: Node2D

@export var locked_to_gardener := true    # start following the farmer, press C to switch to whole-planet view
@export var follow_zoom := 1.0            # zoom while following the farmer
@export var min_zoom := 0.4
@export var max_zoom := 3.0
@export var zoom_factor := 1.12           # zoom change per mouse wheel notch
@export var zoom_smoothing := 10.0
@export var follow_smoothing := 6.0
@export var start_zoom := 1.0
@export var max_wander := 600.0           # how far a free camera can drift from the planet centre
@export var keep_centered := true         # free camera always stays on the planet's middle
@export var fit_planet := true            # start zoomed so the whole planet fits on screen
@export var fit_margin := 160.0           # extra space around the planet (buildings, farmer)

var target_zoom := 1.0
var cam_pos := Vector2.ZERO
var shake := 0.0

var _anchoring := false
var _anchor_world := Vector2.ZERO         # world point under the mouse when you zoomed
var _anchor_rel := Vector2.ZERO           # where it sat relative to the screen centre, in pixels
var _recentering := false

func _ready() -> void:
	if fit_planet and planet != null:
		var view := get_viewport_rect().size
		var need: float = (planet.radius + fit_margin) * 2.0
		start_zoom = clampf(minf(view.x, view.y) / need, min_zoom, max_zoom)
	target_zoom = follow_zoom if locked_to_gardener else start_zoom
	zoom = Vector2(target_zoom, target_zoom)
	cam_pos = gardener.global_position if (locked_to_gardener and gardener != null) else planet.global_position
	global_position = cam_pos
	Events.storm_started.connect(func(): shake = 12.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_by(zoom_factor, true)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_by(1.0 / zoom_factor, true)
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_EQUAL, KEY_KP_ADD:
				_zoom_by(zoom_factor * 1.1, false)
			KEY_MINUS, KEY_KP_SUBTRACT:
				_zoom_by(1.0 / (zoom_factor * 1.1), false)
			KEY_0:
				target_zoom = follow_zoom if locked_to_gardener else start_zoom
				_recentering = true
			KEY_C:
				locked_to_gardener = not locked_to_gardener
				target_zoom = follow_zoom if locked_to_gardener else start_zoom
				_recentering = not locked_to_gardener
				print("Camera locked to gardener: ", locked_to_gardener)
			KEY_R:
				locked_to_gardener = false
				_recentering = true

func _zoom_by(factor: float, at_mouse: bool) -> void:
	target_zoom = clampf(target_zoom * factor, min_zoom, max_zoom)
	if at_mouse and not locked_to_gardener and not keep_centered:
		_anchor_world = get_global_mouse_position()
		_anchor_rel = (_anchor_world - cam_pos) * zoom.x
		_anchoring = true
		_recentering = false

func _process(delta: float) -> void:
	# smooth zoom
	var z: float = lerpf(zoom.x, target_zoom, 1.0 - exp(-zoom_smoothing * delta))
	if absf(z - target_zoom) < 0.0005:
		z = target_zoom
	zoom = Vector2(z, z)

	if locked_to_gardener and gardener != null:
		# locked: follow the farmer
		_anchoring = false
		cam_pos = cam_pos.lerp(gardener.global_position, 1.0 - exp(-follow_smoothing * delta))
	elif _anchoring:
		# zoom toward the mouse: keep the world point under the pointer fixed
		cam_pos = _anchor_world - _anchor_rel / z
		if z == target_zoom:
			_anchoring = false
	elif _recentering:
		cam_pos = cam_pos.lerp(planet.global_position, 1.0 - exp(-6.0 * delta))
		if cam_pos.distance_to(planet.global_position) < 1.0:
			cam_pos = planet.global_position
			_recentering = false

	if keep_centered and not locked_to_gardener:
		cam_pos = planet.global_position

	# keep a free camera from wandering off
	if not locked_to_gardener:
		var from_center: Vector2 = cam_pos - planet.global_position
		cam_pos = planet.global_position + from_center.limit_length(max_wander)

	global_position = cam_pos
	global_rotation = 0.0                     # never rotate the camera

	# storm shake
	shake = move_toward(shake, 0.0, 20.0 * delta)
	offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
