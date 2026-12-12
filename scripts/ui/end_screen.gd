extends Control
## End screen showing result summary and a Play Again button.

const MAIN_SCENE_PATH := "res://scenes/main/main.tscn"

@onready var _header_label: Label = $CenterContainer/VBoxContainer/HeaderLabel
@onready var _summary_label: Label = $CenterContainer/VBoxContainer/SummaryLabel
@onready var _play_again_btn: Button = $CenterContainer/VBoxContainer/PlayAgainButton


func _ready() -> void:
	_play_again_btn.pressed.connect(_on_play_again_pressed)
	_summary_label.text = "Total Earnings: $%d" % GameState.money


func show_result(won: bool, money: int = -1) -> void:
	var final_money := GameState.money if money < 0 else money
	_header_label.text = "GARDEN COMPLETE!" if won else "TIME'S UP!"
	_summary_label.text = "Total Earnings: $%d" % final_money
	visible = true


func _on_play_again_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)
