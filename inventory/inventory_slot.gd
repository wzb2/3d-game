extends Resource

class_name InventorySlot

@export var item: InventoryItem
@export var amount: int:
	set(value):
		if value <= 0:
			item = null
			amount = 0
		else:
			amount = value

func copy_from(other: InventorySlot) -> void:
	item = other.item
	amount = other.amount

static func swap(slot_1: InventorySlot, slot_2: InventorySlot) -> void:
	var new_slot_1: InventorySlot = slot_2.duplicate()
	var new_slot_2: InventorySlot = slot_1.duplicate()
	
	slot_1 = new_slot_1
	slot_2 = new_slot_2
	
