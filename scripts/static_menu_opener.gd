extends HighlightyStaticbody

class_name StaticMenuOpener

@export var menu: GameMenu


@rpc("call_local")
func open_menu() -> void:
	menu.open()
