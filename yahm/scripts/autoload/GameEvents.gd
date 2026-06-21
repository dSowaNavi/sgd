extends Node

signal player_died
signal enemy_killed(enemy)
signal enemies_changed(count)
signal ammo_changed(current, maximum)
signal parry_changed(current, maximum)
signal score_changed(score, multiplier)
signal level_cleared
signal message_requested(text)
