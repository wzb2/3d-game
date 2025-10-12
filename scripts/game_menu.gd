extends CanvasLayer

class_name GameMenu

func open() -> void:
	if not (GameManager.game_menu_open or visible):
		GameManager.game_menu_open = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		show()

func close() -> void:
	if visible:
		hide()
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		GameManager.game_menu_open = false
