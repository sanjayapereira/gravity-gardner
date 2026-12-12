extends Node2D

signal interact_pressed(gardener: Node2D)   # P2 listens to this

@export var planet: Node2D
@export var walk_speed := 1.2               # radians per second
@export var carried_by_spin := true         # the planet's spin moves you too

var angle := -PI / 2                        # start at the top

func _process(delta: float) -> void:
	var input := Input.get_vector("left", "right", "up", "down")
	var tangent := Vector2.from_angle(angle + PI / 2)

	# THE SHIFTING AXIS: project the key press onto the walking direction here
	angle += input.dot(tangent) * walk_speed * delta
	if carried_by_spin:
		angle += planet.spin_speed * delta

	global_position = planet.global_position + Vector2.from_angle(angle) * (planet.radius + 10.0)
	rotation = angle + PI / 2               # feet toward the planet
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interact_pressed.emit(self)

func _draw() -> void:
	draw_circle(Vector2(0, -12), 12, Color("f2d3a0"))               # body
	draw_rect(Rect2(-8, -30, 16, 8), Color("c0392b"))                # hat
	draw_line(Vector2(0, -26), Vector2(0, -40), Color.WHITE, 3.0)    # "up" marker
