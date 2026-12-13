extends Node2D

signal interact_pressed(gardener: Node2D)
signal mode_changed(mode: int)

enum Controls { NORMAL, ROTATE_90, ROTATE_180, ROTATE_270, MIRROR, SWAP, PLANET_RELATIVE }

@export var planet: Node2D
@export var walk_speed := 1.2
@export var carried_by_spin := true

# your animated farmer (main_charactor.tscn), instanced as "Sprite" in gardner.tscn
@onready var sprite: AnimatedSprite2D = get_node_or_null("Sprite")

# their action names -> your animation names
const ALIASES := {
	"idle": "default",
	"sell": "buy_sell",
	"waterfill": "filling water",
	"bucket": "water",          # carrying the water basket: water_rgt / water_lft
	"basket": "tosell",
	"pumpkins": "tosell",       # carrying pumpkins: tosell_rgt / tosell_lft
	"harvest": "tosell",
}
const SIDE := { "right": "rgt", "left": "lft" }

var angle := -PI / 2
var control_offset := 0.0
var busy := false
var held := ""              # "", "bucket", "seeds" or "basket"
var facing := "right"
var mode: int = Controls.NORMAL

func set_mode(m: int) -> void:
	mode = m
	mode_changed.emit(m)
	queue_redraw()

# ---------- animation helpers ----------
# Finds the best animation for a base name:
# base_facing first, then the opposite side (mirrored), then the plain base name.
func _resolve(base: String) -> String:
	if sprite == null or sprite.sprite_frames == null:
		return ""
	var frames := sprite.sprite_frames
	sprite.flip_h = false
	# "plant_left" -> base "plant", facing "left"
	var side := facing
	for f in SIDE:
		if base.ends_with("_" + f):
			side = f
			base = base.trim_suffix("_" + f)
	var other := "left" if side == "right" else "right"
	var names: Array[String] = [base]
	if ALIASES.has(base):
		names.append(ALIASES[base])
	for n in names:
		for cand in [n + "_" + side, n + "_" + SIDE[side]]:
			if frames.has_animation(cand):
				return cand
	for n in names:
		for cand in [n + "_" + other, n + "_" + SIDE[other]]:
			if frames.has_animation(cand):
				sprite.flip_h = true
				return cand
	for n in names:
		if frames.has_animation(n):
			return n
	return ""

func play_action(action: String) -> void:
	var anim := _resolve(action)
	if anim == "":
		return                  # not drawn yet, skip quietly
	busy = true
	sprite.play(anim)
	var frames := sprite.sprite_frames
	if frames.get_animation_loop(anim):
		# looping animations never "finish": play one round, then stop
		var length := 0.0
		for i in frames.get_frame_count(anim):
			length += frames.get_frame_duration(anim, i)
		length /= maxf(frames.get_animation_speed(anim) * absf(sprite.speed_scale), 0.01)
		await get_tree().create_timer(length).timeout
	else:
		await sprite.animation_finished
	busy = false

func _update_animation(move: float) -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	var moving := absf(move) > 0.05
	if move > 0.05:
		facing = "right"
	elif move < -0.05:
		facing = "left"

	var base := ""
	if held == "":
		base = "walk" if moving else "idle"
	else:
		base = held if moving else held + "_idle"

	var anim := _resolve(base)
	if anim == "" and held != "":
		anim = _resolve("walk" if moving else "idle")     # held version not drawn yet
	if anim == "":
		return

	if sprite.animation != anim:
		sprite.play(anim)

	# standing still with an item and no idle drawn: freeze on the first walking frame
	var freeze := held != "" and not moving and not sprite.sprite_frames.has_animation(held + "_idle")
	if freeze:
		sprite.stop()
		sprite.frame = 0
	elif not sprite.is_playing():
		sprite.play(anim)

# ---------- movement ----------
func _tangent() -> Vector2:
	return Vector2.from_angle(angle + PI / 2)

func _transform(v: Vector2) -> Vector2:
	match mode:
		Controls.ROTATE_90:
			return v.rotated(PI / 2)
		Controls.ROTATE_180:
			return v.rotated(PI)
		Controls.ROTATE_270:
			return v.rotated(-PI / 2)
		Controls.MIRROR:
			return Vector2(-v.x, v.y)
		Controls.SWAP:
			return Vector2(v.y, v.x)
	return v

func _move_amount(v: Vector2) -> float:
	if mode == Controls.PLANET_RELATIVE:
		return v.x
	return _transform(v).rotated(control_offset).dot(_tangent())

func _process(delta: float) -> void:
	var input := Input.get_vector("left", "right", "up", "down")
	if busy:
		input = Vector2.ZERO
	var move: float = _move_amount(input)

	angle += move * walk_speed * delta
	if carried_by_spin:
		angle += planet.spin_speed * delta

	global_position = planet.global_position + Vector2.from_angle(angle) * (planet.radius + 10.0)
	rotation = angle + PI / 2

	if not busy:
		_update_animation(move)
	queue_redraw()

# testing: number keys 1 to 7 switch the control mode (remove before submitting)
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interact_pressed.emit(self)
	if event is InputEventKey and event.pressed:
		var k: int = event.keycode - KEY_1
		if k >= 0 and k < 7:
			set_mode(k)

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, -rotation)
	_draw_key_arrow(Vector2.RIGHT, Color("ff9800"))
	_draw_key_arrow(Vector2.UP, Color("00bcd4"))

func _draw_key_arrow(key_dir: Vector2, color: Color) -> void:
	var s: float = _move_amount(key_dir)
	var v := _tangent() * s * 36.0
	if v.length() < 4.0:
		return
	var base := Vector2.from_angle(angle) * 58.0
	var tip := base + v
	var head := v.normalized()
	draw_line(base, tip, color, 3.0)
	draw_line(tip, tip - head.rotated(0.5) * 8.0, color, 3.0)
	draw_line(tip, tip - head.rotated(-0.5) * 8.0, color, 3.0)
