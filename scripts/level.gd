extends Node3D

var player: Player:
	set(value):
		player = value
		inventory_ui.player = player
		hud.player = player

@export var inventory_ui: InventoryUI
@export var hud: Hud

func _ready() -> void:
	GameManager.game_menu_open = false
	
