extends CanvasLayer

@export var config: Resource
@onready var overlay_rect: ColorRect = $Overlay

var current_hp: int = 100
var max_hp: int = 100

func _ready() -> void:
	GameFlow.player_hp_changed.connect(_on_player_hp_changed)
	_apply_static_uniforms()

func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var mat := overlay_rect.material as ShaderMaterial
	if mat == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	mat.set_shader_parameter("viewport_size", viewport_size)
	mat.set_shader_parameter("player_screen_pos", player.global_position)
	var forward := Vector2(cos(player.global_rotation), sin(player.global_rotation)).normalized()
	mat.set_shader_parameter("forward_dir", forward)

	var hp_ratio: float = 1.0
	if max_hp > 0:
		hp_ratio = clamp(float(current_hp) / float(max_hp), 0.0, 1.0)
	var full_len: float = 360.0
	var min_scale: float = 0.45
	if config != null:
		full_len = float(config.get("cone_length_at_full_hp"))
		min_scale = float(config.get("cone_length_scale_at_zero_hp"))
	var cone_length: float = full_len * lerp(min_scale, 1.0, hp_ratio)
	mat.set_shader_parameter("cone_length", cone_length)
	GameFlow.notify_visibility_debug(cone_length, hp_ratio)

func _apply_static_uniforms() -> void:
	var mat := overlay_rect.material as ShaderMaterial
	if mat == null or config == null:
		return
	mat.set_shader_parameter("darkness_alpha", float(config.get("darkness_alpha")))
	mat.set_shader_parameter("near_radius", float(config.get("near_light_radius")))
	var half_angle_rad: float = deg_to_rad(float(config.get("cone_angle_deg")) * 0.5)
	mat.set_shader_parameter("cone_half_angle_cos", cos(half_angle_rad))

func _on_player_hp_changed(new_hp: int, new_max_hp: int) -> void:
	current_hp = new_hp
	max_hp = new_max_hp
