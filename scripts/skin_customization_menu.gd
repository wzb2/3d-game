extends GameMenu

func _ready() -> void:
	close()


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("esc"):
		close()
	
