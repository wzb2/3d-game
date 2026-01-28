extends Node3D

@onready var player: Player
@export var inventory_ui: InventoryUI
@export var hud: Hud

func _ready() -> void:
	GameManager.game_menu_open = false
	
