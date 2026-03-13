extends Area2D

@export var config: Resource
@export var damage: int = 20
@export var life_seconds: float = 1.2

var direction: Vector2 = Vector2.RIGHT
var speed: float = 600.0
var remaining_pierces: int = 0

func _ready() -> void:
	_apply_config()
	_apply_runtime_modifiers()
	body_entered.connect(_on_body_entered)

func setup(new_direction: Vector2, new_speed: float) -> void:
	direction = new_direction.normalized()
	speed = new_speed

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	life_seconds -= delta
	if life_seconds <= 0.0:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("enemy") and body.has_method("take_damage"):
		body.take_damage(damage)
		if remaining_pierces > 0:
			remaining_pierces -= 1
			return
		queue_free()

func _apply_config() -> void:
	if config == null:
		return
	damage = int(config.get("damage"))
	life_seconds = float(config.get("life_seconds"))

func _apply_runtime_modifiers() -> void:
	damage = int(round(float(damage) * ProgressionManager.get_bullet_damage_multiplier()))
	remaining_pierces = ProgressionManager.get_bullet_pierce_bonus()
