extends Node

@export var planet: Node2D
@export var gardener: Node2D
@export var plant_scene: PackedScene
@export var reach := 45.0
@export var min_gap := 36.0
@export var start_money := 1
@export var seed_pack_size := 5
@export var seed_pack_price := 1
@export var bucket_capacity := 3
@export var basket_capacity := 6
@export var crop_price := 10

var held := ""            # "", "bucket", "seeds" or "basket"
var bucket_water := 0
var pouch_seeds := 0
var basket_crops := 0

func _ready() -> void:
	GameState.money = start_money
	await get_tree().process_frame
	# bucket and basket start in the store room (or next to the farmer if there is none)
	var home: float = gardener.angle
	var stores := get_tree().get_nodes_in_group("store")
	if stores.size() > 0:
		home = (stores[0].global_position - planet.global_position).angle()
	_spawn_pickup("bucket", 0, home + 0.06)
	_spawn_pickup("basket", 0, home - 0.06)

func _unhandled_input(event: InputEvent) -> void:
	if gardener.busy:
		return
	if event.is_action_pressed("pickup"):
		_pickup_or_drop()
	elif event.is_action_pressed("buy"):
		_buy()
	elif event.is_action_pressed("plant"):
		_plant()
	elif event.is_action_pressed("fill"):
		_fill()
	elif event.is_action_pressed("water"):
		_water()
	elif event.is_action_pressed("harvest"):
		_harvest()

# ---------- helpers ----------
func _nearest(group: String) -> Node2D:
	var best: Node2D = null
	var best_d: float = reach
	for n in get_tree().get_nodes_in_group(group):
		var d: float = n.global_position.distance_to(gardener.global_position)
		if d < best_d:
			best_d = d
			best = n
	return best

# true if the farmer stands inside a zone of this kind (garden / market / well).
# Area2D zones are checked by overlap; plain nodes in the group fall back to distance.
func _in_zone(kind: String) -> bool:
	for z in get_tree().get_nodes_in_group(kind):
		if z.has_method("has_gardener"):
			if z.has_gardener(gardener):
				return true
		elif z is Node2D and z.global_position.distance_to(gardener.global_position) < reach:
			return true
	return false

func _sync() -> void:
	gardener.held = held

func _get_amount(kind: String) -> int:
	match kind:
		"bucket":
			return bucket_water
		"seeds":
			return pouch_seeds
		"basket":
			return basket_crops
	return 0

func _set_amount(kind: String, value: int) -> void:
	match kind:
		"bucket":
			bucket_water = value
		"seeds":
			pouch_seeds = value
		"basket":
			basket_crops = value

func _spawn_pickup(kind: String, amount: int, at_angle: float) -> void:
	var pk := PickupItem.new()
	pk.kind = kind
	pk.amount = amount
	planet.add_child(pk)
	pk.global_position = planet.global_position + Vector2.from_angle(at_angle) * planet.radius
	pk.global_rotation = at_angle + PI / 2.0

# ---------- E: sell, drop, or pick up ----------
func _pickup_or_drop() -> void:
	# holding the basket at the market: sell the crops, keep the basket
	print("E pressed. held=", held, " pickups=", get_tree().get_nodes_in_group("pickups").size())
	var near := _nearest("pickups")
	print("nearest pickup: ", near)
	if held == "basket" and basket_crops > 0 and _in_zone("market"):
		GameState.money += basket_crops * crop_price
		Events.money_changed.emit(GameState.money)
		basket_crops = 0
		gardener.play_action("sell")
		return

	# holding something: drop it where you stand
	if held != "":
		_spawn_pickup(held, _get_amount(held), gardener.angle)
		_set_amount(held, 0)
		held = ""
		_sync()
		gardener.play_action("drop")
		return

	# empty hands: pick up the nearest item
	var pk: Node2D = _nearest("pickups")
	if pk != null:
		held = pk.kind
		_set_amount(held, pk.amount)
		pk.queue_free()
		_sync()
		gardener.play_action("pickup")

# ---------- B: buy seeds ----------
func _buy() -> void:
	if not _in_zone("market") or held != "":
		return
	if GameState.money < seed_pack_price:
		return
	GameState.money -= seed_pack_price
	Events.money_changed.emit(GameState.money)
	held = "seeds"
	pouch_seeds = seed_pack_size
	_sync()
	gardener.play_action("pickup")

# ---------- P: plant ----------
func _plant() -> void:
	if held != "seeds" or pouch_seeds <= 0:
		return
	if not _in_zone("garden"):
		return                    # can only plant inside the garden area
	for other in get_tree().get_nodes_in_group("plants"):
		if other.global_position.distance_to(gardener.global_position) < min_gap:
			return
	pouch_seeds -= 1
	if pouch_seeds == 0:
		held = ""                 # empty pouch disappears
	_sync()
	gardener.play_action("plant_left")

	var p: Node2D = plant_scene.instantiate()
	planet.get_node("Plants").add_child(p)
	p.planet = planet
	p.global_position = gardener.global_position - Vector2.from_angle(gardener.angle) * 10.0
	p.global_rotation = gardener.global_rotation

# ---------- F: fill bucket ----------
func _fill() -> void:
	if held != "bucket" or not _in_zone("well"):
		return
	bucket_water = bucket_capacity
	gardener.play_action("waterfill_left")
	print("Bucket filled: ", bucket_water)

# ---------- O: water ----------
func _water() -> void:
	if held != "bucket" or bucket_water <= 0:
		return
	var plant: Node2D = _nearest("plants")
	if plant == null or plant.stage != plant.Stage.GROWING or plant.watered:
		return
	plant.water()
	bucket_water -= 1
	gardener.play_action("watering_left")

# ---------- H: harvest ----------
func _harvest() -> void:
	if held != "basket" or basket_crops >= basket_capacity:
		return
	var plant: Node2D = _nearest("plants")
	if plant == null or plant.stage != plant.Stage.RIPE:
		return
	plant.queue_free()
	basket_crops += 1
	Events.plant_harvested.emit("crop")
	gardener.play_action("harvest")
