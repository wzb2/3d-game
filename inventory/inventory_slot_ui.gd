extends Panel

class_name InventorySlotUI

@onready var sprite: Sprite2D = $Sprite2D
@onready var amount_label: Label = $Label
@onready var ui_parent: InventoryUI = get_parent().get_parent().get_parent().get_parent()

var current_item: InventoryItem
var current_slot: InventorySlot

func update(slot: InventorySlot) -> void:
	current_slot = slot
	if slot.item:
		current_item = slot.item
		sprite.texture = slot.item.texture
		if slot.amount > 1:
			amount_label.text = str(slot.amount)
			amount_label.show()
		else:
			amount_label.hide()
		sprite.show()
	else:
		sprite.hide()
		amount_label.hide()
		current_item = null


func _on_mouse_entered() -> void:
	ui_parent.hovered_slot = current_slot
	#if current_item:
		#ui_parent.displaySprite.frame = current_item.texture_index
		#ui_parent.displayNameLabel.text = current_item.name
		#ui_parent.displayDescriptionLabel.text = current_item.description
		#ui_parent.displayBox.show()
	#else:
		#ui_parent.displayBox.hide()


func _on_mouse_exited() -> void:
	ui_parent.hovered_slot = null
	#ui_parent.displayBox.hide()
