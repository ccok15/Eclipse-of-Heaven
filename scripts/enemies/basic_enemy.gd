extends CharacterBody2D

enum EnemyState {
	IDLE,
	CHASE,
	WINDUP,
	ATTACK,
	RECOVER,
	STUN,
}

enum EnemyTemperament {
	DIRECT_CHASER,
	WANDERER,
}

enum BodyShape {
	SQUARE,
	TRIANGLE,
	HEXAGON,
	DIAMOND,
}

const IDLE_SPEED_MULTIPLIER: float = 0.35
const IDLE_MOVE_TIME_MIN: float = 0.8
const IDLE_MOVE_TIME_MAX: float = 1.6
const WINDUP_SCALE_MULTIPLIER: float = 1.05
const STUN_COLOR_MULTIPLIER: float = 0.7
const BASE_COLLISION_RADIUS: float = 12.0

@export var config: Resource
@export var enemy_code: String = "A"
@export var display_name: String = "追猎体"
@export var display_color: Color = Color(0.92, 0.36, 0.36, 1.0)
@export var shape_kind: int = BodyShape.SQUARE
@export var display_scale: float = 1.0
@export var hp_pip_count: int = 3
@export var spawn_weight: int = 1
@export var move_speed: float = 62.0
@export var max_hp: int = 20
@export var contact_damage: int = 10
@export var contact_interval: float = 1.0
@export var contact_range: float = 26.0
@export var xp_reward: int = 10
@export var detection_range: float = 320.0
@export var disengage_range: float = 460.0
@export var direct_chase_spawn_chance: float = 0.85
@export var attack_windup: float = 0.20
@export var attack_recover: float = 0.25
@export var hit_stun_time: float = 0.08
@export var pack_bonus_radius: float = 0.0
@export var pack_speed_bonus_per_ally: float = 0.0
@export var max_pack_bonus_allies: int = 0
@export_enum("fearful", "neutral", "seeker") var light_affinity: String = "fearful"

var current_hp: int = 0
var current_state: EnemyState = EnemyState.IDLE
var temperament: EnemyTemperament = EnemyTemperament.DIRECT_CHASER
var attack_cooldown: float = 0.0
var state_time_left: float = 0.0
var idle_move_direction: Vector2 = Vector2.ZERO
var idle_move_time_left: float = 0.0
var light_damage_tick_left: float = 0.0
var light_speed_multiplier: float = 1.0

@onready var body_visual: Polygon2D = $Body
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var name_label: Label = $NameLabel
@onready var hp_dots_label: Label = $HpDotsLabel

var body_scene_scale: Vector2 = Vector2.ONE
var body_base_scale: Vector2 = Vector2.ONE
var body_base_color: Color = Color.WHITE

func _ready() -> void:
	add_to_group("enemy")
	_apply_config()
	current_hp = max_hp
	if body_visual != null:
		body_scene_scale = body_visual.scale
	_apply_visual_identity()
	_update_hp_dots()
	_roll_temperament()
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and _should_chase_player(global_position.distance_to(player.global_position)):
		_enter_state(EnemyState.CHASE)
		return
	_enter_state(EnemyState.IDLE)

func _physics_process(delta: float) -> void:
	attack_cooldown = max(attack_cooldown - delta, 0.0)
	state_time_left = max(state_time_left - delta, 0.0)
	idle_move_time_left = max(idle_move_time_left - delta, 0.0)
	_update_light_state(delta)

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or GameFlow.state == GameFlow.GameState.PLAYER_DEAD:
		_process_without_player()
		return

	var distance_to_player: float = global_position.distance_to(player.global_position)
	match current_state:
		EnemyState.IDLE:
			_process_idle(player, distance_to_player)
		EnemyState.CHASE:
			_process_chase(player, distance_to_player)
		EnemyState.WINDUP:
			_process_windup(player)
		EnemyState.ATTACK:
			_process_attack(player, distance_to_player)
		EnemyState.RECOVER:
			_process_recover(distance_to_player)
		EnemyState.STUN:
			_process_stun(distance_to_player)

	move_and_slide()
	_update_visuals()

func take_damage(value: int) -> void:
	if value <= 0 or current_hp <= 0:
		return

	current_hp = max(current_hp - value, 0)
	_update_hp_dots()
	if current_hp <= 0:
		if is_in_group("elite"):
			ActiveSkillManager.begin_elite_reward_choice()
		ProgressionManager.gain_xp(xp_reward)
		GameFlow.register_kill()
		queue_free()
		return

	_enter_state(EnemyState.STUN)

func get_debug_state_name() -> String:
	match current_state:
		EnemyState.IDLE:
			return "IDLE"
		EnemyState.CHASE:
			return "CHASE"
		EnemyState.WINDUP:
			return "WINDUP"
		EnemyState.ATTACK:
			return "ATTACK"
		EnemyState.RECOVER:
			return "RECOVER"
		EnemyState.STUN:
			return "STUN"
	return "UNKNOWN"

func get_enemy_code() -> String:
	return enemy_code

func get_display_name() -> String:
	return display_name

func _process_without_player() -> void:
	if current_state != EnemyState.IDLE:
		_enter_state(EnemyState.IDLE)
	velocity = Vector2.ZERO
	move_and_slide()
	_update_visuals()

func _process_idle(player: Node2D, distance_to_player: float) -> void:
	if _should_chase_player(distance_to_player):
		_enter_state(EnemyState.CHASE)
		return

	if idle_move_time_left <= 0.0:
		_pick_idle_direction()

	velocity = idle_move_direction * _current_move_speed() * IDLE_SPEED_MULTIPLIER
	if velocity.length_squared() > 0.0:
		look_at(global_position + velocity)
	elif is_instance_valid(player):
		look_at(player.global_position)

func _process_chase(player: Node2D, distance_to_player: float) -> void:
	if _should_return_to_idle(distance_to_player):
		_enter_state(EnemyState.IDLE)
		return

	var move_direction: Vector2 = _direction_to(player.global_position)
	velocity = move_direction * _current_move_speed()
	if move_direction.length_squared() > 0.0:
		look_at(player.global_position)

	if distance_to_player <= contact_range and attack_cooldown <= 0.0:
		_enter_state(EnemyState.WINDUP)

func _process_windup(player: Node2D) -> void:
	velocity = Vector2.ZERO
	look_at(player.global_position)
	if state_time_left <= 0.0:
		_enter_state(EnemyState.ATTACK)

func _process_attack(player: Node2D, distance_to_player: float) -> void:
	velocity = Vector2.ZERO
	look_at(player.global_position)
	if distance_to_player <= contact_range and player.has_method("take_damage"):
		player.take_damage(contact_damage)
	attack_cooldown = contact_interval
	_enter_state(EnemyState.RECOVER)

func _process_recover(distance_to_player: float) -> void:
	velocity = Vector2.ZERO
	if state_time_left > 0.0:
		return
	if _should_return_to_idle(distance_to_player):
		_enter_state(EnemyState.IDLE)
		return
	_enter_state(EnemyState.CHASE)

func _process_stun(distance_to_player: float) -> void:
	velocity = Vector2.ZERO
	if state_time_left > 0.0:
		return
	if _should_chase_player(distance_to_player):
		_enter_state(EnemyState.CHASE)
		return
	_enter_state(EnemyState.IDLE)

func _enter_state(new_state: EnemyState) -> void:
	current_state = new_state
	match current_state:
		EnemyState.IDLE:
			state_time_left = 0.0
			_pick_idle_direction()
		EnemyState.CHASE:
			state_time_left = 0.0
		EnemyState.WINDUP:
			state_time_left = attack_windup
		EnemyState.ATTACK:
			state_time_left = 0.0
		EnemyState.RECOVER:
			state_time_left = attack_recover
		EnemyState.STUN:
			state_time_left = hit_stun_time

func _pick_idle_direction() -> void:
	idle_move_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
	idle_move_time_left = randf_range(IDLE_MOVE_TIME_MIN, IDLE_MOVE_TIME_MAX)

func _roll_temperament() -> void:
	if randf() <= direct_chase_spawn_chance:
		temperament = EnemyTemperament.DIRECT_CHASER
		return
	temperament = EnemyTemperament.WANDERER

func _direction_to(target_position: Vector2) -> Vector2:
	var direction: Vector2 = target_position - global_position
	if direction.length_squared() <= 0.0001:
		return Vector2.ZERO
	return direction.normalized()

func _should_chase_player(distance_to_player: float) -> bool:
	if temperament == EnemyTemperament.DIRECT_CHASER:
		return true
	return distance_to_player <= detection_range

func _should_return_to_idle(distance_to_player: float) -> bool:
	if temperament == EnemyTemperament.DIRECT_CHASER:
		return false
	return distance_to_player > disengage_range

func _current_move_speed() -> float:
	return move_speed * _pack_speed_multiplier() * light_speed_multiplier

func _pack_speed_multiplier() -> float:
	if pack_bonus_radius <= 0.0:
		return 1.0
	if pack_speed_bonus_per_ally <= 0.0:
		return 1.0
	if max_pack_bonus_allies <= 0:
		return 1.0

	var nearby_same_type: int = 0
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy == self:
			continue
		if not enemy.has_method("get_enemy_code"):
			continue
		if enemy.get_enemy_code() != enemy_code:
			continue
		if enemy.global_position.distance_to(global_position) > pack_bonus_radius:
			continue
		nearby_same_type += 1
		if nearby_same_type >= max_pack_bonus_allies:
			break

	return 1.0 + (pack_speed_bonus_per_ally * nearby_same_type)

func _update_light_state(delta: float) -> void:
	light_speed_multiplier = 1.0
	if light_affinity != "fearful":
		light_damage_tick_left = 0.0
		return

	var light_sample: Dictionary = LightRuntime.sample_light_at_point(global_position)
	light_speed_multiplier = max(1.0 - float(light_sample.get("slow_ratio", 0.0)), 0.0)
	_process_light_damage(light_sample, delta)

func _update_visuals() -> void:
	if body_visual == null:
		return

	body_visual.scale = body_base_scale
	body_visual.color = body_base_color

	match current_state:
		EnemyState.WINDUP:
			body_visual.scale = body_base_scale * WINDUP_SCALE_MULTIPLIER
		EnemyState.STUN:
			body_visual.color = Color(
				body_base_color.r * STUN_COLOR_MULTIPLIER,
				body_base_color.g * STUN_COLOR_MULTIPLIER,
				body_base_color.b * STUN_COLOR_MULTIPLIER,
				body_base_color.a
			)

func _update_hp_dots() -> void:
	if hp_dots_label == null:
		return
	var safe_pip_count: int = max(hp_pip_count, 1)
	var hp_per_pip: float = max(float(max_hp) / float(safe_pip_count), 1.0)
	var visible_pips: int = int(ceil(float(current_hp) / hp_per_pip))
	visible_pips = clampi(visible_pips, 0, safe_pip_count)
	hp_dots_label.text = "●".repeat(visible_pips)
	_style_info_label(hp_dots_label, Color(0.98, 0.98, 0.98, 1.0))
	_center_info_label(hp_dots_label, -28.0)

func _apply_visual_identity() -> void:
	if body_visual != null:
		body_visual.polygon = _shape_polygon(shape_kind)
		body_visual.color = display_color
		body_base_color = display_color
		body_base_scale = body_scene_scale * display_scale

	if collision_shape != null and collision_shape.shape is CircleShape2D:
		var circle := collision_shape.shape as CircleShape2D
		circle.radius = BASE_COLLISION_RADIUS * display_scale

	if name_label != null:
		name_label.text = display_name
		_style_info_label(name_label, display_color)
		_center_info_label(name_label, -48.0)

func _style_info_label(label: Label, font_color: Color) -> void:
	label.add_theme_color_override("font_color", font_color)
	label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02, 1.0))
	label.add_theme_constant_override("outline_size", 6)

func _center_info_label(label: Label, y_position: float) -> void:
	var min_size: Vector2 = label.get_combined_minimum_size()
	var width: float = max(min_size.x + 12.0, 72.0)
	label.size = Vector2(width, min_size.y + 4.0)
	label.position = Vector2(-width * 0.5, y_position)

func _shape_polygon(shape_index: int) -> PackedVector2Array:
	match shape_index:
		BodyShape.TRIANGLE:
			return PackedVector2Array([Vector2(0, -14), Vector2(13, 11), Vector2(-13, 11)])
		BodyShape.HEXAGON:
			return PackedVector2Array([
				Vector2(-12, -6),
				Vector2(0, -12),
				Vector2(12, -6),
				Vector2(12, 6),
				Vector2(0, 12),
				Vector2(-12, 6),
			])
		BodyShape.DIAMOND:
			return PackedVector2Array([Vector2(0, -14), Vector2(12, 0), Vector2(0, 14), Vector2(-12, 0)])
		_:
			return PackedVector2Array([Vector2(-11, -11), Vector2(11, -11), Vector2(11, 11), Vector2(-11, 11)])

func _apply_config() -> void:
	if config == null:
		return

	enemy_code = str(config.get("enemy_code"))
	display_name = str(config.get("display_name"))
	display_color = Color(config.get("display_color"))
	shape_kind = int(config.get("shape_kind"))
	display_scale = float(config.get("display_scale"))
	hp_pip_count = int(config.get("hp_pip_count"))
	spawn_weight = int(config.get("spawn_weight"))
	move_speed = float(config.get("move_speed"))
	max_hp = int(config.get("max_hp"))
	contact_damage = int(config.get("contact_damage"))
	contact_interval = float(config.get("contact_interval"))
	contact_range = float(config.get("contact_range"))
	xp_reward = int(config.get("xp_reward"))
	detection_range = float(config.get("detection_range"))
	disengage_range = float(config.get("disengage_range"))
	direct_chase_spawn_chance = float(config.get("direct_chase_spawn_chance"))
	attack_windup = float(config.get("attack_windup"))
	attack_recover = float(config.get("attack_recover"))
	hit_stun_time = float(config.get("hit_stun_time"))
	pack_bonus_radius = float(config.get("pack_bonus_radius"))
	pack_speed_bonus_per_ally = float(config.get("pack_speed_bonus_per_ally"))
	max_pack_bonus_allies = int(config.get("max_pack_bonus_allies"))
	light_affinity = String(config.get("light_affinity"))

func _process_light_damage(light_sample: Dictionary, delta: float) -> void:
	var damage_per_second: float = float(light_sample.get("damage_per_second", 0.0))
	if not bool(light_sample.get("is_lit", false)) or damage_per_second <= 0.0:
		light_damage_tick_left = 0.0
		return

	var tick_seconds: float = LightRuntime.get_light_damage_tick_seconds()
	if tick_seconds <= 0.0:
		return
	if light_damage_tick_left <= 0.0:
		light_damage_tick_left = tick_seconds
	light_damage_tick_left -= delta
	while light_damage_tick_left <= 0.0:
		var damage_per_tick: int = int(max(round(damage_per_second * tick_seconds), 1.0))
		take_damage(damage_per_tick)
		if current_hp <= 0:
			return
		light_damage_tick_left += tick_seconds
