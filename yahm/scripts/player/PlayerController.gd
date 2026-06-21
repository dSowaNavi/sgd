extends CharacterBody2D

@export var move_speed: float = 620.0
@export var acceleration: float = 5200.0
@export var friction: float = 6200.0
@export var aim_pivot_path: NodePath = ^"AimPivot"
@export var weapon_controller_path: NodePath = ^"AimPivot/WeaponController"
@export var max_parries: int = 3
@export var parry_duration: float = 0.35
@export var parry_push_radius: float = 85.0
@export var parry_push_distance: float = 180.0

var parries_left: int = 3
var is_parrying: bool = false
var input_enabled: bool = true
var _dead: bool = false

@onready var player_sprite: AnimatedSprite2D = get_node_or_null("PlayerSprite") as AnimatedSprite2D
@onready var aim_pivot: Node2D = get_node_or_null(aim_pivot_path) as Node2D
@onready var weapon_controller: Node = get_node_or_null(weapon_controller_path)
@onready var health: Node = get_node_or_null("OneHitHealth")
@onready var gun_sound: AudioStreamPlayer2D = get_node_or_null("GunSound") as AudioStreamPlayer2D
@onready var melee_sound: AudioStreamPlayer2D = get_node_or_null("MeleeSound") as AudioStreamPlayer2D
@onready var parry_sound: AudioStreamPlayer2D = get_node_or_null("ParrySound") as AudioStreamPlayer2D


func _ready() -> void:
	add_to_group("player")
	parries_left = max_parries
	if player_sprite != null:
		player_sprite.play("walk")
	if health != null and health.has_signal("died"):
		health.died.connect(_on_health_died)
	 
	_emit_parry()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return
	if Input.is_action_just_pressed("pause"):
		GameState.toggle_pause()
		return
	if _dead or not input_enabled:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		move_and_slide()
		return
	_update_aim()
	_update_sprite_animation()
	_update_movement(delta)
	_handle_attacks()
	

func _unhandled_input(event: InputEvent) -> void:
	if _dead:
		return
	if event.is_action_pressed("parry"):
		_try_parry()

func _update_movement(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(input_vector * move_speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()

func _update_aim() -> void:
	var direction := get_global_mouse_position() - global_position
	if direction == Vector2.ZERO:
		return
	if aim_pivot != null:
		aim_pivot.global_rotation = direction.angle()

func _handle_attacks() -> void:
	if weapon_controller == null:
		return
	if Input.is_action_just_pressed("attack_melee"):
		if melee_sound != null:
			melee_sound.play()
	if Input.is_action_just_pressed("attack_shoot"):
		if gun_sound != null:
			gun_sound.play()

	# your shooting code continues here
	# your melee attack code continues here
	var mouse_pos := get_global_mouse_position()
	var dir := (mouse_pos - global_position).normalized()
	if Input.is_action_just_pressed("attack_melee"):
		if weapon_controller.has_method("try_melee"):
			weapon_controller.call("try_melee", dir)
		elif weapon_controller.has_method("attack_melee"):
			weapon_controller.call("attack_melee")
		elif weapon_controller.has_method("melee_attack"):
			weapon_controller.call("melee_attack")
	if Input.is_action_just_pressed("attack_shoot"):
		if weapon_controller.has_method("try_shoot"):
			weapon_controller.call("try_shoot", mouse_pos)
		elif weapon_controller.has_method("attack_shoot"):
			weapon_controller.call("attack_shoot")
		elif weapon_controller.has_method("shoot"):
			weapon_controller.call("shoot")

func _try_parry() -> void:
	if parries_left <= 0 or is_parrying:
		return
	parries_left -= 1
	is_parrying = true
	if parry_sound != null:
		parry_sound.play()
	if has_node("/root/AudioManager"):
		AudioManager.play_sound(AudioManager.parry)
	if health != null:
		health.set("invulnerable", true)
	modulate = Color.CYAN
	_push_nearby_enemies()
	_emit_parry()
	await get_tree().create_timer(parry_duration).timeout
	is_parrying = false
	if health != null:
		health.set("invulnerable", false)
	modulate = Color.WHITE

func _push_nearby_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var enemy_2d := enemy as Node2D
		var distance := global_position.distance_to(enemy_2d.global_position)
		if distance > parry_push_radius:
			continue
		var push_direction := (enemy_2d.global_position - global_position).normalized()
		if push_direction == Vector2.ZERO:
			push_direction = Vector2.RIGHT
		enemy_2d.global_position += push_direction * parry_push_distance

func refill_ammo() -> void:
	if weapon_controller != null and weapon_controller.has_method("refill_ammo"):
		weapon_controller.call("refill_ammo")

func _on_health_died(_cause: Node = null) -> void:
	_dead = true
	input_enabled = false
	if has_node("/root/AudioManager"):
		AudioManager.play_sound(AudioManager.player_death)
	if has_node("/root/GameEvents"):
		GameEvents.player_died.emit()

func _emit_parry() -> void:
	if has_node("/root/GameEvents"):
		GameEvents.parry_changed.emit(parries_left, max_parries)

func _update_sprite_animation() -> void:
	if player_sprite == null:
		return

	var aim_direction: Vector2 = get_global_mouse_position() - global_position
	var move_direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var is_moving: bool = move_direction.length() > 0.1

	if aim_direction == Vector2.ZERO:
		aim_direction = Vector2.RIGHT

	var angle: float = rad_to_deg(aim_direction.angle())

	var animation_name: String = ""
	var flip_left: bool = false

	# Right
	if angle >= -45.0 and angle <= 45.0:
		animation_name = "walk_right" if is_moving else "idle_right"
		flip_left = false

	# Down
	elif angle > 45.0 and angle < 135.0:
		animation_name = "walk_down" if is_moving else "idle_down"
		flip_left = false

	# Up
	elif angle < -45.0 and angle > -135.0:
		animation_name = "walk_up" if is_moving else "idle_up"
		flip_left = false

	# Left
	else:
		animation_name = "walk_right" if is_moving else "idle_right"
		flip_left = true

	player_sprite.flip_h = flip_left

	if player_sprite.animation != animation_name:
		player_sprite.play(animation_name)
