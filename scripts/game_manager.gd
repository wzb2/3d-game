extends Node

var game_menu_open: bool = false

var mouse_eaten: bool:
	get():
		return Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	assert(self.get_class() == "Node", "GameManager class is " + self.get_class())

func _input(event: InputEvent) -> void:
	if not game_menu_open:
		if Input.is_action_just_pressed("esc"):
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif event is InputEventMouseButton:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		
