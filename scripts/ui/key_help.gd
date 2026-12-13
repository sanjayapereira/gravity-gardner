extends VBoxContainer
## Key guide on the left side of the screen, with a toggle to show / hide it.

const KEYS := [
	["W A S D", "Walk"],
	["E", "Pick up / drop / store"],
	["B", "Buy 5 seeds (stall)"],
	["V", "Sell pumpkins (stall)"],
	["N", "Buy land (stall)"],
	["P", "Plant 5 seeds (garden)"],
	["F", "Fill water (well)"],
	["O", "Water a land (garden)"],
	["C", "Camera: farmer / whole planet"],
	["Wheel", "Zoom"],
]

var _panel: PanelContainer

func _ready() -> void:
	add_theme_constant_override("separation", 6)

	var toggle := CheckButton.new()
	toggle.text = "Show keys"
	toggle.button_pressed = true
	toggle.focus_mode = Control.FOCUS_NONE          # don't steal Space / Enter from the game
	toggle.add_theme_font_size_override("font_size", 14)
	toggle.toggled.connect(func(on: bool): _panel.visible = on)
	add_child(toggle)

	_panel = PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.12, 0.1, 0.16, 0.75)
	box.set_corner_radius_all(10)
	box.content_margin_left = 10
	box.content_margin_right = 12
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	_panel.add_theme_stylebox_override("panel", box)
	add_child(_panel)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 4)
	_panel.add_child(grid)

	for row in KEYS:
		grid.add_child(_key_cap(row[0]))
		var l := Label.new()
		l.text = row[1]
		l.add_theme_font_size_override("font_size", 14)
		l.add_theme_color_override("font_color", Color("e8e4f0"))
		grid.add_child(l)

# little keyboard-key looking label
func _key_cap(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(28, 0)
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color("2a2433"))
	var cap := StyleBoxFlat.new()
	cap.bg_color = Color("f3e9c6")
	cap.border_color = Color("b8a77a")
	cap.border_width_bottom = 3
	cap.set_corner_radius_all(5)
	cap.content_margin_left = 6
	cap.content_margin_right = 6
	l.add_theme_stylebox_override("normal", cap)
	return l
