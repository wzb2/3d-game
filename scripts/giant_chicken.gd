extends ActiveRagdoll

const MOVEMENT_SPEED: float = 14
const WALK_ANIMATION_THRESHOLD_VEL: float = 0.1
const DAMPING: Vector3 = Vector3(0.94, 1, 0.94)

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var health_component: HealthComponent = $HealthComponent
@onready var physical_bone_hip: DamagableBone = $"PhysicsChicken/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Hip"
@onready var physical_bone_head: DamagableBone = $"PhysicsChicken/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Head"
@onready var beak_area: Area3D = $PhysicsChicken/Armature/Skeleton3D/BoneAttachment3D/Area3D

var movement_vector: Vector3 = Vector3.ZERO


enum State {IDLE, FOLLOWING, PREPARING_ATTACK, ATTACKING}

var time_in_state: float = 0

var current_state: State = State.IDLE:
	set(value):
		time_in_state = 0
		current_state = value
		

var follow_target: Node3D

func _ready() -> void:
	super._ready()
	follow_target = get_tree().current_scene.player.hip_physics_bone

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	#print(health_component.hp)
	upadte_state_machine()
	movement()

func movement() -> void:
	# check if is on floor
	var is_on_floor = is_on_floor()
	
	var strength_multiplier: float = (1.0 - min(health_component.get_weakness_percentage(), 1))
	
	var acceleration: Vector3 = movement_vector * MOVEMENT_SPEED * strength_multiplier * _delta if is_on_floor else Vector3.ZERO
	
	add_movement_bone_velocity(acceleration)
	multiply_movement_bone_velocity(DAMPING)
	
	const MOVING_FAST_THRESHOLD: float = 4.5
	const MOVING_FAST_STIFFNESS_VELOCITY_MULTIPLIER: float = -100000
	const ANGULAR_STIFFNESS_SMOOTHING_WEIGHT: float = 0.004
	
	var hip_physics_bone_speed: float = physical_bone_hip.linear_velocity.length()
	
	if hip_physics_bone_speed > WALK_ANIMATION_THRESHOLD_VEL and movement_vector:
		animation_player.play("Giant_Chicken_Animations/Walk")
		animation_player.speed_scale = hip_physics_bone_speed
	else:
		animation_player.play("Giant_Chicken_Animations/Idle")
		animation_player.speed_scale = 1
	
	
	var moving_fast = abs(hip_physics_bone_speed) > MOVING_FAST_THRESHOLD
	
	var angular_spring_stiffness_setpoint = ((MOVING_FAST_STIFFNESS_VELOCITY_MULTIPLIER * hip_physics_bone_speed) if moving_fast else default_angular_spring_stiffness) * strength_multiplier
	current_angular_spring_stiffness = max(lerp(current_angular_spring_stiffness, angular_spring_stiffness_setpoint, ANGULAR_STIFFNESS_SMOOTHING_WEIGHT), 0)
	


func upadte_state_machine() -> void:
	const ATTTACK_PREPARE_TIME: float = 0.5
	const ATTTACK_TIME: float = 1.5
	
	const ATTTACK_DISTANCE: float = 3
	const FOLLOW_DISTANCE: float = 10
	
	time_in_state += _delta
	
	var pos_difference: Vector3 = follow_target.position - physical_bone_hip.position
	
	match current_state:
		State.IDLE:
			if pos_difference.length() < FOLLOW_DISTANCE:
				current_state = State.FOLLOWING
			
		State.FOLLOWING:
			if pos_difference.length() < ATTTACK_DISTANCE:
				current_state = State.PREPARING_ATTACK
			
			movement_vector = Vector3(pos_difference.x, 0, pos_difference.z).normalized()
			
			animated_skeleton.rotation.y = Vector2(pos_difference.z, pos_difference.x).angle()
			
			
		State.PREPARING_ATTACK:
			animated_skeleton.set_bone_pose_rotation(animated_skeleton.find_bone("Chest"), Quaternion.from_euler(Vector3(deg_to_rad(-30), 0, 0)))
			
			if time_in_state > ATTTACK_PREPARE_TIME:
				current_state = State.ATTACKING
			
		State.ATTACKING:
			animated_skeleton.set_bone_pose_rotation(animated_skeleton.find_bone("Chest"), Quaternion.from_euler(Vector3(deg_to_rad(75), 0, 0)))
			
			if time_in_state > ATTTACK_TIME:
				current_state = State.FOLLOWING
				animated_skeleton.set_bone_pose_rotation(animated_skeleton.find_bone("Chest"), Quaternion.from_euler(Vector3(0, 0, 0)))


func _on_area_3d_body_entered(body: Node3D) -> void:
	const DAMAGE_MULTIPLIER: float = 0.04
	if body is DamagableBone:
		body.hit.emit(abs(physical_bone_head.linear_velocity - body.linear_velocity).length() * physical_bone_head.mass * DAMAGE_MULTIPLIER)
