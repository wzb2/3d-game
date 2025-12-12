extends Node3D

class_name Player

const MOVEMENT_SPEED: float = 14
const DAMPING: Vector3 = Vector3(0.94, 1, 0.94)
const MOUSE_SENSITIVITY: float = 0.00003
const JUMP_VELOCITY: Vector3 = Vector3(0, 2, 0)

const JUMP_VELOCITY_MULTIPLIER: Vector3 = Vector3(10, 0, 10)

const WALK_ANIMATION_THRESHOLD_VEL: float = 0.1
const METERS_PER_STEP: float = 0.5
const STEPS_PER_SECOND: float = 2.0/1.9583

const CAMERA_DEFAULT_ROTATION: Vector3 = Vector3(-PI*0.5, 0, 0)
const CAMERA_MAX_ROTATION_OFFSET: float = deg_to_rad(8)

const ARM_VERTICAL_ROTATION_OFFSET: float = deg_to_rad(20)
const DEFAULT_LEFT_ARM_GRAB_ANGLE: Quaternion = Quaternion(-1, -0.033, -0.09, 0.995)
const DEFAULT_RIGHT_ARM_GRAB_ANGLE: Quaternion = Quaternion(-1, 0.033, 0.09, 0.995)

const CAMERA_ORIGIN_SMOOTHING_WEIGHT: float = 0.3
const CAMERA_ROTATION_SMOOTHING_WEIGHT: float = 0.15

const MAX_MOUSE_MOVEMENT_FOR_BIG_ROTATION: float = 0.08

const EYE_RESET_RATE: float = 0.05

## sine of min normal angle from ground
const ON_GROUND_NORMAL_Y_THRESHOLD: float = 0.5

const MOVING_FAST_THRESHOLD: float = 4.5

const SAFE_ITEM_DROP_LENGTH_PERCENTAGE: float = 0.3

const ANGULAR_STIFFNESS_SMOOTHING_WEIGHT: float = 0.0015
const MOVING_FAST_STIFFNESS_VELOCITY_MULTIPLIER: float = -10000

const DROP_ITEMS_SHOCK_PERCENTAGE_THRESHOLD: float = 0.07
const WEAK_RED_PERCENTAGE: float = 0.15

enum Hand {NONE, RIGHT, LEFT}

const DOMINANT_HAND: Hand = Hand.RIGHT
var non_dominant_hand: Hand:
	get():
		if DOMINANT_HAND == Hand.RIGHT:
			return Hand.LEFT
		else:
			return Hand.RIGHT

@onready var camera: Camera3D = %Camera3D
@onready var camera_anchor: Node3D = %CameraAnchor
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var animated_skeleton: Skeleton3D = %AnimatedGuy/Armature/Skeleton3D
@onready var physics_skeleton: Skeleton3D = %PhysicsGuy/Armature/Skeleton3D
@onready var physics_skeleton_simulator: PhysicalBoneSimulator3D = %PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D

@onready var left_shapecast: ShapeCast3D = %"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/PhysicalBone Lower Leg_L/ShapeCast3D"
@onready var right_shapecast: ShapeCast3D = %"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/PhysicalBone Lower Leg_R/ShapeCast3D"

# NOTE: grabby stuff names are correct
@onready var left_grab_joint: Joint3D = %LeftGrabJoint
@onready var right_grab_joint: Joint3D = %RightGrabJoint

@onready var grab_joints: Dictionary[Hand, Joint3D] = {
	Hand.LEFT: left_grab_joint,
	Hand.RIGHT: right_grab_joint
}

# NOTE: left and right are swapped for all bone names

@onready var head_bone_index: int = animated_skeleton.find_bone("Head_2")
@onready var chest_bone_index: int = animated_skeleton.find_bone("Chest")

@onready var left_eye_bone_index: int = physics_skeleton.find_bone("Eye.R")
@onready var right_eye_bone_index: int = physics_skeleton.find_bone("Eye.L")

@onready var left_upper_arm_bone_index: int = animated_skeleton.find_bone("Upper Arm.R")
@onready var right_upper_arm_bone_index: int = animated_skeleton.find_bone("Upper Arm.L")

@onready var hip_bone_index: int = animated_skeleton.find_bone("Hip")

@onready var physics_bones: Array[Node] = physics_skeleton_simulator.get_children().filter(func(c): return c is PhysicalBone3D)
@onready var movement_bones: Array[PhysicalBone3D] = [
	%"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Hip",
	%"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Back",
	%"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Chest",
	%"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Shoulder_L",
	%"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Shoulder_R",
	%"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Upper Leg_L",
	%"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Upper Leg_R"
]
@onready var hip_physics_bone: PhysicalBone3D = %"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Hip"

@onready var left_hand_physics_bone: PhysicalBone3D = %"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/PhysicalBone Forearm_R"
@onready var right_hand_physics_bone: PhysicalBone3D = %"PhysicsGuy/Armature/Skeleton3D/PhysicalBoneSimulator3D/PhysicalBone Forearm_L"


@onready var inventory_ui: InventoryUI = $InventoryUI

@export var inventory: Inventory

@onready var interact_raycast: RayCast3D = %InteractRayCast

@export var default_angular_spring_stiffness: float = 4000
@export var angular_spring_damping: float = 80
@export var max_angular_force: float = 10000

var angular_spring_stiffness_setpoint: float = default_angular_spring_stiffness
var current_angular_spring_stiffness: float = default_angular_spring_stiffness

@onready var left_eye_default_rotation: Vector3 = physics_skeleton.get_bone_pose_rotation(left_eye_bone_index).get_euler()
@onready var right_eye_default_rotation: Vector3 = physics_skeleton.get_bone_pose_rotation(right_eye_bone_index).get_euler()

@onready var left_hand_item: InventoryItem:
	get():
		return inventory_ui.left_hand_slot.item

@onready var right_hand_item: InventoryItem:
	get():
		return inventory_ui.right_hand_slot.item


@onready var health_component: HealthComponent = $HealthComponent
@onready var hud: Hud = $HUD

var _delta: float = ProjectSettings.get_setting("physics/common/physics_ticks_per_second")

var walking: bool = false
var is_on_floor: bool = false
var moving_fast: bool = false

# NOTE: L and R bone names are swapped
var left_grabbing: bool = false
var right_grabbing: bool = false

var head_rotation: Vector3 = Vector3.ZERO
var camera_rotation_offset: Vector3 = Vector3.ZERO

var movement_input_vector: Vector3 = Vector3.ZERO

var mouse_movement: Vector2 = Vector2.ZERO

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	physics_skeleton_simulator.physical_bones_start_simulation()
	physics_skeleton.connect("skeleton_updated", _on_physics_skeleton_3d_skeleton_updated)
	


func apply_health_effects() -> void:
	var shock_percentage: float = health_component.get_shock_percentage()
	hud.red.color.a = shock_percentage + health_component.get_weakness_percentage() * WEAK_RED_PERCENTAGE
	if shock_percentage > DROP_ITEMS_SHOCK_PERCENTAGE_THRESHOLD or health_component.hp <= 0:
		right_grabbing = false
		left_grabbing = false
		drop_hand(Hand.RIGHT)
		drop_hand(Hand.LEFT)
		inventory_ui.update_hand_slots()
	



func add_movement_bone_velocity(velocity: Vector3) -> void:
	for b in movement_bones:
		b.linear_velocity += velocity

func multiply_movement_bone_velocity(velocity: Vector3) -> void:
	for b in movement_bones:
		b.linear_velocity *= velocity

func is_own_bone(node: Node3D) -> bool:
	return node.get_parent().get_parent() == physics_skeleton

func get_grabbed_node(joint: Joint3D) -> Node3D:
	var joint_node: Node3D = null
	if not joint.node_b.is_empty():
		joint_node = get_node(joint.node_b)
	return joint_node

func shapecast_is_on_floor(shapecast: ShapeCast3D) -> bool:
	if shapecast.is_colliding():
		for i in shapecast.get_collision_count():
			if (shapecast.get_collision_normal(i).y > ON_GROUND_NORMAL_Y_THRESHOLD and 
			shapecast.get_collider(i) != get_grabbed_node(right_grab_joint) and 
			shapecast.get_collider(i) != get_grabbed_node(left_grab_joint) and 
			not is_own_bone(shapecast.get_collider(i))):
				return true
	return false

func _physics_process(delta: float) -> void:
	_delta = delta
	apply_health_effects()
	update_animated_skeleton()
	update_camrea_pos()
	movement()

func movement() -> void:
	# check if is on floor
	is_on_floor = false
	
	is_on_floor = shapecast_is_on_floor(left_shapecast)
	if not is_on_floor: 
		is_on_floor = shapecast_is_on_floor(right_shapecast)
	
	var strength_multiplier: float = (1.0 - min(health_component.get_weakness_percentage(), 1))
	var shock_multiplier: float = (1.0 - min(health_component.get_shock_percentage(), 1))
	
	if not GameManager.game_menu_open:
		movement_input_vector = Vector3(Input.get_axis("left", "right"), 0, Input.get_axis("forward", "back"))
		var movement_vector: Vector3 = movement_input_vector.rotated(Vector3.UP, animated_skeleton.rotation.y + head_rotation.y)
		var acceleration: Vector3 = movement_vector * MOVEMENT_SPEED * strength_multiplier * shock_multiplier * _delta if is_on_floor else Vector3.ZERO
		
		if Input.is_action_pressed("jump") and is_on_floor:
			acceleration *= JUMP_VELOCITY_MULTIPLIER
			acceleration += JUMP_VELOCITY * strength_multiplier * shock_multiplier
		
		add_movement_bone_velocity(acceleration)
	multiply_movement_bone_velocity(DAMPING)
	
	moving_fast = abs(hip_physics_bone.linear_velocity.length()) > MOVING_FAST_THRESHOLD
	
	angular_spring_stiffness_setpoint = ((MOVING_FAST_STIFFNESS_VELOCITY_MULTIPLIER * hip_physics_bone.linear_velocity.length()) if moving_fast else default_angular_spring_stiffness) * strength_multiplier
	current_angular_spring_stiffness = max(lerp(current_angular_spring_stiffness, angular_spring_stiffness_setpoint, ANGULAR_STIFFNESS_SMOOTHING_WEIGHT), 0) * shock_multiplier



func update_animated_skeleton() -> void:
	var horizontal_velocity = Vector2(hip_physics_bone.linear_velocity.x, hip_physics_bone.linear_velocity.z)
	walking = horizontal_velocity.length() > WALK_ANIMATION_THRESHOLD_VEL and movement_input_vector
	
	var rotation_offset: float = Vector2(movement_input_vector.x, movement_input_vector.z).rotated(PI * 0.5).angle()
	
	const ROTATION_FUDGE: float = 0.2
	
	## to prevent flipping the wrong way
	const OFFSET_MULTIPLIER: float = 0.85
	
	if rotation_offset > PI*0.5 + ROTATION_FUDGE:
		rotation_offset -= PI
	elif rotation_offset < -PI*0.5 - ROTATION_FUDGE:
		rotation_offset += PI
	
	rotation_offset *= OFFSET_MULTIPLIER
	
	if walking:
		animation_tree.set("parameters/TimeScale/scale", horizontal_velocity.length() * STEPS_PER_SECOND / METERS_PER_STEP)
		
		head_rotation += camera_rotation_offset * EYE_RESET_RATE
		camera_rotation_offset -= camera_rotation_offset * EYE_RESET_RATE
		
		animated_skeleton.rotation.y += head_rotation.y - rotation_offset
		head_rotation.y = rotation_offset
	else:
		animation_tree.set("parameters/TimeScale/scale", 1)
	
	if GameManager.mouse_eaten:
		mouse_movement = -Input.get_last_mouse_velocity() * MOUSE_SENSITIVITY
		camera_rotation_offset.y += clamp(mouse_movement.x, -MAX_MOUSE_MOVEMENT_FOR_BIG_ROTATION, MAX_MOUSE_MOVEMENT_FOR_BIG_ROTATION) if abs(head_rotation.y) > deg_to_rad(90) else mouse_movement.x
		camera_rotation_offset.x += clamp(mouse_movement.y, -MAX_MOUSE_MOVEMENT_FOR_BIG_ROTATION, MAX_MOUSE_MOVEMENT_FOR_BIG_ROTATION) if abs(head_rotation.y) > deg_to_rad(90) else mouse_movement.y
	
	var clamped_camera_rotation_offset = camera_rotation_offset if camera_rotation_offset.length() < CAMERA_MAX_ROTATION_OFFSET else camera_rotation_offset.normalized() * CAMERA_MAX_ROTATION_OFFSET
	
	if clamped_camera_rotation_offset != camera_rotation_offset:
		head_rotation += camera_rotation_offset - clamped_camera_rotation_offset
		
		camera_rotation_offset = clamped_camera_rotation_offset
		
	
	camera_anchor.rotation = CAMERA_DEFAULT_ROTATION + camera_rotation_offset
	
	var clamped_head_rotation_y: float = clamp(head_rotation.y, deg_to_rad(-90), deg_to_rad(90))
	
	head_rotation.x = clamp(head_rotation.x, deg_to_rad(-90), deg_to_rad(90))
	
	if head_rotation.y != clamped_head_rotation_y:
		animated_skeleton.rotate(Vector3.UP, head_rotation.y - clamped_head_rotation_y)
		
		head_rotation.y = clamped_head_rotation_y
	
	animated_skeleton.set_bone_pose_rotation(head_bone_index, Quaternion.from_euler(head_rotation))
	
	
	physics_skeleton.set_bone_pose_rotation(left_eye_bone_index, Quaternion.from_euler(left_eye_default_rotation + camera_rotation_offset))
	physics_skeleton.set_bone_pose_rotation(right_eye_bone_index, Quaternion.from_euler(right_eye_default_rotation + camera_rotation_offset))
	
	
	var arm_offset: Vector3
	arm_offset.x = camera_rotation_offset.y + head_rotation.y
	arm_offset.y = 0
	arm_offset.z = -(camera_rotation_offset.x + head_rotation.x + ARM_VERTICAL_ROTATION_OFFSET)
	animated_skeleton.set_bone_pose_rotation(left_upper_arm_bone_index, DEFAULT_LEFT_ARM_GRAB_ANGLE * Quaternion.from_euler(arm_offset))
	animated_skeleton.set_bone_pose_rotation(right_upper_arm_bone_index, DEFAULT_RIGHT_ARM_GRAB_ANGLE * Quaternion.from_euler(-arm_offset))
	

func update_camrea_pos() -> void:
	camera.global_transform.origin = camera.global_transform.origin.lerp(camera_anchor.global_transform.origin, 1.0 if moving_fast else CAMERA_ORIGIN_SMOOTHING_WEIGHT)
	camera.global_transform.basis = camera.global_transform.basis.slerp(camera_anchor.global_transform.basis, CAMERA_ROTATION_SMOOTHING_WEIGHT)
	

func _input(event: InputEvent) -> void:
	if GameManager.game_menu_open:
		left_grabbing = false
		if not left_hand_item:
			release(left_grab_joint)
		right_grabbing = false
		if not right_hand_item:
			release(right_grab_joint)
	else:
		if health_component.hp > 0:
			if event is InputEventMouseButton:
				if event.button_index == MOUSE_BUTTON_LEFT:
					if event.pressed:
						left_grabbing = true
					else:
						left_grabbing = false
						if not left_hand_item:
							release(left_grab_joint)
				if event.button_index == MOUSE_BUTTON_RIGHT:
					if event.pressed:
						right_grabbing = true
					else:
						right_grabbing = false
						if not right_hand_item:
							release(right_grab_joint)
							
			if Input.is_action_just_pressed("interact"):
				interact()
			elif Input.is_action_just_pressed("drop"):
				drop_items_in_current_hand()
		


func hookes_law(displacement: Vector3, current_velocity: Vector3, stiffness: float, damping: float) -> Vector3:
	return (stiffness * displacement) - (damping * current_velocity)

func _on_physics_skeleton_3d_skeleton_updated() -> void:
	# springy the thingy
	for b: PhysicalBone3D in physics_bones:
		var bone_name: String = b.name.to_upper()
		
		# NOTE: L and R bone names are swapped
		if (bone_name.contains("FOREARM_L") or bone_name.contains("UPPER ARM_L")) and not right_grabbing:
			continue
		if (bone_name.contains("FOREARM_R") or bone_name.contains("UPPER ARM_R")) and not left_grabbing:
			continue
		
		var target_transform: Transform3D = animated_skeleton.global_transform * animated_skeleton.get_bone_global_pose(b.get_bone_id())
		
		var current_transform: Transform3D = physics_skeleton.global_transform * physics_skeleton.get_bone_global_pose(b.get_bone_id())
		
		var rotation_difference: Basis = target_transform.basis * current_transform.basis.inverse()
		
		var torque = hookes_law(
			rotation_difference.get_euler(),
			b.angular_velocity,
			current_angular_spring_stiffness,
			angular_spring_damping
		)
		torque = torque.limit_length(max_angular_force)
		
		b.angular_velocity += torque * _delta

func grab(joint: Joint3D, collider: Node3D) -> void:
	if grab_joints.values().has(joint):
		if not (is_own_bone(collider) or get_grabbed_node(joint)):
			joint.node_a = joint.get_parent_node_3d().get_path()
			
			joint.node_b = collider.get_path()

func release(joint: Joint3D) -> void:
	joint.node_a = NodePath()
	joint.node_b = NodePath()

func _on_right_grab_area_3d_body_entered(body: Node3D) -> void:
	if not body is PhysicalItem and right_grabbing:
		grab(right_grab_joint, body)


func _on_left_grab_area_3d_body_entered(body: Node3D) -> void:
	if not body is PhysicalItem and left_grabbing:
		grab(left_grab_joint, body)



func interact() -> void:
	var left_grabbed_node: Node3D = get_grabbed_node(left_grab_joint)
	var right_grabbed_node: Node3D = get_grabbed_node(right_grab_joint)
	
	if left_grabbed_node is PhysicalItem:
		if left_grabbing:
			left_grabbed_node._on_use()
	
	if right_grabbed_node is PhysicalItem:
		if right_grabbing:
			right_grabbed_node._on_use()
			
	interact_raycast.force_raycast_update()
	var collider = interact_raycast.get_collider()
	
	if collider is Area3D:
		var viewed_node: Node3D = collider.get_parent()
		
		if viewed_node is PhysicalItem:
			pickup_items_to_hand(viewed_node)
	


func pickup_items_to_hand(pickup_node: PhysicalItem) -> void:
	var left_grabbed_node: Node3D = get_grabbed_node(left_grab_joint)
	var right_grabbed_node: Node3D = get_grabbed_node(right_grab_joint)
	
	if pickup_node.current_hand == Hand.NONE:
		if left_grabbing and not right_grabbing and not inventory_ui.left_hand_slot.item and not left_grabbed_node:
			inventory_ui.left_hand_slot.item = pickup_node.item_resource
			inventory_ui.left_hand_slot.amount = 1
			pickup_node.reparent(left_grab_joint.get_parent())
			pickup_node.current_hand = Hand.LEFT
			drop_hand(Player.Hand.LEFT)
			grab(left_grab_joint, pickup_node)
		
		if right_grabbing and not left_grabbing and not inventory_ui.right_hand_slot.item and not right_grabbed_node:
			inventory_ui.right_hand_slot.item = pickup_node.item_resource
			inventory_ui.right_hand_slot.amount = 1
			pickup_node.reparent(right_grab_joint.get_parent())
			pickup_node.current_hand = Hand.RIGHT
			drop_hand(Player.Hand.RIGHT)
			grab(right_grab_joint, pickup_node)
		
		inventory_ui.update_all_slots()


func drop_items_in_current_hand() -> void:
	if left_grabbing or (left_grabbing and right_grabbing):
		drop_hand(Hand.LEFT)
		
	if right_grabbing or (left_grabbing and right_grabbing):
		drop_hand(Hand.RIGHT)
		
	inventory_ui.update_hand_slots()


func drop_hand(hand: Hand) -> void:
	if hand != Hand.NONE:
		var joint: Joint3D = grab_joints.get(hand)
		var grabbed_node: Node3D = get_grabbed_node(joint)
		
		if grabbed_node is PhysicalItem:
			grabbed_node._on_drop()
			
			release(joint)
			
			grabbed_node.reparent(get_parent(), true)
			
			grabbed_node.current_hand = Hand.NONE
			
			if hand == Hand.LEFT:
				inventory_ui.left_hand_slot.item = null
				inventory_ui.left_hand_slot.amount = 0
			else:
				inventory_ui.right_hand_slot.item = null
				inventory_ui.right_hand_slot.amount = 0
		else:
			release(joint)
			

func on_drop_item_from_inv(item: InventoryItem) -> void:
	interact_raycast.force_raycast_update()
	
	var item_node: PhysicalItem = load(item.physical_item_path).instantiate()
	item_node.item_resource = item
	
	add_sibling(item_node)
	
	item_node.global_position = interact_raycast.to_global(interact_raycast.to_local(interact_raycast.get_collision_point()) * SAFE_ITEM_DROP_LENGTH_PERCENTAGE if interact_raycast.is_colliding() else interact_raycast.target_position * SAFE_ITEM_DROP_LENGTH_PERCENTAGE)



func on_move_item_from_inv_to_hand(item: InventoryItem, hand: Joint3D) -> void:
	var item_node: PhysicalItem = load(item.physical_item_path).instantiate()
	item_node.item_resource = item
	
	hand.get_parent().add_child(item_node)
	item_node.current_hand = Hand.RIGHT if hand == grab_joints.get(Hand.RIGHT) else Hand.LEFT
	
	grab(hand, item_node)


func on_move_item_from_hand_to_inv(hand: Joint3D) -> void:
	assert(get_grabbed_node(hand) is PhysicalItem, "Grabbed node is not PhyscalItem")
	
	get_grabbed_node(hand).queue_free()
	release(hand)
	
