extends Control

@export var first_level_path: String = "res://scenes/levels/level_1.tscn"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var start_button := find_child("StartButton", true, false) as Button
	var options_button := find_child("OptionsButton", true, false) as Button
	var quit_button := find_child("QuitButton", true, false) as Button
	var options_panel := find_child("OptionsPanel", true, false) as Control
	if options_panel != null:
		options_panel.visible = false
	if start_button != null:
		start_button.pressed.connect(_on_start_pressed)
	if options_button != null:
		options_button.pressed.connect(func():
			if options_panel != null:
				options_panel.visible = not options_panel.visible
		)
	if quit_button != null:
		quit_button.pressed.connect(func(): get_tree().quit())
	if has_node("/root/GameState"):
		GameState.resume_game()
		GameState.current_state = &"menu"

func _on_start_pressed() -> void:
	if has_node("/root/GameState"):
		GameState.start_game()
	get_tree().change_scene_to_file(first_level_path)
