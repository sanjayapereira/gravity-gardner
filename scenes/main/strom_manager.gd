extends Node

@export var planet: Node2D
@export var gardener: Node2D
@export var min_calm := 30.0
@export var max_calm := 60.0
@export var min_storm := 5.0
@export var max_storm := 10.0
@export var warning_time := 1.5   # gives the player a moment to react

func _ready() -> void:
	_run_storms()

func _run_storms() -> void:
	while true:
		await get_tree().create_timer(randf_range(min_calm, max_calm)).timeout
		if not is_inside_tree(): return

		var storm_type := randi() % 2
		Events.storm_started.emit()                 # P3 can flash the screen / play a sound here
		await get_tree().create_timer(warning_time).timeout
		if not is_inside_tree(): return

		if storm_type == 0:
			var offsets := [PI / 2, PI, 3.0 * PI / 2.0]
			gardener.control_offset = offsets.pick_random()   # controls rotate
		else:
			planet.spin_multiplier = -1.0                      # spin reverses

		await get_tree().create_timer(randf_range(min_storm, max_storm)).timeout
		if not is_inside_tree(): return

		gardener.control_offset = 0.0
		planet.spin_multiplier = 1.0
		Events.storm_ended.emit()
