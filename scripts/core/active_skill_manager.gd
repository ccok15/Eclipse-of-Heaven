extends Node

signal reward_offer_generated(options: Array)
signal skill_state_changed(state: Dictionary)

const SKY_EYE_ID := &"sky_eye"
const PLACEHOLDER_A_ID := &"placeholder_a"
const PLACEHOLDER_B_ID := &"placeholder_b"
const SKY_EYE_DURATION_UPGRADE_ID := "sky_eye_duration"
const SKY_EYE_COOLDOWN_UPGRADE_ID := "sky_eye_cooldown"
const ACTIVE_SKILL_PATHS := {
	SKY_EYE_ID: "res://data/active_skills/sky_eye.tres",
	PLACEHOLDER_A_ID: "res://data/active_skills/placeholder_a.tres",
	PLACEHOLDER_B_ID: "res://data/active_skills/placeholder_b.tres",
}

var skill_configs: Dictionary = {}
var offered_skill_ids: Array[StringName] = []
var equipped_skill_id: StringName = &""
var cooldown_remaining: float = 0.0
var active_effect_remaining: float = 0.0
var sky_eye_duration_stacks: int = 0
var sky_eye_cooldown_stacks: int = 0
var last_state_text: String = ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_skill_configs()
	_emit_skill_state()
	GameFlow.run_reset.connect(_on_run_reset)
	GameFlow.active_skill_option_selected.connect(_on_active_skill_option_selected)

func _process(delta: float) -> void:
	if GameFlow.is_choice_active():
		return
	var changed: bool = false
	if active_effect_remaining > 0.0:
		active_effect_remaining = max(active_effect_remaining - delta, 0.0)
		changed = true
	if cooldown_remaining > 0.0:
		cooldown_remaining = max(cooldown_remaining - delta, 0.0)
		changed = true
	if changed:
		_emit_skill_state()

func begin_debug_reward_choice() -> void:
	_begin_reward_choice()

func begin_elite_reward_choice() -> void:
	_begin_reward_choice()

func try_cast_equipped_skill() -> bool:
	if GameFlow.is_choice_active():
		return false
	if GameFlow.state == GameFlow.GameState.PLAYER_DEAD:
		return false
	var config := _get_equipped_skill_config()
	if config == null:
		return false
	if not bool(config.get("implemented")):
		return false
	if cooldown_remaining > 0.0:
		return false

	match equipped_skill_id:
		SKY_EYE_ID:
			active_effect_remaining = get_sky_eye_duration_seconds()
			cooldown_remaining = get_sky_eye_cooldown_seconds()
			_emit_skill_state()
			return true
		_:
			return false

func is_global_reveal_active() -> bool:
	return equipped_skill_id == SKY_EYE_ID and active_effect_remaining > 0.0

func get_head_label_text() -> String:
	var config := _get_equipped_skill_config()
	if config == null:
		return ""
	if not bool(config.get("implemented")):
		return "DEV"
	if cooldown_remaining > 0.0:
		return str(int(ceil(cooldown_remaining)))
	return "READY"

func get_debug_text() -> String:
	var config := _get_equipped_skill_config()
	if config == null:
		return "主动技能 --"
	if not bool(config.get("implemented")):
		return "主动技能 %s（开发中）" % String(config.get("title"))
	if cooldown_remaining > 0.0:
		return "主动技能 %s %.1fs | 持续 %.1fs" % [
			String(config.get("title")),
			cooldown_remaining,
			get_sky_eye_duration_seconds(),
		]
	return "主动技能 %s READY | 持续 %.1fs | CD %.1fs" % [
		String(config.get("title")),
		get_sky_eye_duration_seconds(),
		get_sky_eye_cooldown_seconds(),
	]

func has_progression_skill(skill_id: StringName) -> bool:
	return equipped_skill_id == skill_id and _get_equipped_skill_config() != null and bool(_get_equipped_skill_config().get("implemented"))

func can_offer_progression_upgrade(upgrade_id: String) -> bool:
	if equipped_skill_id != SKY_EYE_ID:
		return false
	match upgrade_id:
		SKY_EYE_DURATION_UPGRADE_ID:
			return sky_eye_duration_stacks < int(skill_configs[SKY_EYE_ID].get("max_duration_upgrades"))
		SKY_EYE_COOLDOWN_UPGRADE_ID:
			return sky_eye_cooldown_stacks < int(skill_configs[SKY_EYE_ID].get("max_cooldown_upgrades"))
		_:
			return false

func get_progression_upgrade_stacks(upgrade_id: String) -> int:
	match upgrade_id:
		SKY_EYE_DURATION_UPGRADE_ID:
			return sky_eye_duration_stacks
		SKY_EYE_COOLDOWN_UPGRADE_ID:
			return sky_eye_cooldown_stacks
		_:
			return 0

func apply_progression_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		SKY_EYE_DURATION_UPGRADE_ID:
			sky_eye_duration_stacks += 1
		SKY_EYE_COOLDOWN_UPGRADE_ID:
			sky_eye_cooldown_stacks += 1
	_emit_skill_state()

func get_sky_eye_duration_seconds() -> float:
	var config: Resource = skill_configs.get(SKY_EYE_ID)
	if config == null:
		return 0.0
	return float(config.get("base_duration_seconds")) + float(config.get("duration_upgrade_step")) * sky_eye_duration_stacks

func get_sky_eye_cooldown_seconds() -> float:
	var config: Resource = skill_configs.get(SKY_EYE_ID)
	if config == null:
		return 0.0
	var base_cooldown: float = float(config.get("base_cooldown_seconds"))
	var cooldown_step: float = float(config.get("cooldown_upgrade_step"))
	return max(base_cooldown - cooldown_step * sky_eye_cooldown_stacks, 0.5)

func get_reward_offer_details() -> Array[Dictionary]:
	var details: Array[Dictionary] = []
	for skill_id in offered_skill_ids:
		var config: Resource = skill_configs.get(skill_id)
		if config == null:
			continue
		details.append({
			"id": String(skill_id),
			"title": String(config.get("title")),
			"description": String(config.get("description")),
			"stack_text": _build_offer_footer(config),
		})
	return details

func _begin_reward_choice() -> void:
	if GameFlow.active_skill_choice_active:
		return
	if GameFlow.is_choice_active():
		return
	if GameFlow.state == GameFlow.GameState.PLAYER_DEAD:
		return
	offered_skill_ids = [SKY_EYE_ID, PLACEHOLDER_A_ID, PLACEHOLDER_B_ID]
	offered_skill_ids.shuffle()
	reward_offer_generated.emit(get_reward_offer_details())
	GameFlow.begin_active_skill_choice()

func _on_active_skill_option_selected(option_index: int) -> void:
	if option_index < 0 or option_index >= offered_skill_ids.size():
		return
	_equip_skill(offered_skill_ids[option_index])
	offered_skill_ids.clear()
	_emit_skill_state()

func _equip_skill(skill_id: StringName) -> void:
	equipped_skill_id = skill_id
	cooldown_remaining = 0.0
	active_effect_remaining = 0.0
	if equipped_skill_id != SKY_EYE_ID:
		sky_eye_duration_stacks = 0
		sky_eye_cooldown_stacks = 0

func _get_equipped_skill_config() -> Resource:
	return skill_configs.get(equipped_skill_id)

func _build_offer_footer(config: Resource) -> String:
	if not bool(config.get("implemented")):
		return "占位技能 · 当前可选但无效果"
	if StringName(config.get("skill_id")) == SKY_EYE_ID:
		return "空格释放 · 独立 CD · 后续可升级"
	return "空格释放"

func _load_skill_configs() -> void:
	skill_configs.clear()
	for skill_id in ACTIVE_SKILL_PATHS.keys():
		var config: Resource = load(String(ACTIVE_SKILL_PATHS[skill_id]))
		if config != null:
			skill_configs[skill_id] = config

func _emit_skill_state() -> void:
	var text: String = get_debug_text()
	if text == last_state_text and not GameFlow.active_skill_choice_active:
		return
	last_state_text = text
	skill_state_changed.emit({
		"text": text,
		"head_text": get_head_label_text(),
		"skill_id": String(equipped_skill_id),
		"reveal_active": is_global_reveal_active(),
	})

func _on_run_reset() -> void:
	equipped_skill_id = &""
	cooldown_remaining = 0.0
	active_effect_remaining = 0.0
	sky_eye_duration_stacks = 0
	sky_eye_cooldown_stacks = 0
	offered_skill_ids.clear()
	_emit_skill_state()
