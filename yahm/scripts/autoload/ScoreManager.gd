extends Node

@export var base_kill_score: int = 100
@export var combo_window: float = 2.0
@export var max_multiplier: int = 8

var score: int = 0
var multiplier: int = 1
var _combo_timer: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if has_node("/root/GameEvents"):
		GameEvents.enemy_killed.connect(_on_enemy_killed)
	reset_score()

func _process(delta: float) -> void:
	if _combo_timer > 0.0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			multiplier = 1
			_emit_score()

func reset_score() -> void:
	score = 0
	multiplier = 1
	_combo_timer = 0.0
	_emit_score()

func _on_enemy_killed(_enemy: Node) -> void:
	score += base_kill_score * multiplier
	_combo_timer = combo_window
	multiplier = min(multiplier + 1, max_multiplier)
	_emit_score()

func _emit_score() -> void:
	if has_node("/root/GameEvents"):
		GameEvents.score_changed.emit(score, multiplier)
