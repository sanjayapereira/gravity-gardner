extends PanelContainer
## Big diamond bar next to the compass.
## Shows diamonds (0.1 per 5 good pumpkins sold), a 5-dot progress row toward the next 0.1,
## and a hint for the next reward. Sparkles when a diamond is gained.

const ICON := preload("res://assets/art/ui/icon_diamond.png")
const COLOR := Color("5fd3ff")

@export var interaction: Node

var _value: Label
var _hint: Label
var _icon: TextureRect
var _dots: Array[ColorRect] = []
var _sparkle_t := 0.0

func _ready() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.08, 0.1, 0.2, 0.88)
	box.border_color = COLOR
	box.set_border_width_all(3)
	box.set_corner_radius_all(18)
	box.content_margin_left = 10
	box.content_margin_right = 16
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	add_theme_stylebox_override("panel", box)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)

	_icon = TextureRect.new()
	_icon.texture = ICON
	_icon.custom_minimum_size = Vector2(44, 44)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(_icon)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	row.add_child(col)

	_value = Label.new()
	_value.text = "0.0"
	_value.add_theme_font_size_override("font_size", 28)
	_value.add_theme_color_override("font_color", COLOR.lightened(0.4))
	_value.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_value.add_theme_constant_override("outline_size", 5)
	col.add_child(_value)

	# 5 dots = good pumpkins sold toward the next 0.1
	var dots := HBoxContainer.new()
	dots.add_theme_constant_override("separation", 4)
	col.add_child(dots)
	for i in 5:
		var d := ColorRect.new()
		d.custom_minimum_size = Vector2(12, 8)
		d.color = Color(1, 1, 1, 0.15)
		dots.add_child(d)
		_dots.append(d)

	_hint = Label.new()
	_hint.add_theme_font_size_override("font_size", 12)
	_hint.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0, 0.85))
	col.add_child(_hint)

	Events.diamond_gained.connect(_on_gained)

func _process(delta: float) -> void:
	if interaction == null:
		return
	_value.text = "%.1f" % interaction.diamonds()
	var prog: int = interaction.good_sold_progress
	for i in _dots.size():
		_dots[i].color = Color("ff8a3d") if i < prog else Color(1, 1, 1, 0.15)
	var nxt: Array = interaction.next_reward()
	_hint.text = "next %.1f: %s" % [nxt[0] / 10.0, nxt[1]] if not nxt.is_empty() else "all rewards unlocked!"

	# gentle shine on the icon, stronger right after a gain
	_sparkle_t = maxf(_sparkle_t - delta, 0.0)
	var glow := 1.0 + 0.15 * sin(Time.get_ticks_msec() / 300.0) + _sparkle_t * 0.8
	_icon.modulate = Color(glow, glow, glow)

func _on_gained() -> void:
	_sparkle_t = 1.0
	pivot_offset = size / 2.0
	var tw := create_tween()
	scale = Vector2(1.25, 1.25)
	tw.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# "+0.1" floats up from the bar
	var plus := Label.new()
	plus.text = "+0.1"
	plus.add_theme_font_size_override("font_size", 22)
	plus.add_theme_color_override("font_color", COLOR.lightened(0.5))
	plus.add_theme_color_override("font_outline_color", Color.BLACK)
	plus.add_theme_constant_override("outline_size", 4)
	plus.top_level = true
	plus.position = global_position + Vector2(size.x - 30, 0)
	add_child(plus)
	var t2 := plus.create_tween().set_parallel()
	t2.tween_property(plus, "position:y", plus.position.y - 40, 0.9)
	t2.tween_property(plus, "modulate:a", 0.0, 0.9)
	t2.chain().tween_callback(plus.queue_free)
