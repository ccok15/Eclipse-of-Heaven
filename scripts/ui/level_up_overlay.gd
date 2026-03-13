extends CanvasLayer

@export var open_delay: float = 0.18
@export var open_duration: float = 1.2
@export var close_duration: float = 0.22
@export var panel_start_scale: Vector2 = Vector2(0.84, 0.84)
@export var tint_target_alpha: float = 0.42
@export var future_panel_art_texture: Texture2D

@onready var root: Control = $Root
@onready var tint: ColorRect = $Root/Tint
@onready var panel: PanelContainer = $Root/Center/Panel
@onready var art_slot: TextureRect = $Root/Center/Panel/ArtSlot
@onready var option_1: Button = $Root/Center/Panel/VBox/Options/Option1
@onready var option_2: Button = $Root/Center/Panel/VBox/Options/Option2
@onready var option_3: Button = $Root/Center/Panel/VBox/Options/Option3
var transition_tween: Tween = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_prepare_hidden_state()
	_apply_future_art()
	GameFlow.upgrade_choice_started.connect(_on_upgrade_choice_started)
	GameFlow.upgrade_choice_ended.connect(_on_upgrade_choice_ended)
	ProgressionManager.upgrade_offer_generated.connect(_on_upgrade_offer_generated)
	option_1.pressed.connect(_on_select.bind(0))
	option_2.pressed.connect(_on_select.bind(1))
	option_3.pressed.connect(_on_select.bind(2))

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				_on_select(0)
			KEY_2:
				_on_select(1)
			KEY_3:
				_on_select(2)

func _on_upgrade_choice_started() -> void:
	visible = true
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	_set_options_enabled(false)
	_play_open_transition()

func _on_upgrade_choice_ended() -> void:
	_play_close_transition()

func _on_select(option_index: int) -> void:
	GameFlow.select_upgrade_option(option_index)

func _on_upgrade_offer_generated(options: Array) -> void:
	_apply_option_label(option_1, options, 0)
	_apply_option_label(option_2, options, 1)
	_apply_option_label(option_3, options, 2)

func _prepare_hidden_state() -> void:
	root.modulate.a = 1.0
	tint.modulate.a = 0.0
	panel.modulate.a = 0.0
	panel.scale = panel_start_scale
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_options_enabled(false)

func _set_options_enabled(enabled: bool) -> void:
	option_1.disabled = not enabled
	option_2.disabled = not enabled
	option_3.disabled = not enabled

func _apply_option_label(button: Button, options: Array, option_index: int) -> void:
	if option_index >= options.size():
		button.text = "未提供"
		button.disabled = true
		return

	var option_data: Dictionary = options[option_index]
	button.text = "%d. %s\n%s\n%s" % [
		option_index + 1,
		String(option_data["title"]),
		String(option_data["description"]),
		String(option_data["stack_text"]),
	]

func _play_open_transition() -> void:
	if transition_tween != null:
		transition_tween.kill()
	transition_tween = create_tween()
	transition_tween.set_ignore_time_scale(true)
	transition_tween.tween_interval(open_delay)
	transition_tween.set_parallel(true)
	transition_tween.tween_property(tint, "modulate:a", tint_target_alpha, open_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	transition_tween.tween_property(panel, "modulate:a", 1.0, open_duration).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	transition_tween.tween_property(panel, "scale", Vector2.ONE, open_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	transition_tween.finished.connect(_on_open_transition_finished)

func _on_open_transition_finished() -> void:
	_set_options_enabled(true)

func _play_close_transition() -> void:
	if transition_tween != null:
		transition_tween.kill()
	transition_tween = create_tween()
	transition_tween.set_ignore_time_scale(true)
	transition_tween.set_parallel(true)
	transition_tween.tween_property(panel, "modulate:a", 0.0, close_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	transition_tween.tween_property(panel, "scale", panel_start_scale, close_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	transition_tween.tween_property(tint, "modulate:a", 0.0, close_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	transition_tween.finished.connect(_on_close_transition_finished)

func _on_close_transition_finished() -> void:
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_prepare_hidden_state()

func _apply_future_art() -> void:
	# Art hook: assign a texture later to replace the plain panel look without code changes.
	if future_panel_art_texture != null:
		art_slot.texture = future_panel_art_texture
		art_slot.visible = true
	else:
		art_slot.visible = false
