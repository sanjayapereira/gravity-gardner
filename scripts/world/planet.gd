extends Node2D

@export var radius := 200.0
@export var base_spin := 0.2      # radians per second, change this to speed up or slow down
@export var sun_dir := Vector2.RIGHT

var spin_speed := 0.2             # the gardener reads this, so keep it
var spin_multiplier := 1.0        # storm manager sets this (-1 reverses the spin)
@export var random_spin := true   # wobble + sudden speed surges

var _time := 0.0
var _surge := 0.0
var _surge_timer := 12.0

func _ready() -> void:
	spin_speed = base_spin

func _process(delta: float) -> void:
	var target := base_spin
	if random_spin:
		_time += delta
		_surge_timer -= delta
		if _surge_timer <= 0.0:
			_surge = randf_range(0.3, 0.6)
			_surge_timer = randf_range(15.0, 25.0)
			get_tree().create_timer(3.0).timeout.connect(func(): _surge = 0.0)
		target += sin(_time * 0.5) * 0.08 + _surge
	spin_speed = lerpf(spin_speed, target * spin_multiplier, 2.0 * delta)
	rotation += spin_speed * delta
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color("5a8f4e"))   # ground: exactly where the farmer walks
	# shadow half: drawn in world orientation, so cancel the planet's rotation
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color("3d6b34"), 4.0)
	draw_set_transform(Vector2.ZERO, 0.0)

func is_in_sun(world_pos: Vector2) -> bool:
	var dir := (world_pos - global_position).normalized()
	return dir.dot(sun_dir) > 0.0
