extends Control
## Dark blue night sky with blinking stars. Sits on a CanvasLayer behind the world.

@export var sky_top := Color("0b1030")
@export var sky_bottom := Color("1a2458")
@export var star_count := 140
@export var big_star_chance := 0.12

var _stars: Array = []   # each: [pos (0..1), size, speed, phase, color]
var _time := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var tints := [Color.WHITE, Color("fff4c2"), Color("c8dcff")]
	for i in star_count:
		var big := rng.randf() < big_star_chance
		_stars.append([
			Vector2(rng.randf(), rng.randf()),
			rng.randf_range(2.0, 3.0) if big else rng.randf_range(1.0, 1.8),
			rng.randf_range(1.0, 3.5),        # blink speed
			rng.randf() * TAU,                # blink phase
			tints[rng.randi() % tints.size()],
		])

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var s := size
	# vertical gradient sky
	var bands := 24
	for i in bands:
		var t := float(i) / bands
		draw_rect(Rect2(0, s.y * t, s.x, s.y / bands + 1), sky_top.lerp(sky_bottom, t))
	# stars
	for st in _stars:
		var p: Vector2 = st[0] * s
		var r: float = st[1]
		var a := 0.25 + 0.75 * (0.5 + 0.5 * sin(_time * st[2] + st[3]))
		var c: Color = st[4]
		c.a = a
		draw_rect(Rect2(p - Vector2(r, r) * 0.5, Vector2(r, r)), c)
		if r >= 2.0:   # big stars get a little cross sparkle
			var g := Color(c, a * 0.5)
			draw_rect(Rect2(p.x - r * 1.5, p.y - 0.5, r * 3.0, 1.0), g)
			draw_rect(Rect2(p.x - 0.5, p.y - r * 1.5, 1.0, r * 3.0), g)
