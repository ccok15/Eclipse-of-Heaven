extends Node

signal elite_requested(cycle_index: int)

@export var elite_interval_seconds: float = 300.0

var next_elite_time: float = 300.0
var cycle_index: int = 1
var request_locked: bool = false

func _ready() -> void:
	GameFlow.run_reset.connect(_on_run_reset)
	reset_director()

func _process(_delta: float) -> void:
	if GameFlow.state != GameFlow.GameState.RUN_WAVE:
		return
	if request_locked:
		return
	if GameFlow.elapsed_seconds >= next_elite_time:
		request_locked = true
		elite_requested.emit(cycle_index)
		cycle_index += 1
		next_elite_time += elite_interval_seconds

func unlock_after_elite() -> void:
	request_locked = false

func reset_director() -> void:
	next_elite_time = elite_interval_seconds
	cycle_index = 1
	request_locked = false

func _on_run_reset() -> void:
	reset_director()
