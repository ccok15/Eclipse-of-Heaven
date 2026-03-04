extends CharacterBody2D

@export var config: Resource
@export var move_speed: float = 62.0
@export var max_hp: int = 20
@export var contact_damage: int = 10
@export var contact_interval: float = 1.0
@export var contact_range: float = 26.0

var current_hp: int
var attack_cooldown: float = 0.0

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
	var dir: Vector2 = (player.global_position - global_position).normalized()
	velocity = dir * move_speed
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
	if value <= 0:
		return
	current_hp = max(current_hp - value, 0)
	if current_hp <= 0:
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

func _is_sliding_into_player(player: Node2D) -> bool:
	for i in get_slide_collision_count():
		var collision: KinematicCollision2D = get_slide_collision(i)
		if collision.get_collider() == player:
			return true
	return false
