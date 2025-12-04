extends RigidBody3D

class_name PhysicalItem

@export var item_resource: InventoryItem
@export var mesh_instance: MeshInstance3D
@export var interact_area: Area3D

@onready var player: Player = get_tree().current_scene.player

var current_hand: Player.Hand = Player.Hand.NONE

var highlight_material: BaseMaterial3D = preload("res://materials/highlight_material.tres")

func _ready() -> void:
	if (not item_resource.data.is_empty()) and item_resource.is_original:
		item_resource = item_resource.duplicate()
		item_resource.is_original = false

func _on_drop() -> void:
	pass

func _on_use() -> void:
	pass


func _process(delta: float) -> void:
	if player.interact_raycast.get_collider() == interact_area:
		enable_outline()
	else:
		disable_outline()


func enable_outline() -> void:
	mesh_instance.material_overlay = highlight_material
	
func disable_outline() -> void:
	mesh_instance.material_overlay = null
