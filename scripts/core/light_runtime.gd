extends Node

const DEFAULT_SAMPLE := {
	"is_lit": false,
	"source": "none",
	"exposure_strength": 0.0,
	"slow_ratio": 0.0,
	"damage_per_second": 0.0,
}

var current_hp: int = 100
var max_hp: int = 100
var player_position: Vector2 = Vector2.ZERO
var target_light_angle: float = 0.0
var current_light_angle: float = 0.0
var light_angle_initialized: bool = false

func _ready() -> void:
	GameFlow.player_hp_changed.connect(_on_player_hp_changed)
	GameFlow.run_reset.connect(_on_run_reset)

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		light_angle_initialized = false
		return
	player_position = player.global_position
	if player.has_method("get_weapon_aim_angle"):
		target_light_angle = player.get_weapon_aim_angle()
	else:
		target_light_angle = player.global_rotation
	if not light_angle_initialized:
		current_light_angle = target_light_angle
		light_angle_initialized = true
		return
	var turn_speed_rad: float = deg_to_rad(ProgressionManager.get_light_turn_speed_deg_per_second())
	current_light_angle = rotate_toward(current_light_angle, target_light_angle, turn_speed_rad * delta)

func has_active_player() -> bool:
	return get_tree().get_first_node_in_group("player") != null

func get_player_position() -> Vector2:
	return player_position

func get_current_light_angle() -> float:
	return current_light_angle

func get_front_dir() -> Vector2:
	return Vector2.RIGHT.rotated(current_light_angle)

func get_hp_ratio() -> float:
	if max_hp <= 0:
		return 1.0
	return clamp(float(current_hp) / float(max_hp), 0.0, 1.0)

func get_current_front_length() -> float:
	var full_length: float = ProgressionManager.get_front_cone_length_at_full_hp()
	var min_scale: float = ProgressionManager.get_cone_length_scale_at_zero_hp()
	return full_length * lerp(min_scale, 1.0, get_hp_ratio())

func get_current_front_angle_deg() -> float:
	return ProgressionManager.get_front_cone_angle_deg()

func get_near_light_radius() -> float:
	return ProgressionManager.get_near_light_radius()

func get_light_damage_tick_seconds() -> float:
	return ProgressionManager.get_light_damage_tick_seconds()

func sample_light_at_point(world_pos: Vector2) -> Dictionary:
	if not has_active_player():
		return DEFAULT_SAMPLE.duplicate(true)

	var distance_to_player: float = player_position.distance_to(world_pos)
	if distance_to_player <= get_near_light_radius():
		return {
			"is_lit": true,
			"source": "near",
			"exposure_strength": 1.0,
			"slow_ratio": ProgressionManager.get_fearful_light_slow_ratio(),
			"damage_per_second": ProgressionManager.get_fearful_light_damage_per_second(),
		}

	var front_lit: bool = _point_in_cone(world_pos, get_front_dir(), get_current_front_length(), get_current_front_angle_deg())
	if front_lit:
		return {
			"is_lit": true,
			"source": "front",
			"exposure_strength": 1.0,
			"slow_ratio": ProgressionManager.get_fearful_light_slow_ratio(),
			"damage_per_second": ProgressionManager.get_fearful_light_damage_per_second(),
		}

	return DEFAULT_SAMPLE.duplicate(true)

func _point_in_cone(world_pos: Vector2, facing_dir: Vector2, cone_length: float, cone_angle_deg: float) -> bool:
	if cone_length <= 0.0 or cone_angle_deg <= 0.0:
		return false
	var to_point: Vector2 = world_pos - player_position
	var distance_to_point: float = to_point.length()
	if distance_to_point > cone_length:
		return false
	if distance_to_point <= 0.001:
		return true
	var direction_to_point: Vector2 = to_point / distance_to_point
	var half_angle_cos: float = cos(deg_to_rad(cone_angle_deg * 0.5))
	return direction_to_point.dot(facing_dir.normalized()) >= half_angle_cos

func _on_player_hp_changed(new_hp: int, new_max_hp: int) -> void:
	current_hp = new_hp
	max_hp = new_max_hp

func _on_run_reset() -> void:
	light_angle_initialized = false
	player_position = Vector2.ZERO
