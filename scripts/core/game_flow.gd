extends Node

signal state_changed(new_state: int)
signal player_hp_changed(current_hp: int, max_hp: int)
signal kill_count_changed(total_kills: int)
signal run_reset()
signal visibility_debug_changed(cone_length: float, hp_ratio: float)
signal upgrade_choice_started()
signal upgrade_choice_ended()
signal upgrade_option_selected(option_index: int)
signal active_skill_choice_started()
signal active_skill_choice_ended()
signal active_skill_option_selected(option_index: int)

enum GameState {
	BOOT,
	RUN_WAVE,
	RUN_ELITE,
	CYCLE_SETTLEMENT,
	UPGRADE_SELECT,
	ACTIVE_SKILL_SELECT,
	PLAYER_DEAD,
}

var state: GameState = GameState.BOOT
var elapsed_seconds: float = 0.0
var kill_count: int = 0
var upgrade_choice_active: bool = false
var active_skill_choice_active: bool = false
var upgrade_slow_time_scale: float = 0.03
var _state_before_modal_choice: GameState = GameState.RUN_WAVE

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)
	reset_run()

func _process(delta: float) -> void:
	if state != GameState.PLAYER_DEAD:
		elapsed_seconds += delta

func reset_run() -> void:
	Engine.time_scale = 1.0
	upgrade_choice_active = false
	active_skill_choice_active = false
	_state_before_modal_choice = GameState.RUN_WAVE
	elapsed_seconds = 0.0
	kill_count = 0
	set_state(GameState.RUN_WAVE)
	run_reset.emit()
	kill_count_changed.emit(kill_count)

func set_state(new_state: GameState) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(state)

func register_kill() -> void:
	kill_count += 1
	kill_count_changed.emit(kill_count)

func notify_player_hp(current_hp: int, max_hp: int) -> void:
	player_hp_changed.emit(current_hp, max_hp)

func notify_visibility_debug(cone_length: float, hp_ratio: float) -> void:
	visibility_debug_changed.emit(cone_length, hp_ratio)

func is_choice_active() -> bool:
	return upgrade_choice_active or active_skill_choice_active

func begin_upgrade_choice() -> void:
	if is_choice_active():
		return
	if state == GameState.PLAYER_DEAD:
		return
	upgrade_choice_active = true
	_begin_modal_choice(GameState.UPGRADE_SELECT)
	upgrade_choice_started.emit()

func select_upgrade_option(option_index: int) -> void:
	if not upgrade_choice_active:
		return
	upgrade_option_selected.emit(option_index)
	end_upgrade_choice()

func begin_active_skill_choice() -> void:
	if is_choice_active():
		return
	if state == GameState.PLAYER_DEAD:
		return
	active_skill_choice_active = true
	_begin_modal_choice(GameState.ACTIVE_SKILL_SELECT)
	active_skill_choice_started.emit()

func select_active_skill_option(option_index: int) -> void:
	if not active_skill_choice_active:
		return
	active_skill_option_selected.emit(option_index)
	end_active_skill_choice()

func end_upgrade_choice() -> void:
	if not upgrade_choice_active:
		return
	upgrade_choice_active = false
	_end_modal_choice()
	upgrade_choice_ended.emit()

func end_active_skill_choice() -> void:
	if not active_skill_choice_active:
		return
	active_skill_choice_active = false
	_end_modal_choice()
	active_skill_choice_ended.emit()

func get_elapsed_time_text() -> String:
	var total: int = int(elapsed_seconds)
	var minutes: int = 0
	var seconds: int = total
	while seconds >= 60:
		seconds -= 60
		minutes += 1
	return "%02d:%02d" % [minutes, seconds]

func _begin_modal_choice(modal_state: GameState) -> void:
	_state_before_modal_choice = state
	set_state(modal_state)
	Engine.time_scale = upgrade_slow_time_scale

func _end_modal_choice() -> void:
	Engine.time_scale = 1.0
	var resume_state: GameState = _state_before_modal_choice
	if resume_state == GameState.UPGRADE_SELECT or resume_state == GameState.ACTIVE_SKILL_SELECT:
		resume_state = GameState.RUN_WAVE
	set_state(resume_state)
