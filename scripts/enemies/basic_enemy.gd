extends CharacterBody2D

@export var config: Resource
@export var move_speed: float = 62.0
@export var max_hp: int = 20
@export var contact_damage: int = 10
@export var contact_interval: float = 1.0
@export var contact_range: float = 26.0
@export var xp_reward: int = 10
@export_enum("fearful", "neutral", "seeker") var light_affinity: String = "fearful"

var current_hp: int
var attack_cooldown: float = 0.0
var light_damage_tick_left: float = 0.0

func _ready() -> void:
	add_to_group("enemy")
	_apply_config()
	current_hp = max_hp

func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var effective_move_speed: float = move_speed
	if light_affinity == "fearful":
		var light_sample: Dictionary = LightRuntime.sample_light_at_point(global_position)
		effective_move_speed *= max(1.0 - float(light_sample.get("slow_ratio", 0.0)), 0.0)
		_process_light_damage(light_sample, delta)
	else:
		light_damage_tick_left = 0.0

	var dir: Vector2 = (player.global_position - global_position).normalized()
	velocity = dir * effective_move_speed
	move_and_slide()
	look_at(player.global_position)
	attack_cooldown = max(attack_cooldown - delta, 0.0)
	if attack_cooldown <= 0.0:
		var in_contact_range: bool = global_position.distance_to(player.global_position) <= contact_range
		if _is_sliding_into_player(player) or in_contact_range:
			if player.has_method("take_damage"):
				player.take_damage(contact_damage)
			attack_cooldown = contact_interval

func take_damage(value: int) -> void:
	if value <= 0 or current_hp <= 0:
		return
	current_hp = max(current_hp - value, 0)
	if current_hp <= 0:
		if is_in_group("elite"):
			ActiveSkillManager.begin_elite_reward_choice()
		ProgressionManager.gain_xp(xp_reward)
		GameFlow.register_kill()
		queue_free()

func _apply_config() -> void:
	if config == null:
		return
	move_speed = float(config.get("move_speed"))
	max_hp = int(config.get("max_hp"))
	contact_damage = int(config.get("contact_damage"))
	contact_interval = float(config.get("contact_interval"))
	contact_range = float(config.get("contact_range"))
	xp_reward = int(config.get("xp_reward"))
	light_affinity = String(config.get("light_affinity"))

func _is_sliding_into_player(player: Node2D) -> bool:
	for i in get_slide_collision_count():
		var collision: KinematicCollision2D = get_slide_collision(i)
		if collision.get_collider() == player:
			return true
	return false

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
