extends Node2D

@export var radius := 200.0
@export var base_spin := 0.2
@export var sun_dir := Vector2.RIGHT

var spin_speed := 0.2        # actual current spin (the gardener reads this)
var spin_multiplier := 1.0   # storm manager sets this (-1 reverses the spin)

var _time := 0.0
var _surge := 0.0
var _surge_timer := 12.0

func _process(delta: float) -> void:
	_time += delta

	# occasional surge: a few seconds of extra speed
	_surge_timer -= delta
	if _surge_timer <= 0.0:
		_surge = randf_range(0.3, 0.6)
		_surge_timer = randf_range(15.0, 25.0)
		get_tree().create_timer(3.0).timeout.connect(func(): _surge = 0.0)

	var wobble := sin(_time * 0.5) * 0.08
	var target := (base_spin + wobble + _surge) * spin_multiplier
	spin_speed = lerpf(spin_speed, target, 2.0 * delta)   # smooth changes

	rotation += spin_speed * delta
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color("5a8f4e"))

	# shadow half: drawn in world orientation, so cancel the planet's rotation
	draw_set_transform(Vector2.ZERO, -rotation)
	var a := (-sun_dir).angle()                    # centre of the shadow side
	var pts := PackedVector2Array()
	for i in range(33):
		var t := a - PI / 2 + PI * i / 32.0
		pts.append(Vector2.from_angle(t) * radius)
	draw_colored_polygon(pts, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0)

	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color("3d6b34"), 4.0)

func is_in_sun(world_pos: Vector2) -> bool:
	var dir := (world_pos - global_position).normalized()
	return dir.dot(sun_dir) > 0.0
