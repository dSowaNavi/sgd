extends Node

@export var restart_delay: float = 0.8

var _restarting: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	if has_node("/root/GameState"):
		GameState.start_game()

	if has_node("/root/ScoreManager"):
		ScoreManager.reset_score()

	if has_node("/root/GameEvents"):
		if not GameEvents.player_died.is_connected(_on_player_died):
			GameEvents.player_died.connect(_on_player_died)

	_update_enemy_count()


func _process(_delta: float) -> void:
	if _restarting:
		return

	if Input.is_action_just_pressed("restart"):
		_restart_now()
		return

	_update_enemy_count()


func _on_player_died() -> void:
	if _restarting:
		return

	_restarting = true

	if has_node("/root/GameEvents"):
		GameEvents.message_requested.emit("YOU DIED")

	var tree := get_tree()
	if tree == null:
		return

	await tree.create_timer(restart_delay).timeout
	_restart_now()


func _restart_now() -> void:
	if _restarting == false:
		_restarting = true

	if has_node("/root/GameState"):
		GameState.resume_game()

	var tree := get_tree()
	if tree == null:
		return

	for hud in tree.get_nodes_in_group("hud"):
		if hud != null and is_instance_valid(hud):
			if hud.has_method("shutdown"):
				hud.call("shutdown")
			else:
				hud.set_process(false)

	set_process(false)

	await tree.process_frame

	tree.reload_current_scene()


func _update_enemy_count() -> void:
	var tree := get_tree()
	if tree == null:
		return

	var count: int = 0

	for enemy in tree.get_nodes_in_group("enemies"):
		if enemy != null and is_instance_valid(enemy):
			count += 1

	if has_node("/root/GameEvents"):
		GameEvents.enemies_changed.emit(count)
