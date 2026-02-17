extends Node3D

class_name Level

## Server side only
var players: Dictionary[int, Player]

var local_player: Player:
	set(value):
		local_player = value
		inventory_ui.local_player = local_player
		hud.local_player = local_player

@export var inventory_ui: InventoryUI
@export var hud: Hud

func _ready() -> void:
	GameManager.game_menu_open = false
	
