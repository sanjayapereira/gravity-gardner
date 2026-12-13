extends Node

@export var planet: Node2D
@export var gardener: Node2D
@export var plant_scene: PackedScene
@export var reach := 45.0
@export var min_gap := 36.0
@export var start_money := 1.0
@export var seed_pack_size := 5            # B: seeds you get per pack
@export var seed_pack_price := 1.0         # B: coins per pack
@export var good_pumpkin_price := 1.0      # V: coins per proper pumpkin
@export var rot_pumpkin_price := 0.2       # V: coins per rotten pumpkin
@export var land_price := 10.0             # N: coins per land
@export var land_degrees := 36.0           # how much of the planet one land covers
@export var max_garden_degrees := 180.0    # garden can't grow past this
@export var bucket_capacity := 1          # one fill waters one land

var held := ""            # "", "bucket", "seeds" or "basket"
var bucket_water := 0
var pouch_seeds := 0
var basket_crops := 0      # pumpkins in hands: good
var basket_rotten := 0     # pumpkins in hands: rotten (picked while oversize)
var stored_good := 0       # pumpkins in the store room
var stored_rot := 0

func good_total() -> int:          # good pumpkins: hands + store
	return basket_crops + stored_good

func over_total() -> int:          # oversize (rotten-price) pumpkins: hands + store
	return basket_rotten + stored_rot

func pumpkin_total() -> int:
	return basket_crops + basket_rotten + stored_good + stored_rot
var land := 1              # each land = plants_per_batch spots in the garden

# ---------- rewards: diamonds ----------
# every 5 GOOD pumpkins sold = +0.1 diamond (kept in tenths so there are no float errors)
const PUMPKINS_PER_DIAMOND := 5
const REWARD_BIG_BUCKET := 8      # 0.8: one water covers 2 lands
const REWARD_BIG_CARRY := 12      # 1.2: carry 10 pumpkins
const REWARD_DOUBLE_PLANT := 16   # 1.6: plant 2 lands (10 plants) with one P
var diamond_tenths := 0
var good_sold_progress := 0       # good pumpkins sold toward the next 0.1
var water_lands := 1              # lands one water covers
var carry_max := 5                # pumpkins you can carry
var plant_lands := 1              # lands one P press plants

func diamonds() -> float:
	return diamond_tenths / 10.0

## the next reward the diamond bar should hint at: [tenths, text] or [] when all are unlocked
func next_reward() -> Array:
	if diamond_tenths < REWARD_BIG_BUCKET: return [REWARD_BIG_BUCKET, "Big bucket"]
	if diamond_tenths < REWARD_BIG_CARRY: return [REWARD_BIG_CARRY, "Carry 10"]
	if diamond_tenths < REWARD_DOUBLE_PLANT: return [REWARD_DOUBLE_PLANT, "Plant 10"]
	return []

func _count_good_sold(n: int) -> void:
	good_sold_progress += n
	while good_sold_progress >= PUMPKINS_PER_DIAMOND:
		good_sold_progress -= PUMPKINS_PER_DIAMOND
		diamond_tenths += 1
		Events.diamond_gained.emit()
		_check_rewards()

func _check_rewards() -> void:
	if diamond_tenths >= REWARD_BIG_BUCKET and water_lands < 2:
		water_lands = 2
		for pk in get_tree().get_nodes_in_group("pickups"):
			if pk.kind == "bucket":
				pk.scale = Vector2.ONE * BIG_BUCKET_SCALE
		Events.reward_unlocked.emit("BIGGER BUCKET!", "One water now waters 2 lands at once")
		_sfx("upgrade")
	if diamond_tenths >= REWARD_BIG_CARRY and carry_max < 10:
		carry_max = 10
		Events.reward_unlocked.emit("STRONG ARMS!", "You can carry 10 pumpkins at once")
		_sfx("upgrade")
	if diamond_tenths >= REWARD_DOUBLE_PLANT and plant_lands < 2:
		plant_lands = 2
		Events.reward_unlocked.emit("DOUBLE PLANTING!", "Plant 2 lands (10 plants) with one P")
		_sfx("upgrade")
		if land < 2:
			get_tree().create_timer(4.0).timeout.connect(func(): _say("You can plant 10 plants at once now - buy more land (N)!"))

const BIG_BUCKET_SCALE := 3.6

func _ready() -> void:
	GameState.money = start_money
	Events.storm_started.connect(_on_storm_started)
	Events.storm_ended.connect(_on_storm_ended)
	await get_tree().process_frame
	_apply_land()
	# the water basket starts next to the well (pick up with E, fill with F)
	var home: float = gardener.angle
	var wells := get_tree().get_nodes_in_group("well")
	for w in wells:
		if w.has_method("has_gardener"):      # the WellZone, not the hidden old Well node
			home = (w.global_position - planet.global_position).angle()
	_spawn_pickup("bucket", 0, home - 0.12)

func _unhandled_input(event: InputEvent) -> void:
	if gardener.busy:
		return
	if event.is_action_pressed("pickup"):
		_pickup_or_drop()
	elif event.is_action_pressed("buy"):
		_buy()
	elif event.is_action_pressed("sell"):
		_sell()
	elif event.is_action_pressed("buy_land"):
		_buy_land()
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
	return 0

func _set_amount(kind: String, value: int) -> void:
	match kind:
		"bucket":
			bucket_water = value
		"seeds":
			pouch_seeds = value

func _spawn_pickup(kind: String, amount: int, at_angle: float) -> void:
	var pk := PickupItem.new()
	pk.kind = kind
	pk.amount = amount
	if kind == "bucket" and water_lands >= 2:
		pk.size_scale = BIG_BUCKET_SCALE
	planet.add_child(pk)
	pk.global_position = planet.global_position + Vector2.from_angle(at_angle) * planet.radius
	pk.global_rotation = at_angle + PI / 2.0

# ---------- E: sell, drop, or pick up ----------
func _pickup_or_drop() -> void:
	# --- store room: put pumpkins in, or take them out ---
	if _in_zone("store"):
		if held == "pumpkins":
			stored_good += basket_crops
			stored_rot += basket_rotten
			_say("Stored %d pumpkins" % (basket_crops + basket_rotten))
			basket_crops = 0
			basket_rotten = 0
			held = ""
			_sync()
			_sfx("ui_click")
			gardener.play_action("drop")
			return
		if held == "" and stored_good + stored_rot > 0:
			var take := carry_max
			basket_crops = mini(stored_good, take)
			basket_rotten = mini(stored_rot, take - basket_crops)
			stored_good -= basket_crops
			stored_rot -= basket_rotten
			held = "pumpkins"
			_sync()
			_say("Took %d pumpkins - sell them at the stall (V)" % (basket_crops + basket_rotten))
			gardener.play_action("pickup")
			return
		if held == "" and _nearest("pickups") == null:
			_say("The store room is empty")
			return
		if held != "" and stored_good + stored_rot > 0:
			_say("Put down the " + _item_name(held) + " first, then take pumpkins (E)")
			return

	# --- garden: pick one land's pumpkins ---
	if _pick_pumpkins():
		return

	# --- carrying pumpkins: never drop them on the ground ---
	if held == "pumpkins":
		_say("Store them in the store room (E) or sell at the stall (V)")
		return

	# --- other items (water basket): drop where you stand ---
	if held != "":
		_spawn_pickup(held, _get_amount(held), gardener.angle)
		_set_amount(held, 0)
		held = ""
		_sync()
		gardener.play_action("drop")
		return

	# --- empty hands: pick up the nearest item ---
	var pk: Node2D = _nearest("pickups")
	if pk != null:
		held = pk.kind
		_set_amount(held, pk.amount)
		pk.queue_free()
		_sync()
		gardener.play_action("pickup")

var storming := false
var storm_lands := {}   # land_id -> true: lands the storm dried (one fill waters them all)

func _on_storm_started() -> void:
	storming = true
	var dried := 0
	for p in get_tree().get_nodes_in_group("plants"):
		if p.has_method("dry_out") and p.dry_out():
			dried += 1
			storm_lands[p.land_id] = true
	if dried > 0:
		_say("STORM! %d land(s) dried out - one basket of water saves them all (O)!" % storm_lands.size())
	else:
		_say("STORM! Stall closed, no planting until it passes")

func _on_storm_ended() -> void:
	storming = false
	_say("Storm passed - stall open, you can plant again")

## drop storm lands whose plants all died, so the water is not kept forever
func _forget_gone_storm_lands() -> void:
	var alive := {}
	for p in get_tree().get_nodes_in_group("plants"):
		alive[p.land_id] = true
	for id in storm_lands.keys():
		if not alive.has(id):
			storm_lands.erase(id)

func _stall_closed() -> bool:
	if storming:
		_say("The stall is closed during the storm!")
	return storming

func _sfx(sfx_name: String) -> void:
	var am := get_node_or_null("../AudioManager")
	if am and am.has_method("play_sfx"):
		am.play_sfx(sfx_name)

func _say(text: String) -> void:
	Events.show_message.emit(text)

func _add_money(amount: float) -> void:
	GameState.money = snappedf(GameState.money + amount, 0.01)   # avoid 0.6000001
	Events.money_changed.emit(GameState.money)

# ---------- B: buy seeds at the stall ----------
func _buy() -> void:
	if _stall_closed():
		return
	if not _in_zone("market"):
		_say("Go to the stall to buy seeds")
		return
	if GameState.money <= 0.0:
		_say("No coins! You can't buy seeds")
		return
	if GameState.money < seed_pack_price:
		_say("Not enough coins for seeds")
		return
	_add_money(-seed_pack_price)
	pouch_seeds += seed_pack_size
	gardener.play_action("buy_sell")
	_sfx("sell")

# ---------- N: buy land at the stall ----------
func _garden_zone() -> Node2D:
	var g := get_tree().get_nodes_in_group("garden")
	return g[0] if g.size() > 0 else null

func _apply_land() -> void:
	var g := _garden_zone()
	if g != null and "arc_degrees" in g:
		g.arc_degrees = land * land_degrees

func _buy_land() -> void:
	if _stall_closed():
		return
	if not _in_zone("market"):
		_say("Go to the stall to buy land")
		return
	if (land + 1) * land_degrees > max_garden_degrees + 0.01:
		_say("No more land! The rest of the planet is booked for the next game jam")
		return
	if GameState.money < land_price:
		_say("Not enough coins! Land costs " + str(int(land_price)))
		return
	_add_money(-land_price)
	land += 1
	_apply_land()
	gardener.play_action("buy_sell")
	_sfx("upgrade")

# ---------- V: sell pumpkins at the stall ----------
func _sell() -> void:
	if _stall_closed():
		return
	if not _in_zone("market"):
		_say("Go to the stall to sell pumpkins")
		return
	if held != "pumpkins" or basket_crops + basket_rotten <= 0:
		_say("No pumpkins in hand! Bring some from the store room" if stored_good + stored_rot > 0 else "No pumpkins to sell!")
		return
	_add_money(basket_crops * good_pumpkin_price + basket_rotten * rot_pumpkin_price)
	_count_good_sold(basket_crops)
	basket_crops = 0
	basket_rotten = 0
	held = ""
	_sync()
	gardener.play_action("buy_sell")
	_sfx("sell")

# ---------- P: plant a batch in the garden ----------
@export var plants_per_batch := 5
var _next_land_id := 0

func _garden() -> Node2D:
	for z in get_tree().get_nodes_in_group("garden"):
		if z.has_method("has_gardener") and z.has_gardener(gardener):
			return z
	return null

# evenly spaced spots across the garden (as angles around the planet) that have no plant yet
func _free_spots(garden: Node2D) -> Array[float]:
	var r: float = planet.radius
	var mid: float = (garden.global_position - planet.global_position).angle()
	var half: float = (garden.ground_width() / 2.0) / r
	var total: int = land * plants_per_batch
	var spots: Array[float] = []
	for i in total:
		var a: float = mid - half + 2.0 * half * (i + 0.5) / total
		var pos: Vector2 = planet.global_position + Vector2.from_angle(a) * r
		var taken := false
		for other in get_tree().get_nodes_in_group("plants"):
			if other.global_position.distance_to(pos) < min_gap:
				taken = true
				break
		if not taken:
			spots.append(a)
	return spots

func _plant() -> void:
	if storming:
		_say("Too windy to plant! Wait for the storm to pass")
		return
	if pouch_seeds <= 0:
		_say("No seeds! Buy some at the stall")
		return
	if held != "" and held != "seeds":
		_say("Put down the " + _item_name(held) + " first")
		return
	var garden := _garden()
	if garden == null:
		_say("Go to the garden to plant")
		return
	var batch: int = plants_per_batch * plant_lands
	var count: int = mini(mini(pouch_seeds, batch), _free_spots(garden).size())
	if count <= 0:
		_say("The garden is full!")
		return

	_sfx("plant")
	await gardener.play_action("planting")     # farmer plants, then goes back to default

	var spots := _free_spots(garden)            # planet turned a bit during the animation
	count = mini(count, spots.size())
	var first: Node2D = null
	for i in count:
		if i % plants_per_batch == 0:
			_next_land_id += 1                    # every 5 plants = their own land (water / pick)
		var a: float = spots[i]
		var p: Node2D = plant_scene.instantiate()
		p.planet = planet
		p.land_id = _next_land_id
		p.died.connect(_on_plant_died)
		p.wasted.connect(_on_plant_wasted)
		p.ripened.connect(func(pl): _tell_once(pl, "ripe", "Pumpkins are ripe! Pick now (E) for the best price"))
		p.oversized.connect(func(pl): _tell_once(pl, "over", "Overripe! Pick them now (E) or they'll rot"))
		p.oversized.connect(func(_pl): _sfx("overgrow"))
		planet.get_node("Plants").add_child(p)
		p.global_position = planet.global_position + Vector2.from_angle(a) * planet.radius
		p.global_rotation = a + PI / 2.0
		if first == null:
			first = p
	pouch_seeds -= count
	if plant_lands >= 2 and count <= plants_per_batch and land < 2:
		get_tree().create_timer(2.5).timeout.connect(func(): _say("You can plant 10 at once - buy more land (N) to use it!"))
	if pouch_seeds == 0 and held == "seeds":
		held = ""                 # empty pouch disappears
	_sync()
	if first != null:
		first.started_waving.connect(func(_p): _say("Water the plants so they survive!"), CONNECT_ONE_SHOT)

# ---------- F: fill the water basket at the well ----------
func _fill() -> void:
	if held != "bucket":
		_say("Pick up the water basket first (E)")
		return
	if not _in_zone("well"):
		_say("Go to the well to fill it")
		return
	if bucket_water >= bucket_capacity:
		_say("It's already full")
		return
	bucket_water = bucket_capacity
	_sfx("refill")
	gardener.play_action("waterfill_left")

# ---------- O: water one land ----------
# waters every plant planted with the same P press (same land_id) as the nearest plant
func _water() -> void:
	if held != "bucket":
		_say("Pick up the water basket first (E)")
		return
	if bucket_water <= 0:
		_say("No water! Fill it at the well (F)")
		return
	if _garden() == null:
		_say("Go to the garden to water")
		return
	var near: Node2D = _nearest_plant()
	if near == null:
		_say("No plants here")
		return
	var lids: Array = [near.land_id]
	if water_lands >= 2:
		var second := _second_land(near.land_id)
		if second != -1:
			lids.append(second)
	var done := 0
	var normal_used := false
	var storm_hit := false
	for lid in lids:
		var targets := _waterable(lid)
		if targets.is_empty():
			continue
		for p in targets:
			p.water()
		done += 1
		if storm_lands.has(lid):
			storm_lands.erase(lid)
			storm_hit = true
		else:
			normal_used = true
	if done == 0:
		var dying := false
		for p in get_tree().get_nodes_in_group("plants"):
			if p.land_id == near.land_id and not p.can_water() and not p.watered:
				dying = true
		_say("Too late, these plants are dying" if dying else "This land is already watered")
		return
	_forget_gone_storm_lands()
	# normal land: one water per press. storm lands: one fill covers them all, used on the last
	if normal_used or (storm_hit and storm_lands.is_empty()):
		bucket_water -= 1
	elif storm_hit:
		_say("Storm land saved! Same water still works on %d more land(s)" % storm_lands.size())
	if done >= 2:
		_say("Big bucket! Watered 2 lands at once")
	_sfx("water")
	gardener.play_action("watering")

## plants of one land that still need water
func _waterable(lid: int) -> Array:
	var out: Array = []
	for p in get_tree().get_nodes_in_group("plants"):
		if p.land_id == lid and p.can_water() and not p.watered:
			out.append(p)
	return out

## closest other land that needs water (for the big bucket), or -1
func _second_land(skip: int) -> int:
	var best := -1
	var best_d := INF
	for p in get_tree().get_nodes_in_group("plants"):
		if p.land_id == skip or not p.can_water() or p.watered:
			continue
		var d: float = p.global_position.distance_to(gardener.global_position)
		if d < best_d:
			best_d = d
			best = p.land_id
	return best

func _nearest_plant() -> Node2D:
	var best: Node2D = null
	var best_d := INF
	for p in get_tree().get_nodes_in_group("plants"):
		var d: float = p.global_position.distance_to(gardener.global_position)
		if d < best_d:
			best_d = d
			best = p
	return best if best_d < 120.0 else null

# ---------- E (or H): pick the pumpkins of one land ----------
# returns true if the farmer was at pickable pumpkins (even if he couldn't pick)
func _pick_pumpkins() -> bool:
	if _garden() == null:
		return false
	var near: Node2D = _nearest_plant()
	if near == null:
		return false
	var pick: Array = []
	for p in get_tree().get_nodes_in_group("plants"):
		if p.land_id == near.land_id and p.can_pick():
			pick.append(p)
	if pick.is_empty():
		return false
	if held == "pumpkins":
		if basket_crops + basket_rotten + pick.size() > carry_max:
			_say("Hands full! (max %d) Store or sell them first" % carry_max)
			return true
	elif held != "":
		_say("Put down the " + _item_name(held) + " first")
		return true
	for p in pick:
		if p.stage == p.Stage.RIPE:
			basket_crops += 1
		else:
			basket_rotten += 1
		p.queue_free()                      # spot is free again: new plants start unwatered
		Events.plant_harvested.emit("pumpkin")
	held = "pumpkins"
	_sync()
	_sfx("harvest")
	gardener.play_action("harvest")
	return true

func _harvest() -> void:
	if not _pick_pumpkins():
		_say("No pumpkins to pick here")

func _item_name(kind: String) -> String:
	return "water basket" if kind == "bucket" else kind

# ---------- plant messages (once per land) ----------
var _told := {}

func _tell_once(p: Node2D, what: String, text: String) -> bool:
	var key := "%d:%s" % [p.land_id, what]
	if _told.has(key):
		return false
	_told[key] = true
	_say(text)
	return true

func _on_plant_died(p: Node2D) -> void:
	if _tell_once(p, "died", "Your plants died! Water them in time"):
		Events.crops_died.emit()
		await get_tree().create_timer(3.2).timeout   # let the crops_died animation finish
		_check_survival()

func _on_plant_wasted(p: Node2D) -> void:
	if _tell_once(p, "wasted", "Pumpkins wasted! They rotted away"):
		await get_tree().create_timer(2.2).timeout
		_check_survival()

func _check_survival() -> void:
	# still has a chance if: coins, pumpkins (hands + store), seeds, or plants still alive
	if GameState.money > 0.0 or pumpkin_total() > 0 or pouch_seeds > 0:
		return
	for p in get_tree().get_nodes_in_group("plants"):
		if p.stage != p.Stage.DEAD and p.stage != p.Stage.ROTTING:   # wilting can still be saved
			return
	_say("You can't survive! No money and no pumpkins to sell")
	Events.game_lost.emit()
