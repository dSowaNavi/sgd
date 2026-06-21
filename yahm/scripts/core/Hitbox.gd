extends Area2D

@export var target_groups: Array[StringName] = []
@export var enabled_at_start: bool = false
@export var one_target_only: bool = true
@export var cause_path: NodePath = ^".."

var _already_hit: Array[Node] = []
var cause: Node

func _ready() -> void:
	cause = get_node_or_null(cause_path)
	monitoring = enabled_at_start
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func activate(duration: float = 0.08) -> void:
	_already_hit.clear()
	monitoring = true
	await get_tree().create_timer(duration).timeout
	monitoring = false

func _on_body_entered(body: Node) -> void:
	_try_hit(body)

func _on_area_entered(area: Area2D) -> void:
	_try_hit(area)

func _try_hit(target: Node) -> void:
	if target == null or _already_hit.has(target):
		return
	if target_groups.size() > 0:
		var ok := false
		for group_name in target_groups:
			if target.is_in_group(group_name):
				ok = true
				break
		if not ok:
			return
	_already_hit.append(target)
	var health := target.get_node_or_null("OneHitHealth")
	if health != null and health.has_method("kill"):
		health.call("kill", cause)
	if one_target_only:
		monitoring = false
