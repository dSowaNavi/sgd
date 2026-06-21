extends CanvasLayer

@export var main_menu_path: String = "res://scenes/ui/main_menu.tscn"
var panel: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel = find_child("Panel", true, false) as Control
	if panel != null:
		panel.visible = false
	var resume_button := find_child("ResumeButton", true, false) as Button
	var restart_button := find_child("RestartButton", true, false) as Button
	var menu_button := find_child("MenuButton", true, false) as Button
	if resume_button != null:
		resume_button.pressed.connect(func(): GameState.resume_game())
	if restart_button != null:
		restart_button.pressed.connect(func():
			GameState.resume_game()
			get_tree().reload_current_scene()
		)
	if menu_button != null:
		menu_button.pressed.connect(func():
			GameState.resume_game()
			get_tree().change_scene_to_file(main_menu_path)
		)

func _process(_delta: float) -> void:
	if panel != null:
		panel.visible = GameState.paused
