extends CanvasLayer
## Game over screen: blurred background, big game_over animation in the middle,
## Restart and Close buttons under it. Opens on Events.game_lost.

const GAME_OVER := preload("res://assets/art/animation_images/game_over.png")
const RESTART := preload("res://assets/art/animation_images/button_restart.png")
const CLOSE := preload("res://assets/art/animation_images/button_close.png")

const BLUR_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur = 3.0;
void fragment() {
	vec4 c = textureLod(screen_tex, SCREEN_UV, blur);
	COLOR = vec4(c.rgb * 0.6, 1.0);   // blurred and a bit darker
}
"""

@export var sign_scale := 3.5
@export var sign_fps := 8.0

var _sign: TextureRect
var _sign_frames: Array[AtlasTexture] = []
var _t := 0.0

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build()
	Events.game_lost.connect(open)

func _build() -> void:
	var blur := ColorRect.new()
	blur.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = BLUR_SHADER
	blur.material = mat
	add_child(blur)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 10)
	center.add_child(col)

	# big animated sign (8 frames of 128x96)
	for i in int(GAME_OVER.get_width() / 128):
		var a := AtlasTexture.new()
		a.atlas = GAME_OVER
		a.region = Rect2(i * 128, 0, 128, 96)
		_sign_frames.append(a)
	_sign = TextureRect.new()
	_sign.texture = _sign_frames[0]
	_sign.custom_minimum_size = Vector2(128, 96) * sign_scale
	_sign.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sign.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sign.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	col.add_child(_sign)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	col.add_child(row)

	var restart := _button(RESTART)
	restart.pressed.connect(_restart)
	row.add_child(restart)
	var close := _button(CLOSE)
	close.pressed.connect(_go_to_menu)
	row.add_child(close)

func _button(tex: Texture2D) -> AnimButton:
	var b := AnimButton.new()
	b.strip = tex
	b.frame_size = Vector2i(80, 32)
	b.draw_scale = 2.5
	return b

func open() -> void:
	if visible:
		return
	_t = 0.0
	visible = true
	get_tree().paused = true          # freeze the game behind the screen

func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	# play the sign drop once, then hold the last frames looping softly
	var f := int(_t * sign_fps)
	if f >= _sign_frames.size():
		f = _sign_frames.size() - 2 + (f % 2)
	_sign.texture = _sign_frames[f]

## Close: back to the main menu (quit() does nothing in a web browser)
func _go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
