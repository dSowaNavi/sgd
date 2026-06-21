extends CanvasLayer

var ammo_label: Label
var enemies_label: Label
var parry_label: Label
var score_label: Label
var multiplier_label: Label
var message_label: Label


func _ready() -> void:
	ammo_label = find_child("AmmoLabel", true, false) as Label
	enemies_label = find_child("EnemiesLabel", true, false) as Label
	parry_label = find_child("ParryLabel", true, false) as Label
	score_label = find_child("ScoreLabel", true, false) as Label
	multiplier_label = find_child("MultiplierLabel", true, false) as Label
	message_label = find_child("MessageLabel", true, false) as Label

	if message_label != null:
		message_label.text = ""

	if has_node("/root/GameEvents"):
		GameEvents.ammo_changed.connect(_on_ammo_changed)
		GameEvents.enemies_changed.connect(_on_enemies_changed)
		GameEvents.parry_changed.connect(_on_parry_changed)
		GameEvents.score_changed.connect(_on_score_changed)
		GameEvents.message_requested.connect(show_message)

	_update_all()


func _process(_delta: float) -> void:
	_update_all()


func _update_all() -> void:
	var tree := get_tree()
	if tree == null:
		return

	var player := _get_player()
	var weapon := _get_weapon(player)

	if weapon != null:
		var ammo_value = weapon.get("ammo")
		var max_ammo_value = weapon.get("max_ammo")
		_on_ammo_changed(
			int(ammo_value) if ammo_value != null else 0,
			int(max_ammo_value) if max_ammo_value != null else 0
		)

	if player != null:
		var parry_value = player.get("parries_left")
		var max_parry_value = player.get("max_parries")
		_on_parry_changed(
			int(parry_value) if parry_value != null else 0,
			int(max_parry_value) if max_parry_value != null else 0
		)

	_on_enemies_changed(tree.get_nodes_in_group("enemies").size())

	if has_node("/root/ScoreManager"):
		_on_score_changed(ScoreManager.score, ScoreManager.multiplier)


func _get_player() -> Node:
	var tree := get_tree()
	if tree == null:
		return null

	var players := tree.get_nodes_in_group("player")
	return players[0] if players.size() > 0 else null


func _get_weapon(player: Node) -> Node:
	if player == null:
		return null

	var weapon := player.get_node_or_null("AimPivot/WeaponController")
	if weapon == null:
		weapon = player.get_node_or_null("aim/weapon controller")

	return weapon


func _on_ammo_changed(current: int, maximum: int) -> void:
	if ammo_label != null:
		ammo_label.text = "Ammo: %d/%d" % [current, maximum]


func _on_enemies_changed(count: int) -> void:
	if enemies_label != null:
		enemies_label.text = "Enemies: %d" % count


func _on_parry_changed(current: int, maximum: int) -> void:
	if parry_label != null:
		parry_label.text = "Parries: %d/%d" % [current, maximum]


func _on_score_changed(score: int, multiplier: int) -> void:
	if score_label != null:
		score_label.text = "Score: %d" % score

	if multiplier_label != null:
		multiplier_label.text = "Multiplier: x%d" % multiplier


func show_message(text: String) -> void:
	if message_label == null:
		return

	message_label.text = text

	var tree := get_tree()
	if tree == null:
		return

	await tree.create_timer(1.5).timeout

	if message_label != null and message_label.text == text:
		message_label.text = ""
