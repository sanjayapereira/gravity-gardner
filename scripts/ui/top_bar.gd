extends HBoxContainer
## Cute resource bars at the top of the screen: coins, seeds, pumpkins.
## Coins come from GameState.money; seeds and pumpkins from the Interaction node.

@export var interaction: Node

const ICONS := {
	"coins": preload("res://assets/art/ui/icon_coin.png"),
	"seeds": preload("res://assets/art/ui/icon_seeds.png"),
	"pumpkins": preload("res://assets/art/ui/icon_pumpkin.png"),
}
const COLORS := {
	"coins": Color("f6c343"),
	"seeds": Color("8bc34a"),
	"pumpkins": Color("ff8a3d"),
}

var _labels := {}

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	for key in ICONS:
		add_child(_make_pill(key))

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
		_show_value("pumpkins", interaction.get("basket_crops"))

func _show_value(key: String, value) -> void:
	var t := str(int(value if value != null else 0))
	var label: Label = _labels[key]
	if label.text != t:
		label.text = t
		# little pop when the number changes
		label.pivot_offset = label.size / 2.0
		var tw := create_tween()
		label.scale = Vector2(1.35, 1.35)
		tw.tween_property(label, "scale", Vector2.ONE, 0.2)
