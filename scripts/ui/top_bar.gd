extends HBoxContainer
## Cute resource bars at the top of the screen: coins, seeds, pumpkins.
## Coins come from GameState.money; seeds and pumpkins from the Interaction node.

@export var interaction: Node

const ICONS := {
	"coins": preload("res://assets/art/ui/icon_coin.png"),
	"seeds": preload("res://assets/art/ui/icon_seeds.png"),
	"pumpkins": preload("res://assets/art/ui/icon_pumpkin.png"),
	"oversize": preload("res://assets/art/ui/icon_pumpkin_over.png"),
	"land": preload("res://assets/art/ui/icon_land.png"),
}
const COLORS := {
	"coins": Color("f6c343"),
	"seeds": Color("8bc34a"),
	"pumpkins": Color("ff8a3d"),
	"oversize": Color("a8794a"),
	"land": Color("b07a4a"),
}

var _labels := {}
var _toast: Label
var _toast_tween: Tween

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	for key in ICONS:
		add_child(_make_pill(key))
	_make_toast()
	Events.show_message.connect(_show_message)

# message bubble under the bar (errors like "No pumpkins to sell!")
func _make_toast() -> void:
	_toast = Label.new()
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 18)
	_toast.add_theme_color_override("font_color", Color("ffe3e3"))
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.55, 0.12, 0.15, 0.9)
	box.border_color = Color("ff8a8a")
	box.set_border_width_all(2)
	box.set_corner_radius_all(12)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	_toast.add_theme_stylebox_override("normal", box)
	_toast.modulate.a = 0.0
	add_child.call_deferred(_toast)
	_toast.top_level = true          # not laid out by the bar's row

func _show_message(text: String) -> void:
	_toast.text = text
	_toast.reset_size()
	var vp := get_viewport_rect().size
	_toast.position = Vector2((vp.x - _toast.size.x) / 2.0, global_position.y + size.y + 10.0)
	if _toast_tween:
		_toast_tween.kill()
	_toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.6)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)

func _make_pill(key: String) -> PanelContainer:
	var pill := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.12, 0.1, 0.16, 0.8)
	box.border_color = COLORS[key]
	box.set_border_width_all(2)
	box.set_corner_radius_all(14)
	box.content_margin_left = 6
	box.content_margin_right = 12
	box.content_margin_top = 3
	box.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", box)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	pill.add_child(row)

	var icon := TextureRect.new()
	icon.texture = ICONS[key]
	icon.custom_minimum_size = Vector2(24, 24)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST     # crisp pixels
	row.add_child(icon)

	var label := Label.new()
	label.text = "0"
	label.custom_minimum_size = Vector2(28, 0)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", COLORS[key].lightened(0.3))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 4)
	row.add_child(label)
	_labels[key] = label
	return pill

func _process(_delta: float) -> void:
	_show_value("coins", GameState.money)
	if interaction != null:
		_show_value("seeds", interaction.get("pouch_seeds"))
		_show_value("land", interaction.get("land"))
		if interaction.has_method("good_total"):
			_show_value("pumpkins", interaction.good_total())     # good pumpkins (1 coin)
			_show_value("oversize", interaction.over_total())     # oversize pumpkins (0.2 coin)

func _show_value(key: String, value) -> void:
	var v: float = float(value) if value != null else 0.0
	# whole numbers show as "3", fractions as "1.2"
	var t := str(int(v)) if is_equal_approx(v, roundf(v)) else String.num(v, 2)
	var label: Label = _labels[key]
	if label.text != t:
		label.text = t
		# little pop when the number changes
		label.pivot_offset = label.size / 2.0
		var tw := create_tween()
		label.scale = Vector2(1.35, 1.35)
		tw.tween_property(label, "scale", Vector2.ONE, 0.2)
