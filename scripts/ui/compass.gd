extends Control
## Screen-fixed compass. Lives on a CanvasLayer, so it never rotates with the world.
## Red needle  = planet's "north" (turns with the planet's spin).
## Yellow dot  = sun direction (the lit side).

@export var planet: Node2D
@export var size_px := 90.0

func _ready() -> void:
	custom_minimum_size = Vector2(size_px, size_px)
	size = custom_minimum_size

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var c := size / 2.0
	var r := size_px / 2.0 - 4.0

	# dial
	draw_circle(c, r, Color(0, 0, 0, 0.45))
	draw_arc(c, r, 0.0, TAU, 48, Color(1, 1, 1, 0.8), 2.0)
	for i in 4:
		var d := Vector2.from_angle(i * PI / 2.0)
		draw_line(c + d * (r - 8.0), c + d * r, Color.WHITE, 2.0)

	if planet == null:
		return

	# sun marker (fixed in world space)
	var sun: Vector2 = planet.get("sun_dir") if planet.get("sun_dir") != null else Vector2.RIGHT
	draw_circle(c + sun.normalized() * (r - 4.0), 5.0, Color("ffd34d"))

	# needle: the planet's local "up" rotated by its current spin
	var north := Vector2.UP.rotated(planet.global_rotation)
	var side := north.orthogonal() * 6.0
	var tip := c + north * (r - 10.0)
	var tail := c - north * (r - 10.0)
	draw_colored_polygon(PackedVector2Array([tip, c + side, c - side]), Color("e84a4a"))
	draw_colored_polygon(PackedVector2Array([tail, c - side, c + side]), Color(0.9, 0.9, 0.9))
	draw_circle(c, 3.0, Color.BLACK)
	draw_string(ThemeDB.fallback_font, tip + north * 10.0 - Vector2(4, -4), "N",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
