extends GameMenu

class_name InventoryUI

@onready var displayBox: VBoxContainer = $Control/ColorRect/VBoxContainer
@onready var displaySprite: Sprite2D = $Control/ColorRect/VBoxContainer/displaySprite
@onready var displayNameLabel: Label = $Control/ColorRect/VBoxContainer/NameLabel
@onready var displayDescriptionLabel: RichTextLabel = $Control/ColorRect/VBoxContainer/RichTextLabel

@onready var mouse_display_sprite: Sprite2D = $Control/MouseDisplaySprite

@onready var normal_slots: Array[Node] = $Control/ColorRect/GridContainer.get_children()
@onready var left_hand_slot_UI: InventorySlotUI = %LeftSlotUI
@onready var right_hand_slot_UI: InventorySlotUI = %RoghtSlotUI

@onready var player: Player = get_parent()

@onready var player_inventory: Inventory = player.inventory

var left_hand_slot: InventorySlot = InventorySlot.new()
var right_hand_slot: InventorySlot = InventorySlot.new()

var hovered_slot: InventorySlot = null
var mouse_slot: InventorySlot = InventorySlot.new()

var mouse_pos: Vector2


func parse_description_text(item: InventoryItem) -> String:
	var text: String = item.description
	var new_text_array = text.split("$")
	var new_text: String = ""
	
	for i in range(len(new_text_array)):
		if i % 2 == 0:
			new_text += new_text_array[i]
		else:
			new_text += str(item.data.get(new_text_array[i]))
	
	return new_text


func _process(delta: float) -> void:
	if hovered_slot:
		if hovered_slot.item:
			displaySprite.texture = hovered_slot.item.texture
			displayNameLabel.text = hovered_slot.item.name
			displayDescriptionLabel.text = parse_description_text(hovered_slot.item)
			displayBox.show()
			return
	displayBox.hide()


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("esc"):
		close()
		
	elif Input.is_action_just_pressed("inventory"):
		if visible:
			close()
		else:
			open()
	
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if hovered_slot:
				
				if hovered_slot == left_hand_slot:
					swap_hand_and_mouse(hovered_slot, player.left_grab_joint)
					
				elif hovered_slot == right_hand_slot:
					swap_hand_and_mouse(hovered_slot, player.right_grab_joint)
					
				else:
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
						
			else:
				if mouse_slot.item:
					player.on_drop_item_from_inv(mouse_slot.item)
					mouse_slot.amount -= 1
					
			update_all_slots()
	
	elif event is InputEventMouseMotion:
		mouse_pos = event.position
		
	mouse_display_sprite.texture = mouse_slot.item.texture if mouse_slot.item else null
	mouse_display_sprite.position = mouse_pos


func swap_hand_and_mouse(hand_slot: InventorySlot, hand: Joint3D):
	if mouse_slot.amount <= 1:
		if hand_slot.item:
			player.on_move_item_from_hand_to_inv(hand)
		if mouse_slot.item:
			player.on_move_item_from_inv_to_hand(mouse_slot.item, hand)
		InventorySlot.swap(hand_slot, mouse_slot)
		
	elif not hand_slot.item:
		player.on_move_item_from_inv_to_hand(mouse_slot.item, hand)
		
		hand_slot.item = mouse_slot.item
		hand_slot.amount = 1
		
		mouse_slot.amount -= 1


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


func close() -> void:
	super.close()
	hovered_slot = null
	
	if mouse_slot.item:
		while mouse_slot.amount > 0:
			player.on_drop_item_from_inv(mouse_slot.item)
			mouse_slot.amount -= 1
		update_all_slots()
		
