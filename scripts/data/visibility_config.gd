extends Resource
class_name VisibilityConfig

@export_range(0.0, 1.0, 0.01) var darkness_alpha: float = 0.96
@export_range(20.0, 180.0, 1.0) var near_light_radius: float = 72.0
@export_range(60.0, 600.0, 1.0) var cone_length_at_full_hp: float = 300.0
@export_range(0.2, 1.0, 0.01) var cone_length_scale_at_zero_hp: float = 0.45
@export_range(20.0, 140.0, 1.0) var cone_angle_deg: float = 64.0
@export_range(60.0, 1200.0, 1.0) var light_turn_speed_deg_per_second: float = 300.0
@export_range(0.0, 1.0, 0.01) var fearful_light_slow_ratio: float = 0.10
@export_range(0.0, 40.0, 0.1) var fearful_light_damage_per_second: float = 0.0
@export_range(0.05, 1.0, 0.01) var light_damage_tick_seconds: float = 0.25
