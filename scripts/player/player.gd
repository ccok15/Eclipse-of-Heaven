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
var weapon_aim_angle: float = 0.0
var active_skill_was_pressed: bool = false
@onready var body_visual: CanvasItem = $Body
@onready var cooldown_label: Label = $CooldownLabel

func _ready() -> void:
	add_to_group("player")
	_apply_config()
	current_hp = max_hp
	weapon_aim_angle = global_rotation
	GameFlow.notify_player_hp(current_hp, max_hp)

func _physics_process(delta: float) -> void:
	if GameFlow.is_choice_active():
		velocity = Vector2.ZERO
		move_and_slide()
		_update_facing()
		_update_timers(delta)
		_update_active_skill_label()
		active_skill_was_pressed = Input.is_key_pressed(KEY_SPACE)
		return
	_update_movement()
	_update_facing()
	_update_timers(delta)
	_try_cast_active_skill()
	_try_shoot()
	_update_active_skill_label()

func _update_movement() -> void:
	var x: int = int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	var y: int = int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	var input_dir := Vector2(x, y).normalized()
	velocity = input_dir * move_speed
	move_and_slide()

func _update_facing() -> void:
	weapon_aim_angle = (get_global_mouse_position() - global_position).angle()
	rotation = weapon_aim_angle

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
	var current_shoot_interval: float = _get_current_shoot_interval()
	var current_bullet_speed: float = _get_current_bullet_speed()
	shoot_cooldown = current_shoot_interval
	var bullet: Area2D = bullet_scene.instantiate()
	var aim_dir: Vector2 = Vector2.RIGHT.rotated(weapon_aim_angle)
	bullet.global_position = global_position + aim_dir * shoot_offset
	if bullet.has_method("setup"):
		bullet.setup(aim_dir, current_bullet_speed)
	get_tree().current_scene.add_child(bullet)

func take_damage(value: int) -> void:
	if value <= 0:
		return
	if GameFlow.is_choice_active():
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

func _get_current_shoot_interval() -> float:
	return ProgressionManager.get_current_shoot_interval(shoot_interval)

func _get_current_bullet_speed() -> float:
	return ProgressionManager.get_current_bullet_speed(bullet_speed)

func get_weapon_aim_angle() -> float:
	return weapon_aim_angle

func _try_cast_active_skill() -> void:
	var is_pressed: bool = Input.is_key_pressed(KEY_SPACE)
	if is_pressed and not active_skill_was_pressed:
		ActiveSkillManager.try_cast_equipped_skill()
	active_skill_was_pressed = is_pressed

func _update_active_skill_label() -> void:
	if cooldown_label == null:
		return
	var head_text: String = ActiveSkillManager.get_head_label_text()
	if head_text.is_empty():
		cooldown_label.visible = false
		return
	cooldown_label.visible = true
	cooldown_label.text = head_text
	cooldown_label.global_position = global_position + Vector2(-28.0, -64.0)
	cooldown_label.rotation = 0.0
