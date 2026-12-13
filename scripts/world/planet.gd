extends Node2D

@export var radius := 200.0
@export var base_spin := 0.2      # radians per second, change this to speed up or slow down
@export var sun_dir := Vector2.RIGHT

var spin_speed := 0.2             # the gardener reads this, so keep it
var spin_multiplier := 1.0        # unused now, kept so nothing else breaks

func _ready() -> void:
	spin_speed = base_spin

func _process(delta: float) -> void:
	spin_speed = base_spin * spin_multiplier
	rotation += spin_speed * delta
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color("5a8f4e"))   # ground: exactly where the farmer walks
	# shadow half: drawn in world orientation, so cancel the planet's rotation
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color("3d6b34"), 4.0)
	draw_set_transform(Vector2.ZERO, 0.0)
	draw_line(Vector2(-15, 0), Vector2(15, 0), Color.RED, 2.0)
	draw_line(Vector2(0, -15), Vector2(0, 15), Color.RED, 2.0)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, Color.YELLOW, 2.0)

func is_in_sun(world_pos: Vector2) -> bool:
	var dir := (world_pos - global_position).normalized()
	return dir.dot(sun_dir) > 0.0
