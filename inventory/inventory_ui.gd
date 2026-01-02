extends GameMenu

class_name InventoryUI

@onready var displayBox: VBoxContainer = $Control/ColorRect/VBoxContainer
@onready var displaySprite: Sprite2D = $Control/ColorRect/VBoxContainer/displaySprite
@onready var displayNameLabel: Label = $Control/ColorRect/VBoxContainer/NameLabel
@onready var displayDescriptionLabel: RichTextLabel = $Control/ColorRect/VBoxContainer/RichTextLabel

@onready var mouse_display_sprite: Sprite2D = $Control/MouseDisplaySprite

@onready var normal_slots: Array[Node] = $Control/ColorRect/GridContainer.get_children()
@onready var left_hand_slot_UI: InventorySlotUI = %LeftSlotUI
@onready var right_hand_slot_UI: InventorySlotUI = %RightSlotUI

@onready var player: Player = get_tree().current_scene.player

@onready var player_inventory: Inventory = player.inventory

var hovered_slot: InventorySlot = null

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
			player.on_inventory_ui_click(hovered_slot)
		
	elif event is InputEventMouseMotion:
		mouse_pos = event.position
		
	mouse_display_sprite.texture = player.mouse_slot.item.texture if player.mouse_slot.item else null
	mouse_display_sprite.position = mouse_pos


func _ready() -> void:
	close()
	player.inventory_ui = self
	player_inventory.update.connect(update_normal_slots)
	update_all_slots()

func update_all_slots() -> void:
	update_normal_slots()
	update_hand_slots()

func update_normal_slots() -> void:
	update_slots(player_inventory, normal_slots)

func update_hand_slots() -> void:
	right_hand_slot_UI.update(player.right_hand_slot)
	left_hand_slot_UI.update(player.left_hand_slot)

func update_slots(inventory: Inventory, slots: Array[Node]) -> void:
	for i in range(min(inventory.slots.size(), slots.size())):
		slots[i].update(inventory.slots[i])


func close() -> void:
	super.close()
	hovered_slot = null
	
	if player.mouse_slot.item:
		while player.mouse_slot.amount > 0:
			player.on_drop_item_from_inv(player.mouse_slot.item)
			player.mouse_slot.amount -= 1
		update_all_slots()
		
