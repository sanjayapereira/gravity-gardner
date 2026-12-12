extends Node2D

@export var radius := 200.0
@export var spin_speed := 0.2          # radians per second
@export var sun_dir := Vector2.RIGHT   # sun shines from this side of the screen

func _process(delta: float) -> void:
	rotation += spin_speed * delta

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color("5a8f4e"))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color("3d6b34"), 4.0)

# true if a world position is on the sunlit half of the planet
func is_in_sun(world_pos: Vector2) -> bool:
	var dir := (world_pos - global_position).normalized()
	return dir.dot(sun_dir) > 0.0
