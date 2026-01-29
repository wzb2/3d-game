extends CanvasLayer

class_name GameMenu

func open() -> void:
	if not (GameManager.game_menu_open or visible):
		GameManager.game_menu_open = true
		show()

func close() -> void:
	if visible:
		hide()
		GameManager.game_menu_open = false
