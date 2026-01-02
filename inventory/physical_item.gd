extends RigidBody3D

class_name PhysicalItem

@export var item_resource: InventoryItem
@export var mesh_instances: Array[MeshInstance3D]
@export var interact_area: Area3D
@export var use_button_hold_time: float = 0

@onready var player: Player = get_tree().current_scene.player

var holding_use_button: bool = false
var use_button_held_time: float = 0

var current_hand: Player.Hand = Player.Hand.NONE:
	set(value):
		if value == Player.Hand.RIGHT:
			position = player.right_grab_joint.position
			rotation = Vector3.ZERO
			add_collision_exception_with(player.right_hand_physics_bone)
			
		elif value == Player.Hand.LEFT:
			position = player.left_grab_joint.position
			rotation = Vector3(0, PI, 0)
			add_collision_exception_with(player.left_hand_physics_bone)
			
		else:
			remove_collision_exception_with(player.left_hand_physics_bone)
			remove_collision_exception_with(player.right_hand_physics_bone)
			
		current_hand = value

var highlight_material: BaseMaterial3D = preload("res://materials/highlight_material.tres")

func _ready() -> void:
	if (not item_resource.data.is_empty()) and item_resource.is_original:
		item_resource = item_resource.duplicate()
		item_resource.is_original = false

func _on_drop() -> void:
	pass

func _on_use() -> void:
	holding_use_button = true

func _on_reached_use_button_hold_time() -> void:
	pass

func reset_use_button_holding() -> void:
	use_button_held_time = 0
	holding_use_button = false

func _process(delta: float) -> void:
	if current_hand != Player.Hand.NONE:
		disable_outline()
		
		var other_hand: Player.Hand = Player.Hand.LEFT if current_hand == Player.Hand.RIGHT else Player.Hand.RIGHT
		var other_hand_object: Node3D = player.get_grabbed_node(player.grab_joints.get(other_hand))
		var other_hand_free: bool = other_hand_object != PhysicalItem
		
		var other_hand_in_use: bool = not other_hand_free
		if other_hand_object is PhysicalItem:
			other_hand_in_use = other_hand_object.use_button_held_time != 0
		
		var hand_grabbing: bool = (current_hand == Player.Hand.LEFT and player.left_grabbing) or (current_hand == Player.Hand.RIGHT and player.right_grabbing)
		
		if holding_use_button and (current_hand == Player.DOMINANT_HAND or not other_hand_in_use) and Input.is_action_pressed("interact") and use_button_hold_time > 0 and hand_grabbing:
			use_button_held_time += delta
			if use_button_held_time >= use_button_hold_time:
				_on_reached_use_button_hold_time()
				reset_use_button_holding()
		else:
			reset_use_button_holding()
	
	else:
		reset_use_button_holding()
		
		if player.interact_raycast.get_collider() == interact_area:
			enable_outline()
		else:
			disable_outline()
		


func enable_outline() -> void:
	for i in mesh_instances:
		i.material_overlay = highlight_material
	
func disable_outline() -> void:
	for i in mesh_instances:
		i.material_overlay = null
