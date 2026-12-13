extends Node2D
class_name PickupItem

var kind := "bucket"     # "bucket", "seeds" or "basket"
var amount := 0          # water left, seeds left, or crops inside

func _ready() -> void:
	add_to_group("pickups")

func _draw() -> void:
	match kind:
		"bucket":
			draw_rect(Rect2(-8, -14, 16, 14), Color("4aa3df"))
		"seeds":
			draw_circle(Vector2(0, -8), 8, Color("c9a227"))
		"basket":
			draw_rect(Rect2(-12, -12, 24, 12), Color("a0723a"))
