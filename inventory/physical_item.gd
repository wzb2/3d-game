extends RigidBody3D

class_name PhysicalItem

@export var item_resource: InventoryItem

func _ready() -> void:
	if (not item_resource.data.is_empty()) and item_resource.is_original:
		item_resource = item_resource.duplicate()
		item_resource.is_original = false

func _on_drop() -> void:
	pass

func _on_use() -> void:
	pass
