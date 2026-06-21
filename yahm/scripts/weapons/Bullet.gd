extends Area2D

@export var speed: float = 1600.0
@export var lifetime: float = 0.8
@export var target_groups: Array[StringName] = [&"enemies"]

var direction: Vector2 = Vector2.RIGHT
var source: Node = null
var _life: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func setup(origin: Vector2, new_direction: Vector2, new_target_groups: Array = [], new_source: Node = null) -> void:
	global_position = origin
	direction = new_direction.normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	rotation = direction.angle()
	source = new_source
	if new_target_groups.size() > 0:
		target_groups.clear()
		for group_name in new_target_groups:
			target_groups.append(StringName(str(group_name)))

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	_life += delta
	if _life >= lifetime:
		queue_free()

func _on_body_entered(body: Node) -> void:
	_handle_hit(body)

func _on_area_entered(area: Area2D) -> void:
	_handle_hit(area)

func _handle_hit(target: Node) -> void:
	if target == source:
		return
	for group_name in target_groups:
		if target.is_in_group(group_name):
			var health := target.get_node_or_null("OneHitHealth")
			if health != null and health.has_method("kill"):
				health.call("kill", source)
			queue_free()
			return
	if target.is_in_group("world") or target is StaticBody2D or target is TileMapLayer:
		queue_free()
