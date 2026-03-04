extends Node

@export var settlement_seconds: float = 1.2
@export var elite_enemy_scene: PackedScene

@onready var settlement_timer: Timer = $SettlementTimer

var arena_ref: Node = null
var wave_director_ref: Node = null

func _ready() -> void:
	arena_ref = get_parent()
	wave_director_ref = get_node_or_null("../WaveDirector")
	if wave_director_ref != null and wave_director_ref.has_signal("elite_requested"):
		wave_director_ref.elite_requested.connect(_on_elite_requested)
	settlement_timer.timeout.connect(_on_settlement_timeout)

func _process(_delta: float) -> void:
	if GameFlow.state != GameFlow.GameState.RUN_ELITE:
		return
	if arena_ref == null:
		return
	if arena_ref.has_method("get_enemy_count") and int(arena_ref.get_enemy_count()) == 0:
		_start_settlement()

func _on_elite_requested(_cycle_index: int) -> void:
	if GameFlow.state == GameFlow.GameState.PLAYER_DEAD:
		return
	if GameFlow.state == GameFlow.GameState.RUN_ELITE:
		return
	GameFlow.set_state(GameFlow.GameState.RUN_ELITE)
	if arena_ref != null and arena_ref.has_method("enter_elite_wave"):
		arena_ref.enter_elite_wave(elite_enemy_scene)

func _start_settlement() -> void:
	if GameFlow.state != GameFlow.GameState.RUN_ELITE:
		return
	GameFlow.set_state(GameFlow.GameState.CYCLE_SETTLEMENT)
	settlement_timer.start(settlement_seconds)

func _on_settlement_timeout() -> void:
	if arena_ref != null and arena_ref.has_method("exit_elite_wave"):
		arena_ref.exit_elite_wave()
	if wave_director_ref != null and wave_director_ref.has_method("unlock_after_elite"):
		wave_director_ref.unlock_after_elite()
	if GameFlow.state != GameFlow.GameState.PLAYER_DEAD:
		GameFlow.set_state(GameFlow.GameState.RUN_WAVE)
