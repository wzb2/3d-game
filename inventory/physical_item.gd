extends Node3D

class_name PhysicalItem

@export var item_resource: InventoryItem
@export var data: Dictionary[String, Variant]

func _ready() -> void:
	if not item_resource.data.is_empty() and item_resource.is_original:
		item_resource = item_resource.duplicate()
		data = item_resource.data
	item_resource.is_original = false

func on_drop() -> void:
	pass

func on_use() -> void:
	pass
