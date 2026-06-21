extends Node2D

@export var melee_hitbox_path: NodePath = ^"MeleeHitbox"
@export var muzzle_path: NodePath = ^"Muzzle"
@export var bullet_scene: PackedScene
@export var max_ammo: int = 8
@export var melee_cooldown: float = 0.18
@export var gun_cooldown: float = 0.12
@export var melee_active_time: float = 0.08
@export var bullet_speed: float = 1600.0
@export var bullet_lifetime: float = 0.8

var ammo: int = 8
var _melee_cd: float = 0.0
var _gun_cd: float = 0.0

@onready var melee_hitbox: Area2D = get_node_or_null(melee_hitbox_path) as Area2D
@onready var muzzle: Node2D = get_node_or_null(muzzle_path) as Node2D

func _ready() -> void:
	ammo = max_ammo
	_emit_ammo()

func _process(delta: float) -> void:
	_melee_cd = max(0.0, _melee_cd - delta)
	_gun_cd = max(0.0, _gun_cd - delta)

func try_melee(_direction: Vector2 = Vector2.RIGHT) -> void:
	if _melee_cd > 0.0:
		return
	_melee_cd = melee_cooldown
	if has_node("/root/AudioManager"):
		AudioManager.play_sound(AudioManager.player_melee)
	if melee_hitbox != null and melee_hitbox.has_method("activate"):
		melee_hitbox.call("activate", melee_active_time)

func attack_melee() -> void:
	try_melee(Vector2.RIGHT.rotated(global_rotation))

func melee_attack() -> void:
	try_melee(Vector2.RIGHT.rotated(global_rotation))

func try_shoot(target_or_direction = null) -> void:
	if _gun_cd > 0.0:
		return
	if ammo <= 0:
		if has_node("/root/AudioManager"):
			AudioManager.play_sound(AudioManager.empty_gun)
		return
	if bullet_scene == null:
		push_warning("WeaponController has no bullet_scene assigned.")
		return

	_gun_cd = gun_cooldown
	ammo -= 1
	_emit_ammo()

	var origin: Vector2 = global_position
	if muzzle != null:
		origin = muzzle.global_position

	var direction := Vector2.RIGHT.rotated(global_rotation)
	if target_or_direction is Vector2:
		var v: Vector2 = target_or_direction
		if v.length() > 1.5:
			direction = (v - origin).normalized()
		else:
			direction = v.normalized()

	var bullet := bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	if bullet.has_method("setup"):
		bullet.call("setup", origin, direction, [&"enemies"], get_owner())
	bullet.set("speed", bullet_speed)
	bullet.set("lifetime", bullet_lifetime)

	if has_node("/root/AudioManager"):
		AudioManager.play_sound(AudioManager.player_shoot)

func attack_shoot() -> void:
	try_shoot(Vector2.RIGHT.rotated(global_rotation))

func shoot() -> void:
	try_shoot(Vector2.RIGHT.rotated(global_rotation))

func refill_ammo() -> void:
	ammo = max_ammo
	_emit_ammo()

func _emit_ammo() -> void:
	if has_node("/root/GameEvents"):
		GameEvents.ammo_changed.emit(ammo, max_ammo)
