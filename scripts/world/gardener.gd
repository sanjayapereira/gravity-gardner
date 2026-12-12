extends Node2D

signal interact_pressed(gardener: Node2D)

@export var planet: Node2D
@export var walk_speed := 1.2
@export var carried_by_spin := true

var angle := -PI / 2
var control_offset := 0.0   # extra rotation of the controls (storm manager sets this)

func _tangent() -> Vector2:
	return Vector2.from_angle(angle + PI / 2)

func _process(delta: float) -> void:
	var input := Input.get_vector("left", "right", "up", "down")
	var drifted_input := input.rotated(control_offset)

	# THE SHIFTING AXIS: planet geometry + storm drift
	angle += drifted_input.dot(_tangent()) * walk_speed * delta
	if carried_by_spin:
		angle += planet.spin_speed * delta

	global_position = planet.global_position + Vector2.from_angle(angle) * (planet.radius + 10.0)
	rotation = angle + PI / 2
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interact_pressed.emit(self)

func _draw() -> void:
	# body (drawn in the gardener's own rotated space)
	draw_circle(Vector2(0, -12), 12, Color("f2d3a0"))
	draw_rect(Rect2(-8, -30, 16, 8), Color("c0392b"))

	# arrows (drawn in world orientation, so cancel the node's rotation)
	draw_set_transform(Vector2.ZERO, -rotation)
	_draw_key_arrow(Vector2.RIGHT, Color("ff9800"))   # orange = RIGHT key
	_draw_key_arrow(Vector2.UP, Color("00bcd4"))      # cyan = UP key

func _draw_key_arrow(key_dir: Vector2, color: Color) -> void:
	# which way does this key move you on screen right now?
	var s := key_dir.rotated(control_offset).dot(_tangent())
	var v := _tangent() * s * 36.0
	if v.length() < 4.0:
		return                                  # key does almost nothing here
	var base := Vector2.from_angle(angle) * 58.0   # floats above the gardener's head
	var tip := base + v
	var head := v.normalized()
	draw_line(base, tip, color, 3.0)
	draw_line(tip, tip - head.rotated(0.5) * 8.0, color, 3.0)
	draw_line(tip, tip - head.rotated(-0.5) * 8.0, color, 3.0)
