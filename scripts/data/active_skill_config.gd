extends Resource
class_name ActiveSkillConfig

@export var skill_id: StringName
@export var title: String = ""
@export_multiline var description: String = ""
@export var implemented: bool = true
@export var cast_key_label: String = "Space"
@export_range(0.0, 60.0, 0.1) var base_cooldown_seconds: float = 10.0
@export_range(0.0, 10.0, 0.1) var base_duration_seconds: float = 1.0
@export_range(0.0, 5.0, 0.1) var duration_upgrade_step: float = 1.0
@export_range(0.0, 5.0, 0.1) var cooldown_upgrade_step: float = 2.0
@export_range(0, 10, 1) var max_duration_upgrades: int = 3
@export_range(0, 10, 1) var max_cooldown_upgrades: int = 3
