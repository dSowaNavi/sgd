class_name OneHitHealth
extends Node

signal died(cause)

@export var invulnerable: bool = false
var dead: bool = false

func kill(cause: Node = null) -> void:
	if dead or invulnerable:
		return
	dead = true
	died.emit(cause)

func reset_health() -> void:
	dead = false
	invulnerable = false
