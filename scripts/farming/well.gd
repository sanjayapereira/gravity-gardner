extends Node2D

@export var angle_deg := 0.0        # where on the planet: -90 top, 0 right, 90 bottom, 180 left
@export var radius_offset := 0.0    # push it slightly in or out if the art floats or sinks

func _ready() -> void:
	add_to_group("well")
	var r: float = get_parent().radius
	var a := deg_to_rad(angle_deg)
	position = Vector2.from_angle(a) * (r + radius_offset)
	rotation = a + PI / 2.0         # base points at the planet
	queue_redraw()

func _draw() -> void:
	# placeholder, only drawn when there's no sprite
	if get_node_or_null("AnimatedSprite2D") != null or get_node_or_null("Sprite2D") != null:
		return
	draw_rect(Rect2(-14, -22, 28, 22), Color("7a7a7a"))      # stone ring
	draw_rect(Rect2(-9, -18, 18, 12), Color("3b86c6"))       # water
