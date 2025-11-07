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
	var old_slot_1: InventorySlot = slot_1.duplicate()
	
	slot_1.copy_from(slot_2)
	slot_2.copy_from(old_slot_1)
	
