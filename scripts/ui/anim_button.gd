extends TextureButton
class_name AnimButton
## A button whose picture is an animated sprite strip (frames side by side).
## Keeps animating even while the game is paused.

@export var strip: Texture2D
@export var frame_size := Vector2i(80, 32)
@export var fps := 8.0
@export var draw_scale := 2.0

var _frames: Array[AtlasTexture] = []
var _t := 0.0

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	focus_mode = Control.FOCUS_NONE
	ignore_texture_size = true
	stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _ready() -> void:
	set_strip(strip)
	mouse_entered.connect(func(): modulate = Color(1.15, 1.15, 1.15))
	mouse_exited.connect(func(): modulate = Color.WHITE)
	button_down.connect(func(): scale = Vector2(0.94, 0.94))
	button_up.connect(func(): scale = Vector2.ONE)

func set_strip(tex: Texture2D) -> void:
	strip = tex
	_frames.clear()
	if strip == null:
		return
	var count := int(strip.get_width() / frame_size.x)
	for i in count:
		var a := AtlasTexture.new()
		a.atlas = strip
		a.region = Rect2(i * frame_size.x, 0, frame_size.x, frame_size.y)
		_frames.append(a)
	custom_minimum_size = Vector2(frame_size) * draw_scale
	pivot_offset = custom_minimum_size / 2.0
	_t = 0.0
	texture_normal = _frames[0]

func _process(delta: float) -> void:
	if _frames.is_empty():
		return
	_t += delta
	texture_normal = _frames[int(_t * fps) % _frames.size()]
