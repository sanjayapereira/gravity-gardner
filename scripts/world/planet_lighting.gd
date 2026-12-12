extends Node2D
## Keeps day/night lighting fixed in world space while the planet spins underneath.

const BASE_TEXTURE_RADIUS := 256.0
const SUN_GLOW_COLOR := Color("f9c74f")

@onready var _planet: Node2D = get_parent()
@onready var _planet_sprite: Sprite2D = get_parent().get_node_or_null("PlanetSprite")
@onready var _shadow_overlay: Sprite2D = get_node_or_null("ShadowOverlay")


func _ready() -> void:
	_sync_scale()
	queue_redraw()


func _process(_delta: float) -> void:
	# Cancel parent planet rotation so sun glow & shadow stay fixed in world space.
	global_rotation = 0.0


func _sync_scale() -> void:
	if _planet == null:
		return
	var r: float = _planet.get("radius") if _planet.get("radius") != null else BASE_TEXTURE_RADIUS
	var s := r / BASE_TEXTURE_RADIUS
	if _planet_sprite:
		_planet_sprite.scale = Vector2(s, s)
	if _shadow_overlay:
		_shadow_overlay.scale = Vector2(s, s)


func _draw() -> void:
	var r := BASE_TEXTURE_RADIUS
	if _planet and _planet.get("radius") != null:
		r = float(_planet.get("radius"))

	# Soft warm sunlit glow on the right half (-PI/2 to +PI/2).
	var layers := [
		[r * 1.18, 0.10],
		[r * 1.08, 0.14],
		[r * 1.00, 0.18],
	]
	for layer in layers:
		var lr: float = layer[0]
		var alpha: float = layer[1]
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in range(33):
			var a := -PI / 2.0 + PI * float(i) / 32.0
			pts.append(Vector2.from_angle(a) * lr)
		draw_colored_polygon(pts, Color(SUN_GLOW_COLOR, alpha))
