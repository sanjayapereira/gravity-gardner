extends Node2D
## Handles crop stage visuals across growth stages 0..3 for radish, pumpkin, and glow_bloom.

const STAGE_SUFFIXES := [
	"0_seed",
	"1_sprout",
	"2_ripe",
	"3_overgrown",
]

const VALID_CROPS := ["radish", "pumpkin", "glow_bloom"]

@export_enum("radish", "pumpkin", "glow_bloom") var crop_id: String = "radish":
	set(value):
		crop_id = value if value in VALID_CROPS else "radish"
		_update_stage_sprite()

@export_range(0, 3) var stage: int = 0:
	set(value):
		stage = clampi(value, 0, 3)
		_update_stage_sprite()

@onready var _sprite: Sprite2D = get_node_or_null("Sprite2D")
@onready var _ripe_sparkles: CPUParticles2D = get_node_or_null("RipeSparkles")


func _ready() -> void:
	_update_stage_sprite()


func set_crop(new_crop_id: String) -> void:
	crop_id = new_crop_id


func set_stage(new_stage: int) -> void:
	stage = new_stage


func _update_stage_sprite() -> void:
	if not is_inside_tree() or _sprite == null:
		return
	var tex_path := "res://assets/art/plants/%s_%s.png" % [crop_id, STAGE_SUFFIXES[stage]]
	if ResourceLoader.exists(tex_path):
		_sprite.texture = load(tex_path)
	if _ripe_sparkles:
		_ripe_sparkles.emitting = (stage == 2)
