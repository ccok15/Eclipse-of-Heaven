extends Node2D

@export var player_scene: PackedScene
@export var basic_enemy_scene: PackedScene
@export var normal_enemy_configs: Array[Resource] = [
	preload("res://data/enemies/basic_enemy_config_default.tres"),
	preload("res://data/enemies/p1_enemy_b_disturb_hound.tres"),
	preload("res://data/enemies/p1_enemy_c_shell_bug.tres"),
	preload("res://data/enemies/p1_enemy_e_swarm_rat.tres"),
]
@export var wave_config: Resource

@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var enemy_container: Node2D = $EnemyContainer
@onready var enemy_spawn_timer: Timer = $EnemySpawnTimer

var player_ref: Node = null
var elite_active: bool = false

func _ready() -> void:
	_apply_wave_config()
	enemy_spawn_timer.timeout.connect(_on_enemy_spawn_timer_timeout)
	GameFlow.run_reset.connect(_on_run_reset)

func start_run() -> void:
	_spawn_player_if_missing()
	enemy_spawn_timer.start()

func restart_run() -> void:
	for enemy in enemy_container.get_children():
		enemy.queue_free()
	if is_instance_valid(player_ref):
		player_ref.queue_free()
	player_ref = null
	GameFlow.reset_run()
	start_run()

func _on_run_reset() -> void:
	elite_active = false

func _spawn_player_if_missing() -> void:
	if is_instance_valid(player_ref):
		return
	if player_scene == null:
		push_warning("Arena.player_scene is not assigned.")
		return
	player_ref = player_scene.instantiate()
	player_ref.global_position = player_spawn.global_position
	add_child(player_ref)

func _on_enemy_spawn_timer_timeout() -> void:
	if GameFlow.state == GameFlow.GameState.PLAYER_DEAD:
		return
	if GameFlow.is_choice_active():
		return
	if elite_active:
		return
	if basic_enemy_scene == null:
		return
	var enemy: Node2D = basic_enemy_scene.instantiate()
	var picked_config: Resource = _pick_normal_enemy_config()
	if picked_config != null:
		enemy.set("config", picked_config)
	enemy.global_position = _pick_spawn_position()
	enemy_container.add_child(enemy)

func _pick_spawn_position() -> Vector2:
	var viewport_rect: Rect2 = get_viewport_rect()
	var margin: float = 80.0
	if wave_config != null:
		margin = float(wave_config.get("spawn_margin"))
	var side: int = randi() % 4
	match side:
		0:
			return Vector2(randf_range(margin, viewport_rect.size.x - margin), margin)
		1:
			return Vector2(randf_range(margin, viewport_rect.size.x - margin), viewport_rect.size.y - margin)
		2:
			return Vector2(margin, randf_range(margin, viewport_rect.size.y - margin))
		_:
			return Vector2(viewport_rect.size.x - margin, randf_range(margin, viewport_rect.size.y - margin))

func _apply_wave_config() -> void:
	if wave_config == null:
		return
	enemy_spawn_timer.wait_time = float(wave_config.get("enemy_spawn_interval"))

func enter_elite_wave(elite_scene: PackedScene = null) -> void:
	elite_active = true
	enemy_spawn_timer.stop()
	_clear_enemies()
	_spawn_elite_enemy(elite_scene)

func exit_elite_wave() -> void:
	elite_active = false
	enemy_spawn_timer.start()

func get_enemy_count() -> int:
	return enemy_container.get_child_count()

func _clear_enemies() -> void:
	for enemy in enemy_container.get_children():
		enemy.queue_free()

func _spawn_elite_enemy(elite_scene: PackedScene = null) -> void:
	var spawn_scene: PackedScene = elite_scene
	if spawn_scene == null:
		spawn_scene = basic_enemy_scene
	if spawn_scene == null:
		return

	var elite_enemy: Node2D = spawn_scene.instantiate()
	elite_enemy.global_position = _pick_spawn_position()
	_apply_elite_tuning(elite_enemy)
	enemy_container.add_child(elite_enemy)

func _pick_normal_enemy_config() -> Resource:
	if normal_enemy_configs.is_empty():
		return null

	var total_weight: int = 0
	for enemy_config in normal_enemy_configs:
		if enemy_config == null:
			continue
		total_weight += max(enemy_config.spawn_weight, 1)

	if total_weight <= 0:
		return normal_enemy_configs[randi() % normal_enemy_configs.size()]

	var roll: int = randi() % total_weight
	var running_weight: int = 0
	for enemy_config in normal_enemy_configs:
		if enemy_config == null:
			continue
		running_weight += max(enemy_config.spawn_weight, 1)
		if roll < running_weight:
			return enemy_config

	return normal_enemy_configs[0]

func _apply_elite_tuning(enemy: Node2D) -> void:
	enemy.add_to_group("elite")
	if enemy.has_method("set"):
		var cfg: Resource = enemy.get("config")
		if cfg != null:
			var elite_cfg: Resource = cfg.duplicate()
			if elite_cfg.has_method("set"):
				elite_cfg.set("max_hp", int(cfg.get("max_hp")) * 3)
				elite_cfg.set("contact_damage", int(cfg.get("contact_damage")) * 2)
				elite_cfg.set("move_speed", float(cfg.get("move_speed")) * 0.85)
				elite_cfg.set("contact_interval", float(cfg.get("contact_interval")) * 0.85)
				elite_cfg.set("xp_reward", int(cfg.get("xp_reward")) * 4)
				enemy.set("config", elite_cfg)

	enemy.scale = Vector2(1.5, 1.5)
