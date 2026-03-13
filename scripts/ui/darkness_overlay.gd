extends CanvasLayer

@export var config: Resource
@onready var overlay_rect: ColorRect = $Overlay

func _ready() -> void:
	_apply_static_uniforms()

func _process(_delta: float) -> void:
	var mat := overlay_rect.material as ShaderMaterial
	if mat == null or not LightRuntime.has_active_player():
		return
	overlay_rect.visible = not ActiveSkillManager.is_global_reveal_active()
	if not overlay_rect.visible:
		GameFlow.notify_visibility_debug(LightRuntime.get_current_front_length(), LightRuntime.get_hp_ratio())
		return
	var viewport_size := get_viewport().get_visible_rect().size
	mat.set_shader_parameter("viewport_size", viewport_size)
	mat.set_shader_parameter("player_screen_pos", LightRuntime.get_player_position())
	mat.set_shader_parameter("front_dir", LightRuntime.get_front_dir())
	mat.set_shader_parameter("near_radius", LightRuntime.get_near_light_radius())
	mat.set_shader_parameter("front_cone_length", LightRuntime.get_current_front_length())
	mat.set_shader_parameter("front_cone_half_angle_cos", cos(deg_to_rad(LightRuntime.get_current_front_angle_deg() * 0.5)))
	GameFlow.notify_visibility_debug(LightRuntime.get_current_front_length(), LightRuntime.get_hp_ratio())

func _apply_static_uniforms() -> void:
	var mat := overlay_rect.material as ShaderMaterial
	if mat == null or config == null:
		return
	mat.set_shader_parameter("darkness_alpha", float(config.get("darkness_alpha")))
