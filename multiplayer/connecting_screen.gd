extends Control

@onready var connecting_label: Label = $Panel/VBoxContainer/Label
@onready var warning_label: Label = $Panel/VBoxContainer/WarningLabel

func _ready() -> void:
	if not multiplayer.is_server():
		connecting_label.text = "Conecting to " + MultiplayerManager.latest_game_code
		await multiplayer.connected_to_server
	hide()


func _on_cancel_button_pressed() -> void:
	MultiplayerManager.disconnect_from_server()
	


func _on_message_timer_timeout() -> void:
	warning_label.show()
