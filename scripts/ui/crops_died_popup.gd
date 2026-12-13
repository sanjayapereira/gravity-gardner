extends CanvasLayer
## "Crops died" notice: plays the plant_dead strip (crops_died.png, 8 frames of 160x96)
## once at 4 fps in the middle of the screen, then fades out. Opens on Events.crops_died.

const SHEET := preload("res://assets/art/animation_images/crops_died.png")
const FRAME := Vector2(160, 96)

@export var fps := 4.0
@export var draw_scale := 2.5
@export var hold_time := 0.6      # stays on the last frame a moment before fading

var _rect: TextureRect
var _frames: Array[AtlasTexture] = []
var _t := 0.0
var _playing := false
var _tween: Tween

func _ready() -> void:
	layer = 40
	for i in int(SHEET.get_width() / FRAME.x):
		var a := AtlasTexture.new()
		a.atlas = SHEET
		a.region = Rect2(i * FRAME.x, 0, FRAME.x, FRAME.y)
		_frames.append(a)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_rect = TextureRect.new()
	_rect.texture = _frames[0]
	_rect.custom_minimum_size = FRAME * draw_scale
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_rect)
	_rect.modulate.a = 0.0
	Events.crops_died.connect(play)

func play() -> void:
	if _tween:
		_tween.kill()
	_t = 0.0
	_playing = true
	_rect.texture = _frames[0]
	_rect.modulate.a = 1.0

func _process(delta: float) -> void:
	if not _playing:
		return
	_t += delta
	var f := int(_t * fps)
	if f < _frames.size():
		_rect.texture = _frames[f]
		return
	_playing = false                       # played once: hold, then fade
	_rect.texture = _frames[_frames.size() - 1]
	_tween = create_tween()
	_tween.tween_interval(hold_time)
	_tween.tween_property(_rect, "modulate:a", 0.0, 0.4)
