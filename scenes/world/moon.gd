extends Node2D

@export var planet: Node2D
@export var radius := 40.0
@export var periapsis := 300.0        # closest distance to the planet's centre
@export var eccentricity := 0.55      # 0 = circle, closer to 1 = longer, flatter orbit
@export var orbit_k := 54000.0        # orbit speed (higher = shorter lap)
@export var spin_speed := 0.3         # moon's own rotation, carries moon plants
@export var pull_range := 110.0       # how far the pull rings reach

var theta := PI                       # start at the far end of the orbit

func _process(delta: float) -> void:
	var p := periapsis * (1.0 + eccentricity)
	var r := p / (1.0 + eccentricity * cos(theta))
	theta += orbit_k / (r * r) * delta          # Kepler: fast when r is small
	global_position = planet.global_position + Vector2.from_angle(theta) * r
	rotation += spin_speed * delta
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color("b0b7c3"))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color("7d8593"), 3.0)

	# pull rings: brighter the closer the moon is to the planet
	var d := global_position.distance_to(planet.global_position)
	var closeness := clampf(1.0 - (d - periapsis) / 500.0, 0.0, 1.0)
	var pulse := fmod(Time.get_ticks_msec() / 1000.0, 1.0)
	for i in 3:
		var t := fposmod(pulse + i / 3.0, 1.0)
		var rr := radius + pull_range * (1.0 - t)      # rings shrink inward = pulling
		draw_arc(Vector2.ZERO, rr, 0.0, TAU, 64, Color(1, 1, 0.7, closeness * 0.6 * t), 2.0)

func is_in_sun(world_pos: Vector2) -> bool:
	var dir := (world_pos - global_position).normalized()
	return dir.dot(planet.sun_dir) > 0.0
