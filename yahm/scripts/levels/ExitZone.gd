extends Area2D

@export var main_menu_scene_path: String = "res://scenes/ui/main_menu.tscn"
@export var enemies_group_name: StringName = &"enemies"
@export var player_group_name: StringName = &"player"
@export var locked_message: String = "Purge the heretics"
@export var unlocked_message: String = "Place has been cleansed. You may leave"

var level_complete: bool = false

func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _process(_delta: float) -> void:
	var old := level_complete
	level_complete = _alive_enemy_count() <= 0
	if level_complete and not old and has_node("/root/GameEvents"):
		GameEvents.message_requested.emit(unlocked_message)

func _alive_enemy_count() -> int:
	var count := 0
	for enemy in get_tree().get_nodes_in_group(enemies_group_name):
		if enemy != null and is_instance_valid(enemy):
			count += 1
	return count

func _on_body_entered(body: Node) -> void:
	_try_exit(body)

func _on_area_entered(area: Area2D) -> void:
	_try_exit(area)

func _try_exit(node: Node) -> void:
	if not node.is_in_group(player_group_name):
		return
	if _alive_enemy_count() > 0:
		if has_node("/root/GameEvents"):
			GameEvents.message_requested.emit(locked_message)
		return
	if has_node("/root/GameState"):
		GameState.resume_game()
	get_tree().change_scene_to_file(main_menu_scene_path)
