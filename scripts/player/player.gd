extends CharacterBody2D

@export var config: Resource
@export var move_speed: float = 240.0
@export var max_hp: int = 100
@export var bullet_scene: PackedScene
@export var shoot_interval: float = 0.42
@export var bullet_speed: float = 700.0
@export var shoot_offset: float = 22.0
@export var hit_invuln_seconds: float = 0.5
@export var blink_interval_seconds: float = 0.08

var current_hp: int
var shoot_cooldown: float = 0.0
var hit_invuln_left: float = 0.0
@onready var body_visual: CanvasItem = $Body

func _ready() -> void:
	add_to_group("player")
	_apply_config()
	current_hp = max_hp
	GameFlow.notify_player_hp(current_hp, max_hp)

func _physics_process(delta: float) -> void:
	if GameFlow.upgrade_choice_active:
		velocity = Vector2.ZERO
		move_and_slide()
		_update_timers(delta)
		return
	_update_movement()
	_update_facing()
	_update_timers(delta)
	_try_shoot()

func _update_movement() -> void:
	var x: int = int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	var y: int = int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	var input_dir := Vector2(x, y).normalized()
	velocity = input_dir * move_speed
	move_and_slide()

func _update_facing() -> void:
	look_at(get_global_mouse_position())

func _update_timers(delta: float) -> void:
	shoot_cooldown = max(shoot_cooldown - delta, 0.0)
	hit_invuln_left = max(hit_invuln_left - delta, 0.0)
	_update_invuln_blink()

func _try_shoot() -> void:
	if bullet_scene == null:
		return
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	if shoot_cooldown > 0.0:
		return
	shoot_cooldown = shoot_interval
	var bullet: Area2D = bullet_scene.instantiate()
	var aim_dir: Vector2 = (get_global_mouse_position() - global_position).normalized()
	bullet.global_position = global_position + aim_dir * shoot_offset
	if bullet.has_method("setup"):
		bullet.setup(aim_dir, bullet_speed)
	get_tree().current_scene.add_child(bullet)

func take_damage(value: int) -> void:
	if value <= 0:
		return
	if GameFlow.upgrade_choice_active:
		return
	if hit_invuln_left > 0.0:
		return
	hit_invuln_left = hit_invuln_seconds
	current_hp = max(current_hp - value, 0)
	GameFlow.notify_player_hp(current_hp, max_hp)
	if current_hp <= 0:
		GameFlow.set_state(GameFlow.GameState.PLAYER_DEAD)
		queue_free()

func _apply_config() -> void:
	if config == null:
		return
	move_speed = float(config.get("move_speed"))
	max_hp = int(config.get("max_hp"))
	shoot_interval = float(config.get("shoot_interval"))
	bullet_speed = float(config.get("bullet_speed"))
	shoot_offset = float(config.get("shoot_offset"))
	hit_invuln_seconds = float(config.get("hit_invuln_seconds"))

func _update_invuln_blink() -> void:
	if body_visual == null:
		return
	if hit_invuln_left > 0.0:
		var blink_phase: int = int(floor(hit_invuln_left / blink_interval_seconds))
		body_visual.visible = (blink_phase % 2) == 0
		return
	body_visual.visible = true
