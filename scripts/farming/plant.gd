extends Node2D
## One plant in the garden. Life cycle:
##   plant_grow (once) -> wait wave_delay -> plant_waving for water_window seconds
##   watered in time:
##     plant_fruit (once) -> pumpkin_star  ripe_time s   = RIPE      (E picks a GOOD pumpkin)
##     plant_oversize (once) -> pumpkin_oversize over_time s = OVERSIZE (E picks a ROTTEN one)
##     pumpkin_rot (once) -> "pumpkin wasted" -> removed
##   not watered:
##     plant wilt (once) -> dry_waving dry_time s -> removed
##     (watering during plant wilt / dry_waving still saves it -> pumpkin path)
## Plants planted with one P press share a land_id (water / pick work per land).
## Animations come from plant.tscn; the pumpkin ones are borrowed from plants.tscn.

signal started_waving(plant: Node2D)
signal ripened(plant: Node2D)
signal oversized(plant: Node2D)
signal died(plant: Node2D)     # not watered
signal wasted(plant: Node2D)   # pumpkin rotted, never picked

enum Stage { GROWING, WAVING, FRUITING, RIPE, OVERSIZE, ROTTING, WILTING, DEAD }

const FRUIT_SCENE := preload("res://scenes/farming/plants.tscn")

@export var wave_delay := 5.0       # after plant_grow, before waving starts
@export var water_window := 20.0     # plant_waving time: water during this
@export var dry_time := 30.0        # dry_waving time before it disappears
@export var storm_dry_time := 30.0  # dry_waving time when a storm dried the soil
@export var ripe_time := 30.0       # pumpkin_star: best price
@export var over_time := 20.0       # pumpkin_oversize: last chance (rotten price)
@export var sprite_scale := 1.5

var planet: Node2D
var land_id := 0
var stage: int = Stage.GROWING
var watered := false
var _storm_hit := false   # dried by a storm: longer dry_waving
var _dried := false   # storm dried the soil: skip to wilt / dry_waving

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var _plant_frames: SpriteFrames
var _fruit_frames: SpriteFrames

func _ready() -> void:
	add_to_group("plants")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	sprite.position = Vector2(0, -30.0 * sprite_scale)   # soil line of the 64px frame on the ground
	_plant_frames = sprite.sprite_frames
	var tmp := FRUIT_SCENE.instantiate()
	var fs := tmp.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if fs != null:
		_fruit_frames = fs.sprite_frames
	tmp.free()
	_life()

# play from whichever frame set has this animation
func _show(anim: String) -> void:
	if _plant_frames.has_animation(anim):
		sprite.sprite_frames = _plant_frames
	elif _fruit_frames != null and _fruit_frames.has_animation(anim):
		sprite.sprite_frames = _fruit_frames
	else:
		push_warning("plant: missing animation " + anim)
		return
	sprite.play(anim)

func _show_once(anim: String) -> void:
	_show(anim)
	if sprite.sprite_frames.has_animation(anim) and sprite.animation == anim:
		sprite.sprite_frames.set_animation_loop(anim, false)
		await sprite.animation_finished

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _life() -> void:
	await _show_once("plant_grow")
	var wait_left := wave_delay
	while wait_left > 0.0 and not _dried:
		await _wait(0.1)
		if not is_inside_tree(): return
		wait_left -= 0.1

	stage = Stage.WAVING
	_show("plant_waving")
	started_waving.emit(self)
	var window_left := water_window
	while window_left > 0.0 and not _dried:   # a storm ends the window early
		await _wait(0.1)
		if not is_inside_tree(): return
		window_left -= 0.1
	_dried = false

	if not watered:
		stage = Stage.WILTING              # last chance: watering now still saves it
		await _show_once("plant wilt")
		if not is_inside_tree(): return
		if not watered:
			_show("dry_waving")
			var left := storm_dry_time if _storm_hit else dry_time
			_storm_hit = false
			while left > 0.0 and not watered:   # watered during dry_waving -> saved
				await _wait(0.1)
				if not is_inside_tree(): return
				left -= 0.1
		if not watered:
			stage = Stage.DEAD
			died.emit(self)
			queue_free()                   # frees the spot for new seeds
			return

	_grow_pumpkin()

func _grow_pumpkin() -> void:
	stage = Stage.FRUITING
	modulate = Color.WHITE
	await _show_once("plant_fruit")
	if not is_inside_tree(): return

	stage = Stage.RIPE                     # best price
	_show("pumpkin_star")
	ripened.emit(self)
	await _wait(ripe_time)
	if not is_inside_tree(): return

	await _show_once("plant_oversize")
	if not is_inside_tree(): return
	stage = Stage.OVERSIZE                 # still pickable, rotten price
	_show("pumpkin_oversize")
	oversized.emit(self)
	await _wait(over_time)
	if not is_inside_tree(): return

	stage = Stage.ROTTING
	await _show_once("pumpkin_rot")
	if not is_inside_tree(): return
	stage = Stage.DEAD
	wasted.emit(self)
	queue_free()

## Storm dries the soil: a watered plant that has no pumpkin yet loses its water
## and goes straight to plant wilt -> dry_waving. Water it again there to save it.
## Returns true if this plant was dried.
func dry_out() -> bool:
	if stage != Stage.GROWING and stage != Stage.WAVING:
		return false
	watered = false
	_dried = true
	_storm_hit = true
	modulate = Color.WHITE
	return true

## True while watering still helps (also while wilting / dry_waving: it saves the plant).
func can_water() -> bool:
	return stage == Stage.GROWING or stage == Stage.WAVING or stage == Stage.WILTING

func can_pick() -> bool:
	return stage == Stage.RIPE or stage == Stage.OVERSIZE

func water() -> void:
	if can_water():
		watered = true
		modulate = Color(0.85, 0.95, 1.0)   # slight blue tint: this one is watered
