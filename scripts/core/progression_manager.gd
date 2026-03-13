extends Node

signal upgrade_offer_generated(options: Array)
signal shooting_stats_changed(stats: Dictionary)
signal light_stats_changed(stats: Dictionary)
signal xp_changed(current_xp: int, threshold: int, current_level: int, pending_choices: int)

const PLAYER_CONFIG_PATH := "res://data/player/player_config_default.tres"
const PROJECTILE_CONFIG_PATH := "res://data/projectiles/bullet_config_default.tres"
const PROGRESSION_CONFIG_PATH := "res://data/progression/progression_config_default.tres"
const VISIBILITY_CONFIG_PATH := "res://data/visibility/visibility_config_default.tres"

const UPGRADE_DEFS := {
	"quick_trigger": {
		"title": "快扳机",
		"description": "射击间隔 -12%",
		"category": "shooting",
		"max_stacks": 3,
		"weight": 35,
		"min_pick_index": 1,
	},
	"high_velocity": {
		"title": "高压弹芯",
		"description": "子弹速度 +20%",
		"category": "shooting",
		"max_stacks": 3,
		"weight": 25,
		"min_pick_index": 1,
	},
	"heavy_round": {
		"title": "重装药弹",
		"description": "子弹伤害 +35%",
		"category": "shooting",
		"max_stacks": 2,
		"weight": 30,
		"min_pick_index": 1,
	},
	"piercing_round": {
		"title": "穿透弹",
		"description": "子弹穿透 +1",
		"category": "shooting",
		"max_stacks": 1,
		"weight": 10,
		"min_pick_index": 3,
	},
	"wide_illumination": {
		"title": "宽域照明",
		"description": "主灯宽度 +8°",
		"category": "light",
		"max_stacks": 4,
		"weight": 12,
		"min_pick_index": 1,
	},
	"long_focus": {
		"title": "远程聚光",
		"description": "主灯长度 +35",
		"category": "light",
		"max_stacks": 4,
		"weight": 12,
		"min_pick_index": 1,
	},
	"fearful_drag": {
		"title": "畏光迟滞",
		"description": "畏光怪减速 +10%",
		"category": "light",
		"max_stacks": 4,
		"weight": 10,
		"min_pick_index": 1,
	},
	"etching_burn": {
		"title": "灼光蚀刻",
		"description": "光照伤害 +4 DPS",
		"category": "light",
		"max_stacks": 5,
		"weight": 10,
		"min_pick_index": 3,
	},
	"turning_servo": {
		"title": "转向伺服",
		"description": "灯转向速度 +120°/s",
		"category": "light",
		"max_stacks": 5,
		"weight": 10,
		"min_pick_index": 1,
	},
	"close_fill": {
		"title": "近身补灯",
		"description": "近身弱光圈 +12",
		"category": "light",
		"max_stacks": 4,
		"weight": 9,
		"min_pick_index": 1,
	},
	"sky_eye_duration": {
		"title": "天眼·延时",
		"description": "天眼持续时间 +1 秒",
		"category": "active_skill",
		"max_stacks": 3,
		"weight": 8,
		"min_pick_index": 1,
	},
	"sky_eye_cooldown": {
		"title": "天眼·聚焦",
		"description": "天眼冷却 -2 秒",
		"category": "active_skill",
		"max_stacks": 3,
		"weight": 8,
		"min_pick_index": 1,
	},
}

const LIGHT_WIDE_STEP_DEG := 8.0
const LIGHT_LENGTH_STEP := 35.0
const LIGHT_SLOW_STEP := 0.10
const LIGHT_DAMAGE_STEP := 4.0
const LIGHT_TURN_SPEED_STEP := 120.0
const NEAR_LIGHT_RADIUS_STEP := 12.0

var offered_upgrades: Array[String] = []
var upgrade_levels := {
	"quick_trigger": 0,
	"high_velocity": 0,
	"heavy_round": 0,
	"piercing_round": 0,
	"wide_illumination": 0,
	"long_focus": 0,
	"fearful_drag": 0,
	"etching_burn": 0,
	"turning_servo": 0,
	"close_fill": 0,
}
var total_upgrade_picks: int = 0
var base_shoot_interval: float = 0.42
var base_bullet_speed: float = 700.0
var base_bullet_damage: int = 20
var base_front_cone_length: float = 300.0
var base_front_cone_angle_deg: float = 64.0
var base_cone_length_scale_at_zero_hp: float = 0.45
var base_near_light_radius: float = 72.0
var base_light_turn_speed_deg_per_second: float = 300.0
var base_fearful_light_slow_ratio: float = 0.10
var base_fearful_light_damage_per_second: float = 0.0
var base_light_damage_tick_seconds: float = 0.25
var current_xp: int = 0
var current_level: int = 0
var pending_upgrade_choices: int = 0
var level_thresholds: PackedInt32Array = [40, 90, 160, 250]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_runtime_configs()
	_emit_runtime_debug()
	GameFlow.run_reset.connect(_on_run_reset)
	GameFlow.upgrade_option_selected.connect(_on_upgrade_option_selected)
	GameFlow.upgrade_choice_ended.connect(_on_upgrade_choice_ended)

func begin_debug_upgrade_choice() -> void:
	pending_upgrade_choices += 1
	_try_start_pending_upgrade_choice()

func gain_xp(amount: int) -> void:
	if amount <= 0:
		return
	current_xp += amount
	_consume_level_thresholds()
	_emit_xp_state()
	_try_start_pending_upgrade_choice()

func get_current_shoot_interval(base_interval: float) -> float:
	var quick_stacks: int = int(upgrade_levels["quick_trigger"])
	var interval: float = base_interval * pow(0.88, quick_stacks)
	var lower_bound: float = max(base_interval * 0.65, 0.22)
	return max(interval, lower_bound)

func get_current_bullet_speed(base_speed: float) -> float:
	var speed_stacks: int = int(upgrade_levels["high_velocity"])
	return base_speed * pow(1.2, speed_stacks)

func get_bullet_damage_multiplier() -> float:
	return 1.0 + 0.35 * int(upgrade_levels["heavy_round"])

func get_bullet_pierce_bonus() -> int:
	return int(upgrade_levels["piercing_round"])

func get_front_cone_angle_deg() -> float:
	return base_front_cone_angle_deg + LIGHT_WIDE_STEP_DEG * int(upgrade_levels["wide_illumination"])

func get_front_cone_length_at_full_hp() -> float:
	return base_front_cone_length + LIGHT_LENGTH_STEP * int(upgrade_levels["long_focus"])

func get_cone_length_scale_at_zero_hp() -> float:
	return base_cone_length_scale_at_zero_hp

func get_near_light_radius() -> float:
	return base_near_light_radius + NEAR_LIGHT_RADIUS_STEP * int(upgrade_levels["close_fill"])

func get_light_turn_speed_deg_per_second() -> float:
	return base_light_turn_speed_deg_per_second + LIGHT_TURN_SPEED_STEP * int(upgrade_levels["turning_servo"])

func get_fearful_light_slow_ratio() -> float:
	return clamp(base_fearful_light_slow_ratio + LIGHT_SLOW_STEP * int(upgrade_levels["fearful_drag"]), 0.0, 0.95)

func get_fearful_light_damage_per_second() -> float:
	return base_fearful_light_damage_per_second + LIGHT_DAMAGE_STEP * int(upgrade_levels["etching_burn"])

func get_light_damage_tick_seconds() -> float:
	return base_light_damage_tick_seconds

func get_current_level() -> int:
	return current_level

func get_current_xp() -> int:
	return current_xp

func get_current_threshold() -> int:
	if level_thresholds.is_empty():
		return 0
	var threshold_index: int = min(current_level, level_thresholds.size() - 1)
	return max(level_thresholds[threshold_index], 1)

func get_upgrade_offer_details() -> Array[Dictionary]:
	var details: Array[Dictionary] = []
	for upgrade_id in offered_upgrades:
		var definition: Dictionary = UPGRADE_DEFS[upgrade_id]
		var current_stacks: int = _get_current_upgrade_stacks(upgrade_id)
		details.append({
			"id": upgrade_id,
			"title": String(definition["title"]),
			"description": String(definition["description"]),
			"category": String(definition["category"]),
			"stack_text": _build_stack_text(current_stacks, int(definition["max_stacks"])),
		})
	return details

func get_shooting_debug_text() -> String:
	var interval: float = get_current_shoot_interval(base_shoot_interval)
	var speed: float = get_current_bullet_speed(base_bullet_speed)
	var damage: int = int(round(base_bullet_damage * get_bullet_damage_multiplier()))
	var pierce: int = get_bullet_pierce_bonus()
	return "射击 %.2fs | 速度 %.0f | 伤害 %d | 穿透 %d" % [interval, speed, damage, pierce]

func get_light_debug_text() -> String:
	return "主灯 %.0f°/%.0f | 转向 %.0f°/s | 减速 %.0f%% | 光伤 %.0f/s | 近身 %.0f" % [
		get_front_cone_angle_deg(),
		get_front_cone_length_at_full_hp(),
		get_light_turn_speed_deg_per_second(),
		get_fearful_light_slow_ratio() * 100.0,
		get_fearful_light_damage_per_second(),
		get_near_light_radius(),
	]

func get_xp_debug_text() -> String:
	var threshold: int = get_current_threshold()
	if threshold <= 0:
		return "Lv %d | XP MAX" % current_level
	return "Lv %d | XP %d/%d" % [current_level, current_xp, threshold]

func _generate_upgrade_offer() -> Array[String]:
	offered_upgrades.clear()
	var picked_count: int = total_upgrade_picks + 1
	var candidates: Array[String] = []
	for upgrade_id in UPGRADE_DEFS.keys():
		if not _can_offer_upgrade(upgrade_id, picked_count):
			continue
		candidates.append(upgrade_id)

	while not candidates.is_empty() and offered_upgrades.size() < 3:
		var chosen_id: String = _pick_weighted_upgrade(candidates)
		offered_upgrades.append(chosen_id)
		candidates.erase(chosen_id)

	upgrade_offer_generated.emit(get_upgrade_offer_details())
	return offered_upgrades

func _pick_weighted_upgrade(candidates: Array[String]) -> String:
	var total_weight: int = 0
	for upgrade_id in candidates:
		total_weight += int(UPGRADE_DEFS[upgrade_id]["weight"])

	var roll: int = randi_range(1, total_weight)
	var cursor: int = 0
	for upgrade_id in candidates:
		cursor += int(UPGRADE_DEFS[upgrade_id]["weight"])
		if roll <= cursor:
			return upgrade_id
	return candidates[0]

func _on_upgrade_option_selected(option_index: int) -> void:
	if option_index < 0 or option_index >= offered_upgrades.size():
		return
	var upgrade_id: String = offered_upgrades[option_index]
	_apply_upgrade(upgrade_id)
	total_upgrade_picks += 1
	pending_upgrade_choices = max(pending_upgrade_choices - 1, 0)
	offered_upgrades.clear()
	_emit_runtime_debug()
	if pending_upgrade_choices > 0:
		call_deferred("_try_start_pending_upgrade_choice")

func _on_run_reset() -> void:
	for upgrade_id in upgrade_levels.keys():
		upgrade_levels[upgrade_id] = 0
	total_upgrade_picks = 0
	offered_upgrades.clear()
	current_xp = 0
	current_level = 0
	pending_upgrade_choices = 0
	_load_runtime_configs()
	_emit_runtime_debug()

func _on_upgrade_choice_ended() -> void:
	if pending_upgrade_choices > 0:
		call_deferred("_try_start_pending_upgrade_choice")

func _load_runtime_configs() -> void:
	var player_config: Resource = load(PLAYER_CONFIG_PATH)
	if player_config != null:
		base_shoot_interval = float(player_config.get("shoot_interval"))
		base_bullet_speed = float(player_config.get("bullet_speed"))

	var projectile_config: Resource = load(PROJECTILE_CONFIG_PATH)
	if projectile_config != null:
		base_bullet_damage = int(projectile_config.get("damage"))

	var progression_config: Resource = load(PROGRESSION_CONFIG_PATH)
	if progression_config != null:
		level_thresholds = progression_config.get("level_thresholds")

	var visibility_config: Resource = load(VISIBILITY_CONFIG_PATH)
	if visibility_config != null:
		base_front_cone_length = float(visibility_config.get("cone_length_at_full_hp"))
		base_front_cone_angle_deg = float(visibility_config.get("cone_angle_deg"))
		base_cone_length_scale_at_zero_hp = float(visibility_config.get("cone_length_scale_at_zero_hp"))
		base_near_light_radius = float(visibility_config.get("near_light_radius"))
		base_light_turn_speed_deg_per_second = float(visibility_config.get("light_turn_speed_deg_per_second"))
		base_fearful_light_slow_ratio = float(visibility_config.get("fearful_light_slow_ratio"))
		base_fearful_light_damage_per_second = float(visibility_config.get("fearful_light_damage_per_second"))
		base_light_damage_tick_seconds = float(visibility_config.get("light_damage_tick_seconds"))

func _emit_runtime_debug() -> void:
	shooting_stats_changed.emit({
		"text": get_shooting_debug_text(),
		"offer_count": offered_upgrades.size(),
	})
	light_stats_changed.emit({
		"text": get_light_debug_text(),
	})
	_emit_xp_state()

func _emit_xp_state() -> void:
	xp_changed.emit(current_xp, get_current_threshold(), current_level, pending_upgrade_choices)

func _build_stack_text(current_stacks: int, max_stacks: int) -> String:
	return "层数 %d/%d" % [current_stacks + 1, max_stacks]

func _consume_level_thresholds() -> void:
	var threshold: int = get_current_threshold()
	while threshold > 0 and current_xp >= threshold:
		current_xp -= threshold
		current_level += 1
		pending_upgrade_choices += 1
		threshold = get_current_threshold()

func _try_start_pending_upgrade_choice() -> void:
	if pending_upgrade_choices <= 0:
		return
	if GameFlow.is_choice_active():
		return
	if offered_upgrades.is_empty():
		if _generate_upgrade_offer().is_empty():
			return
	GameFlow.begin_upgrade_choice()

func _can_offer_upgrade(upgrade_id: String, picked_count: int) -> bool:
	var definition: Dictionary = UPGRADE_DEFS[upgrade_id]
	if picked_count < int(definition["min_pick_index"]):
		return false
	if String(definition["category"]) == "active_skill":
		return ActiveSkillManager.can_offer_progression_upgrade(upgrade_id)
	return _get_current_upgrade_stacks(upgrade_id) < int(definition["max_stacks"])

func _get_current_upgrade_stacks(upgrade_id: String) -> int:
	var definition: Dictionary = UPGRADE_DEFS[upgrade_id]
	if String(definition["category"]) == "active_skill":
		return ActiveSkillManager.get_progression_upgrade_stacks(upgrade_id)
	return int(upgrade_levels.get(upgrade_id, 0))

func _apply_upgrade(upgrade_id: String) -> void:
	var definition: Dictionary = UPGRADE_DEFS[upgrade_id]
	if String(definition["category"]) == "active_skill":
		ActiveSkillManager.apply_progression_upgrade(upgrade_id)
		return
	upgrade_levels[upgrade_id] = int(upgrade_levels[upgrade_id]) + 1
