extends AudioStreamPlayer
## Plays walking.mp3 while the player is moving the character.


func _ready() -> void:
	finished.connect(_on_finished)


func _process(_delta: float) -> void:
	var input := Input.get_vector("left", "right", "up", "down")
	if input.length() > 0.05:
		if not playing:
			play()
	elif playing:
		stop()


func _on_finished() -> void:
	var input := Input.get_vector("left", "right", "up", "down")
	if input.length() > 0.05:
		play()
