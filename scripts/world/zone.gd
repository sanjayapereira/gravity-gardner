@tool
extends Area2D
## An action area on the planet (garden, market stall, well, store room).
## It never blocks the farmer: Area2D only detects, it has no solid body.
## Make it a child of the Planet so it spins with it. Size it with its
## CollisionShape2D (RectangleShape2D). The coloured box is only drawn in the
## editor; players see the building image / garden field instead.

@export_enum("garden", "market", "well", "store") var kind := "garden":
	set(v):
		kind = v
		queue_redraw()
@export var texture: Texture2D:            ## building image (stall / well / store)
	set(v):
		texture = v
		queue_redraw()
@export var image_scale := 3.0:
	set(v):
		image_scale = v
		queue_redraw()
@export var field_color := Color("6b4423")  ## garden soil colour
## > 0: the zone is a curved strip this many degrees wide around the planet
## (used by the garden so it can grow with land). 0: use the CollisionShape2D box.
@export var arc_degrees := 0.0:
	set(v):
		arc_degrees = v
		queue_redraw()
@export var editor_color := Color(0.3, 0.9, 0.3, 0.25)

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # crisp pixel art
	queue_redraw()
	if Engine.is_editor_hint():
		return
	add_to_group(kind)
	add_to_group("zones")
	monitorable = true
	monitoring = true

## True when the gardener's Feet area is inside this zone.
func has_gardener(gardener: Node2D) -> bool:
	if arc_degrees > 0.0:
		var c: Vector2 = get_parent().global_position
		var mine := (global_position - c).angle()
		var his := (gardener.global_position - c).angle()
		return absf(angle_difference(mine, his)) <= deg_to_rad(arc_degrees) / 2.0
	var feet := gardener.get_node_or_null("Feet") as Area2D
	return feet != null and overlaps_area(feet)

## width of the zone along the ground, in pixels
func ground_width() -> float:
	if arc_degrees > 0.0:
		return deg_to_rad(arc_degrees) * _planet_info()[1]
	return _shape_size().x

func _shape_size() -> Vector2:
	for c in get_children():
		if c is CollisionShape2D and c.shape is RectangleShape2D:
			return c.shape.size
	return Vector2(100, 80)

# planet centre and radius in this zone's local space
func _planet_info() -> Array:
	var p := get_parent()
	var r: float = p.get("radius") if p != null and p.get("radius") != null else 500.0
	var centre := transform.affine_inverse() * Vector2.ZERO
	return [centre, r]

func _draw() -> void:
	var info := _planet_info()
	var centre: Vector2 = info[0]
	var r: float = info[1]
	var size := _shape_size()
	var up := (-centre).normalized()                 # away from the planet
	var surface := centre + up * r                    # ground point under the zone

	if kind == "garden":
		_draw_field(centre, r, ground_width())

	if texture != null:
		var ts := texture.get_size() * image_scale
		# sit the image on the ground, standing up from the planet
		draw_set_transform(surface, up.angle() + PI / 2.0)
		draw_texture_rect(texture, Rect2(Vector2(-ts.x / 2.0, -ts.y + 4.0), ts), false)
		draw_set_transform(Vector2.ZERO, 0.0)

	if Engine.is_editor_hint() and arc_degrees > 0.0:  # curved outline: editor only
		var mid := (-centre).angle()
		var half := deg_to_rad(arc_degrees) / 2.0
		draw_arc(centre, r + 40.0, mid - half, mid + half, 48, Color(editor_color, 0.9), 2.0)
		draw_string(ThemeDB.fallback_font, surface + up * 50.0 - Vector2(24, 0),
			kind.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
	elif Engine.is_editor_hint():                     # area outline: editor only
		draw_rect(Rect2(-size / 2.0, size), editor_color)
		draw_rect(Rect2(-size / 2.0, size), Color(editor_color, 0.9), false, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(-size.x / 2.0 + 4, -size.y / 2.0 + 14),
			kind.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)

# brown soil strip that follows the curve of the planet
func _draw_field(centre: Vector2, r: float, width: float) -> void:
	var mid := (-centre).angle()
	var half := (width / 2.0) / r
	var pts := PackedVector2Array()
	var steps := 24
	for i in steps + 1:
		pts.append(centre + Vector2.from_angle(mid - half + 2.0 * half * i / steps) * (r + 4.0))
	for i in range(steps, -1, -1):
		pts.append(centre + Vector2.from_angle(mid - half + 2.0 * half * i / steps) * (r - 14.0))
	draw_colored_polygon(pts, field_color)
	draw_polyline(pts, field_color.darkened(0.4), 2.0, true)
	# furrows
	var rows := int(width / 18.0)
	for i in rows:
		var a := mid - half + 2.0 * half * (i + 0.5) / rows
		draw_line(centre + Vector2.from_angle(a) * (r - 11.0), centre + Vector2.from_angle(a) * (r + 2.0),
			field_color.darkened(0.35), 3.0)
