extends GameMenu

class_name InventoryUI

@onready var displayBox: VBoxContainer = $Control/ColorRect/VBoxContainer
@onready var displaySprite: Sprite2D = $Control/ColorRect/VBoxContainer/displaySprite
@onready var displayNameLabel: Label = $Control/ColorRect/VBoxContainer/NameLabel
@onready var displayDescriptionLabel: RichTextLabel = $Control/ColorRect/VBoxContainer/RichTextLabel

@onready var normal_slots: Array[Node] = $Control/ColorRect/GridContainer.get_children()
@onready var left_hand_slot_UI: InventorySlotUI = %LeftSlotUI
@onready var right_hand_slot_UI: InventorySlotUI = %RoghtSlotUI

@onready var player_inventory: Inventory = get_parent().inventory

var left_hand_slot: InventorySlot = InventorySlot.new()
var right_hand_slot: InventorySlot = InventorySlot.new()

var hovered_slot: InventorySlot = null
var mouse_slot: InventorySlot = InventorySlot.new()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("esc"):
		close()
		
	elif Input.is_action_just_pressed("inventory"):
		if visible:
			close()
		else:
			open()
	
	if hovered_slot:
		if hovered_slot.item:
			displaySprite.frame = hovered_slot.current_item.texture_index
			displayNameLabel.text = hovered_slot.current_item.name
			displayDescriptionLabel.text = hovered_slot.current_item.description
			displayBox.show()
		else:
			displayBox.hide()
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if hovered_slot:
				if (hovered_slot.item and mouse_slot.item) and hovered_slot.item == mouse_slot.item:
					var remaining_room: int = hovered_slot.item.stack_size - hovered_slot.amount
					if mouse_slot.amount > remaining_room:
						hovered_slot.amount += remaining_room
						mouse_slot.amount = mouse_slot.amount - remaining_room
					else:
						hovered_slot.amount += mouse_slot.amount
						mouse_slot.amount = 0
				else:
					InventorySlot.swap(hovered_slot, mouse_slot)
					
				update_all_slots()

func _ready() -> void:
	close()
	player_inventory.update.connect(update_normal_slots)
	update_all_slots()

func update_all_slots() -> void:
	update_normal_slots()
	update_hand_slots()

func update_normal_slots() -> void:
	update_slots(player_inventory, normal_slots)

func update_hand_slots() -> void:
	right_hand_slot_UI.update(right_hand_slot)
	left_hand_slot_UI.update(left_hand_slot)

func update_slots(inventory: Inventory, slots: Array[Node]) -> void:
	for i in range(min(inventory.slots.size(), slots.size())):
		slots[i].update(inventory.slots[i])
