extends Node

@export var target_money := 200
@export var time_limit := 0.0      # seconds; 0 = no time limit (player can take as long as they like)

var time_left := 0.0
var finished := false

func _ready() -> void:
	GameState.money = 0
	time_left = time_limit

func _process(delta: float) -> void:
	if finished:
		return
	time_left -= delta
	if GameState.money >= target_money:
		_end(true)
	elif time_limit > 0.0 and time_left <= 0.0:
		_end(false)

func _end(won: bool) -> void:
	finished = true
	if won:
		Events.game_won.emit()
		print("YOU WIN")
	else:
		Events.game_lost.emit()
		print("TIME'S UP")
