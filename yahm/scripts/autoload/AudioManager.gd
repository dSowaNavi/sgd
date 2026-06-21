extends Node

@export var player_shoot: AudioStream
@export var player_melee: AudioStream
@export var enemy_attack: AudioStream
@export var parry: AudioStream
@export var enemy_death: AudioStream
@export var player_death: AudioStream
@export var empty_gun: AudioStream
@export var ui_click: AudioStream
@export var max_simultaneous_sounds: int = 16

var _players: Array[AudioStreamPlayer] = []

func play_sound(stream: AudioStream) -> void:
	if stream == null:
		return
	if _players.size() >= max_simultaneous_sounds:
		var oldest: AudioStreamPlayer = _players.pop_front() as AudioStreamPlayer
		if is_instance_valid(oldest):
			oldest.queue_free()
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	_players.append(p)
	p.finished.connect(func():
		_players.erase(p)
		p.queue_free()
	)
	p.play()
