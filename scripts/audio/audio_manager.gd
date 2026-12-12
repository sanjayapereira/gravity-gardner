extends Node
## Manages looping ambient music and named SFX playback.

@onready var _music_player: AudioStreamPlayer = $MusicPlayer
@onready var _sfx_players: Dictionary = {
	"plant": $PlantSFX,
	"water": $WaterSFX,
	"refill": $RefillSFX,
	"harvest": $HarvestSFX,
	"sell": $SellSFX,
	"upgrade": $UpgradeSFX,
	"storm": $StormSFX,
	"overgrow": $OvergrowSFX,
	"ui_click": $UIClickSFX,
	"win": $WinSFX,
}


func _ready() -> void:
	if _music_player:
		_music_player.finished.connect(_on_music_finished)
		if not _music_player.playing:
			_music_player.play()

	Events.plant_harvested.connect(_on_plant_harvested)
	Events.upgrade_bought.connect(_on_upgrade_bought)
	Events.storm_started.connect(_on_storm_started)
	Events.game_won.connect(_on_game_won)

	# Connect optional gameplay signals if defined on Events by P1/P2.
	_connect_optional("plant_planted", "plant")
	_connect_optional("plant_watered", "water")
	_connect_optional("can_refilled", "refill")
	_connect_optional("crop_sold", "sell")
	_connect_optional("plant_overgrown", "overgrow")


func play_sfx(sfx_name: String) -> void:
	var player: AudioStreamPlayer = _sfx_players.get(sfx_name)
	if player:
		player.play()


func _on_music_finished() -> void:
	if _music_player:
		_music_player.play()


func _on_plant_harvested(_crop_id: String) -> void:
	play_sfx("harvest")


func _on_upgrade_bought(_id: String) -> void:
	play_sfx("upgrade")


func _on_storm_started() -> void:
	play_sfx("storm")


func _on_game_won() -> void:
	play_sfx("win")


func _connect_optional(signal_name: String, sfx_name: String) -> void:
	if Events.has_signal(signal_name):
		Events.connect(signal_name, func(): play_sfx(sfx_name))
