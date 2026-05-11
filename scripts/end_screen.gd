extends GameMenu

class_name EndScreen

@onready var quit_button: Button = $Control/Panel/VBoxContainer/QuitButton
@onready var leave_button: Button = $Control/Panel/VBoxContainer/LeaveButton


func all_players_dead() -> bool:
	for p: Player in MultiplayerManager.players.values():
		if p.health_component.is_alive():
			return false
	return true

func _process(_delta: float) -> void:
	if multiplayer.is_server():
		if all_players_dead() and not visible:
			end_game.rpc()


@rpc("call_local")
func end_game() -> void:
	GameManager.close_all_menus.emit()
	quit_button.hide()
	leave_button.hide()
	if multiplayer.is_server():
		quit_button.show()
	else:
		leave_button.show()
	open()


func _on_quit_button_pressed() -> void:
	MultiplayerManager.close_server()


func _on_leave_button_pressed() -> void:
	MultiplayerManager.disconnect_from_server()
