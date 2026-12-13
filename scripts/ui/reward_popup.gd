extends CanvasLayer
## Reward notification: a card pops in the middle with a bounce, a spinning diamond,
## sparkles flying out, holds a few seconds, then floats up and fades.
## Opens on Events.reward_unlocked(title, text). Several rewards queue up.

const ICON := preload("res://assets/art/ui/icon_diamond.png")
const COLOR := Color("5fd3ff")

@export var hold_time := 3.0

var _card: PanelContainer
var _title: Label
var _text: Label
var _gem: TextureRect
var _sparkles: CPUParticles2D
var _queue: Array = []
var _busy := false

func _ready() -> void:
	layer = 45
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.07, 0.09, 0.22, 0.95)
	box.border_color = COLOR
	box.set_border_width_all(4)
	box.set_corner_radius_all(22)
	box.shadow_color = Color(COLOR, 0.45)
	box.shadow_size = 18
	box.content_margin_left = 28
	box.content_margin_right = 28
	box.content_margin_top = 16
	box.content_margin_bottom = 18
	_card.add_theme_stylebox_override("panel", box)
	center.add_child(_card)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 6)
	_card.add_child(col)

	var top := Label.new()
	top.text = "REWARD UNLOCKED"
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_theme_font_size_override("font_size", 14)
	top.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	col.add_child(top)

	_gem = TextureRect.new()
	_gem.texture = ICON
	_gem.custom_minimum_size = Vector2(72, 72)
	_gem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_gem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_gem)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 32)
	_title.add_theme_color_override("font_color", Color("ffe066"))
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_title.add_theme_constant_override("outline_size", 6)
	col.add_child(_title)

	_text = Label.new()
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.add_theme_font_size_override("font_size", 18)
	_text.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	col.add_child(_text)

	_sparkles = CPUParticles2D.new()
	_sparkles.emitting = false
	_sparkles.one_shot = true
	_sparkles.amount = 40
	_sparkles.lifetime = 1.0
	_sparkles.explosiveness = 0.9
	_sparkles.spread = 180.0
	_sparkles.gravity = Vector2(0, 120)
	_sparkles.initial_velocity_min = 180.0
	_sparkles.initial_velocity_max = 360.0
	_sparkles.scale_amount_min = 3.0
	_sparkles.scale_amount_max = 6.0
	var grad := Gradient.new()
	grad.set_color(0, Color("fff6a0"))
	grad.set_color(1, Color(COLOR, 0.0))
	_sparkles.color_ramp = grad
	add_child(_sparkles)

	_card.modulate.a = 0.0
	Events.reward_unlocked.connect(_on_reward)

func _on_reward(title: String, text: String) -> void:
	_queue.append([title, text])
	if not _busy:
		_next()

func _next() -> void:
	if _queue.is_empty():
		_busy = false
		return
	_busy = true
	var r: Array = _queue.pop_front()
	_title.text = r[0]
	_text.text = r[1]
	await get_tree().process_frame          # let the card take its size
	_card.pivot_offset = _card.size / 2.0
	_gem.pivot_offset = _gem.size / 2.0

	# pop in with a bounce
	_card.modulate.a = 1.0
	_card.scale = Vector2(0.2, 0.2)
	_card.position.y = 0.0
	var tw := create_tween()
	tw.tween_property(_card, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_sparkles.position = get_viewport().get_visible_rect().size / 2.0
	_sparkles.restart()
	_sparkles.emitting = true

	# spin + pulse the diamond while it is shown
	var spin := create_tween().set_loops(int(hold_time / 0.6) + 1)
	spin.tween_property(_gem, "scale", Vector2(1.2, 1.2), 0.3)
	spin.tween_property(_gem, "scale", Vector2.ONE, 0.3)

	await get_tree().create_timer(0.5 + hold_time).timeout
	spin.kill()
	_gem.scale = Vector2.ONE

	# float up and fade
	var out := create_tween().set_parallel()
	out.tween_property(_card, "position:y", _card.position.y - 60.0, 0.5)
	out.tween_property(_card, "modulate:a", 0.0, 0.5)
	await out.finished
	_next()
