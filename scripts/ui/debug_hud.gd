extends CanvasLayer

@onready var debug_label: Label = $MarginContainer/DebugLabel

var hp_text: String = "HP --/--"
var kills: int = 0
var light_text: String = "光照 --"

func _ready() -> void:
	GameFlow.state_changed.connect(_on_state_changed)
	GameFlow.player_hp_changed.connect(_on_player_hp_changed)
	GameFlow.kill_count_changed.connect(_on_kill_count_changed)
	GameFlow.visibility_debug_changed.connect(_on_visibility_debug_changed)

func _process(_delta: float) -> void:
	debug_label.text = "状态: %s\n时间: %s\n%s\n%s\n击杀: %d\n重开: R\n升级测试: L" % [
		_state_name(GameFlow.state),
		GameFlow.get_elapsed_time_text(),
		hp_text,
		light_text,
		kills,
	]

func _on_state_changed(_new_state: int) -> void:
	pass

func _on_player_hp_changed(current_hp: int, max_hp: int) -> void:
	hp_text = "HP %d/%d" % [current_hp, max_hp]

func _on_kill_count_changed(total_kills: int) -> void:
	kills = total_kills

func _on_visibility_debug_changed(cone_length: float, hp_ratio: float) -> void:
	light_text = "光照 %.0f | HP系数 %.2f" % [cone_length, hp_ratio]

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
		GameFlow.GameState.PLAYER_DEAD:
			return "PLAYER_DEAD"
		_:
			return "UNKNOWN"
