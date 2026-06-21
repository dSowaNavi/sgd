extends Node

var paused: bool = false
var current_state: StringName = &"menu"

func start_game() -> void:
	current_state = &"playing"
	paused = false
	get_tree().paused = false

func pause_game() -> void:
	if current_state != &"playing":
		return
	paused = true
	get_tree().paused = true

func resume_game() -> void:
	paused = false
	get_tree().paused = false

func toggle_pause() -> void:
	if paused:
		resume_game()
	else:
		pause_game()
