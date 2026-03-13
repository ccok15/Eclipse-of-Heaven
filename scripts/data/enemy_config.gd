extends Resource
class_name EnemyConfig

@export_group("Identity")
@export var enemy_code: String = "A"
@export var display_name: String = "追猎体"
@export var display_color: Color = Color(0.92, 0.36, 0.36, 1.0)
@export_enum("Square", "Triangle", "Hexagon", "Diamond") var shape_kind: int = 0
@export_range(0.75, 1.4, 0.05) var display_scale: float = 1.0
@export_range(1, 6, 1) var hp_pip_count: int = 3

@export_group("Spawn")
# Controls how often this enemy appears when Arena uses weighted random selection.
@export_range(1, 10, 1) var spawn_weight: int = 1
# Most roguelite baseline enemies should pressure the player immediately on spawn.
@export_range(0.0, 1.0, 0.01) var direct_chase_spawn_chance: float = 0.85

@export_group("Baseline")
# Baseline chase speed. Higher values quickly increase pressure in low-visibility fights.
@export_range(42.0, 90.0, 1.0) var move_speed: float = 62.0
# Max HP stays in gameplay values; hp_pip_count is only the visual pip display.
@export_range(20, 120, 5) var max_hp: int = 20
# Per-hit contact damage once an attack resolves.
@export_range(4, 14, 1) var contact_damage: int = 10
# Minimum time between two successful attacks.
@export_range(0.45, 1.1, 0.01) var contact_interval: float = 1.0
# Distance threshold for entering attack windup.
@export_range(18.0, 30.0, 0.5) var contact_range: float = 26.0
@export_range(1, 40, 1) var xp_reward: int = 10

@export_group("Sense")
# Aggro radius for wandering-type enemies.
@export_range(240.0, 460.0, 1.0) var detection_range: float = 320.0
# Leave-chase radius. Keep this above detection to avoid jittery disengage.
@export_range(360.0, 620.0, 1.0) var disengage_range: float = 460.0

@export_group("Combat Timing")
# Attack tell before damage. Too low causes unreadable hits; too high feels sluggish.
@export_range(0.10, 0.35, 0.01) var attack_windup: float = 0.20
# Brief opening after an attack resolves.
@export_range(0.16, 0.45, 0.01) var attack_recover: float = 0.25
# Small hit-stop on impact to reinforce feedback.
@export_range(0.04, 0.18, 0.01) var hit_stun_time: float = 0.08

@export_group("Pack Trait")
# Zero disables pack behavior for this enemy type.
@export_range(0.0, 180.0, 1.0) var pack_bonus_radius: float = 0.0
# Speed bonus applied per nearby same-type ally.
@export_range(0.0, 0.20, 0.01) var pack_speed_bonus_per_ally: float = 0.0
# Maximum nearby allies counted toward the pack bonus.
@export_range(0, 6, 1) var max_pack_bonus_allies: int = 0

@export_group("Light Response")
@export_enum("fearful", "neutral", "seeker") var light_affinity: String = "fearful"
