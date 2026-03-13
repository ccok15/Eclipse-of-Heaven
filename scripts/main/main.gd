extends Node2D

@onready var arena: Node = $Arena

func _ready() -> void:
	GameFlow.reset_run()
	if arena.has_method("start_run"):
		arena.start_run()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_R:
			if arena.has_method("restart_run"):
				arena.restart_run()
		elif event.keycode == KEY_L:
			ProgressionManager.begin_debug_upgrade_choice()
		elif event.keycode == KEY_K:
			ActiveSkillManager.begin_debug_reward_choice()
