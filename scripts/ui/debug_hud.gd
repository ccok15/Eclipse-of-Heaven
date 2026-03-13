extends CanvasLayer

@onready var xp_label: Label = $MarginContainer/VBoxContainer/XPLabel
@onready var xp_bar: ProgressBar = $MarginContainer/VBoxContainer/XPBar
@onready var debug_label: Label = $MarginContainer/VBoxContainer/DebugLabel

var hp_text: String = "HP --/--"
var kills: int = 0
var light_visibility_text: String = "光照 --"
var light_build_text: String = "灯构建 --"
var shooting_text: String = "射击 --"
var active_skill_text: String = "主动技能 --"
var xp_text: String = "Lv 0 | XP 0/40"

func _ready() -> void:
	GameFlow.state_changed.connect(_on_state_changed)
	GameFlow.player_hp_changed.connect(_on_player_hp_changed)
	GameFlow.kill_count_changed.connect(_on_kill_count_changed)
	GameFlow.visibility_debug_changed.connect(_on_visibility_debug_changed)
	ProgressionManager.shooting_stats_changed.connect(_on_shooting_stats_changed)
	ProgressionManager.light_stats_changed.connect(_on_light_stats_changed)
	ProgressionManager.xp_changed.connect(_on_xp_changed)
	ActiveSkillManager.skill_state_changed.connect(_on_active_skill_state_changed)

func _process(_delta: float) -> void:
	xp_label.text = xp_text
	debug_label.text = "状态: %s\n时间: %s\n%s\n%s\n%s\n%s\n%s\n击杀: %d\n重开: R\n升级测试: L\n主动技能测试: K" % [
		_state_name(GameFlow.state),
		GameFlow.get_elapsed_time_text(),
		hp_text,
		light_visibility_text,
		light_build_text,
		shooting_text,
		active_skill_text,
		kills,
	]

func _on_state_changed(_new_state: int) -> void:
	pass

func _on_player_hp_changed(current_hp: int, max_hp: int) -> void:
	hp_text = "HP %d/%d" % [current_hp, max_hp]

func _on_kill_count_changed(total_kills: int) -> void:
	kills = total_kills

func _on_visibility_debug_changed(cone_length: float, hp_ratio: float) -> void:
	light_visibility_text = "当前前灯 %.0f | HP系数 %.2f" % [cone_length, hp_ratio]

func _on_shooting_stats_changed(stats: Dictionary) -> void:
	shooting_text = String(stats.get("text", "射击 --"))

func _on_light_stats_changed(stats: Dictionary) -> void:
	light_build_text = String(stats.get("text", "灯构建 --"))

func _on_xp_changed(current_xp: int, threshold: int, current_level: int, _pending_choices: int) -> void:
	if threshold <= 0:
		xp_text = "Lv %d | XP MAX" % current_level
		xp_bar.max_value = 1.0
		xp_bar.value = 1.0
		return
	xp_text = "Lv %d | XP %d/%d" % [current_level, current_xp, threshold]
	xp_bar.max_value = float(threshold)
	xp_bar.value = min(float(current_xp), xp_bar.max_value)

func _on_active_skill_state_changed(state: Dictionary) -> void:
	active_skill_text = String(state.get("text", "主动技能 --"))

func _state_name(state: int) -> String:
	match state:
		GameFlow.GameState.BOOT:
			return "BOOT"
		GameFlow.GameState.RUN_WAVE:
			return "RUN_WAVE"
		GameFlow.GameState.RUN_ELITE:
			return "RUN_ELITE"
		GameFlow.GameState.CYCLE_SETTLEMENT:
			return "CYCLE_SETTLEMENT"
		GameFlow.GameState.UPGRADE_SELECT:
			return "UPGRADE_SELECT"
		GameFlow.GameState.ACTIVE_SKILL_SELECT:
			return "ACTIVE_SKILL_SELECT"
		GameFlow.GameState.PLAYER_DEAD:
			return "PLAYER_DEAD"
		_:
			return "UNKNOWN"
