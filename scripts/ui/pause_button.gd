extends AnimButton
## Small animated Pause button in the bottom-right corner.
## Pressed: pauses the game and turns into a Resume button (and back).

const PAUSE := preload("res://assets/art/animation_images/button_pause.png")
const RESUME := preload("res://assets/art/animation_images/button_resume.png")

func _ready() -> void:
	strip = PAUSE
	frame_size = Vector2i(80, 32)
	draw_scale = 1.25
	fps = 2.0              # slow, so it doesn't distract from the game
	super._ready()
	pressed.connect(_toggle)

func _toggle() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	set_strip(RESUME if paused else PAUSE)
