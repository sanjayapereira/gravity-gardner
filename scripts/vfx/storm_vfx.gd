extends CanvasLayer
## Manages screen-space storm tint (#4A2574), storm wind particles, and watering droplets helper.

const STORM_TINT_ALPHA := 0.28

@onready var _storm_tint: ColorRect = $StormTint
@onready var _wind_particles: CPUParticles2D = $StormWindParticles
@onready var _water_droplets: CPUParticles2D = get_node_or_null("../WaterDroplets")

var _tween: Tween


func _ready() -> void:
	if _storm_tint:
		_storm_tint.color.a = 0.0
	if _wind_particles:
		_wind_particles.emitting = false
	Events.storm_started.connect(_on_storm_started)
	Events.storm_ended.connect(_on_storm_ended)


func play_water_droplets(world_pos: Vector2) -> void:
	if _water_droplets == null:
		return
	_water_droplets.global_position = world_pos
	_water_droplets.restart()
	_water_droplets.emitting = true


func _on_storm_started() -> void:
	if _wind_particles:
		_wind_particles.emitting = true
	_fade_tint(STORM_TINT_ALPHA, 0.35)


func _on_storm_ended() -> void:
	if _wind_particles:
		_wind_particles.emitting = false
	_fade_tint(0.0, 0.5)


func _fade_tint(target_alpha: float, duration: float) -> void:
	if _storm_tint == null:
		return
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_storm_tint, "color:a", target_alpha, duration)
