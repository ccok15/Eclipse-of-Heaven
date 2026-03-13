extends Resource
class_name EnemyConfig

@export var move_speed: float = 110.0
@export var max_hp: int = 40
@export var contact_damage: int = 10
@export var contact_interval: float = 0.8
@export var contact_range: float = 26.0
@export var xp_reward: int = 10
@export_enum("fearful", "neutral", "seeker") var light_affinity: String = "fearful"
