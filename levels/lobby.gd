extends Node3D

class_name Lobby

signal start_game

@onready var start_area: Area3D = $StartArea

const READY_TIME_TO_START: float = 2.0
var current_ready_time: float = 0

func _process(delta: float) -> void:
	if multiplayer.is_server():
		if all_players_ready():
			current_ready_time += delta
		else:
			current_ready_time = 0
	
	if current_ready_time > READY_TIME_TO_START:
		start_game.emit()
		#queue_free()
	


func all_players_ready() -> bool:
	for p: Player in MultiplayerManager.players.values():
		if not start_area.get_overlapping_bodies().has(p.root_bone):
			return false
	return true
