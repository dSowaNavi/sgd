extends CharacterBody2D

@export var move_speed: float = 430.0
@export var sight_range: float = 720.0
@export var field_of_view_degrees: float = 120.0
@export var forget_player: bool = false
@export var attack_range: float = 42.0
@export var attack_cooldown: float = 0.55
@export var attack_hitbox_path: NodePath = ^"AttackHitbox"

var has_seen_player: bool = false
var target: Node2D = null
var _attack_cd: float = 0.0
var _dead: bool = false
var _facing_direction: Vector2 = Vector2.RIGHT

@onready var health: Node = get_node_or_null("OneHitHealth")
@onready var attack_hitbox: Area2D = get_node_or_null(attack_hitbox_path) as Area2D


func _ready() -> void:
	add_to_group("enemies")

	if health != null and health.has_signal("died"):
		health.died.connect(_on_health_died)


func _physics_process(delta: float) -> void:
	if _dead:
		return

	_attack_cd = max(0.0, _attack_cd - delta)
	_find_player()

	if target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if not has_seen_player:
		if _can_see_player():
			has_seen_player = true
		else:
			velocity = Vector2.ZERO
			move_and_slide()
			return

	var to_player: Vector2 = target.global_position - global_position

	if forget_player and not _can_see_player():
		has_seen_player = false
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if to_player.length() > 0.1:
		_facing_direction = to_player.normalized()
		look_at(target.global_position)

	if to_player.length() <= attack_range:
		velocity = Vector2.ZERO
		move_and_slide()
		_try_attack()
	else:
		velocity = to_player.normalized() * move_speed
		move_and_slide()


func _find_player() -> void:
	if target != null and is_instance_valid(target):
		return

	var tree := get_tree()
	if tree == null:
		return

	var players := tree.get_nodes_in_group("player")

	if players.size() > 0 and players[0] is Node2D:
		target = players[0]


func _can_see_player() -> bool:
	if target == null or not is_instance_valid(target):
		return false

	var to_player: Vector2 = target.global_position - global_position
	var distance: float = to_player.length()

	if distance > sight_range:
		return false

	if distance <= attack_range:
		return true

	var direction_to_player: Vector2 = to_player.normalized()
	var angle_to_player: float = abs(rad_to_deg(_facing_direction.angle_to(direction_to_player)))

	if angle_to_player > field_of_view_degrees * 0.5:
		return false

	var space_state := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position)
	query.exclude = [self]

	var result := space_state.intersect_ray(query)

	if result.is_empty():
		return true

	var collider: Node = result.get("collider") as Node

	if collider == null:
		return false

	return collider == target or collider.is_in_group("player")


func _try_attack() -> void:
	if _attack_cd > 0.0:
		return

	_attack_cd = attack_cooldown

	if has_node("/root/AudioManager"):
		AudioManager.play_sound(AudioManager.enemy_attack)

	if attack_hitbox != null and attack_hitbox.has_method("activate"):
		attack_hitbox.call("activate", 0.08)


func _on_health_died(_cause: Node = null) -> void:
	_dead = true
	remove_from_group("enemies")

	if has_node("/root/AudioManager"):
		AudioManager.play_sound(AudioManager.enemy_death)

	if has_node("/root/GameEvents"):
		GameEvents.enemy_killed.emit(self)

	queue_free()
