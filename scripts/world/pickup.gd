extends Node2D
class_name PickupItem

var kind := "bucket"     # "bucket", "seeds" or "basket"
var amount := 0          # water left, seeds left, or crops inside
var size_scale := 2.5    # how big the item is drawn (1 = original tiny size)

func _ready() -> void:
	add_to_group("pickups")
	scale = Vector2(size_scale, size_scale)   # grows upward from the ground point

func _draw() -> void:
	match kind:
		"bucket":                                   # water basket
			draw_rect(Rect2(-11, -15, 22, 16), Color("3b2414"))   # dark outline so it stands out
			draw_rect(Rect2(-10, -14, 20, 14), Color("a0723a"))
			draw_line(Vector2(-10, -9), Vector2(10, -9), Color("7a5328"), 2.0)
			draw_arc(Vector2(0, -14), 8, PI, TAU, 12, Color("7a5328"), 2.0)
			if amount > 0:
				draw_rect(Rect2(-8, -14, 16, 3), Color("4aa3df"))
		"seeds":
			draw_circle(Vector2(0, -8), 8, Color("c9a227"))
		"basket":
			draw_rect(Rect2(-12, -12, 24, 12), Color("a0723a"))
