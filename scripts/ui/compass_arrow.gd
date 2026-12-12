extends Sprite2D
## Gently bobs the "Up" compass arrow above the gardener.

@export var base_y := -48.0
@export var bob_amplitude := 4.0
@export var bob_speed := 3.0

var _time := 0.0


func _ready() -> void:
	position.y = base_y


func _process(delta: float) -> void:
	_time += delta
	position.y = base_y + sin(_time * bob_speed) * bob_amplitude
