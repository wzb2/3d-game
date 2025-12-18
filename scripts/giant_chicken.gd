extends ActiveRagdoll

const MOVEMENT_SPEED: float = 14

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var health_component: HealthComponent = $HealthComponent
@onready var physical_bone_hip: DamagableBone = $"PhysicsChicken/Armature/Skeleton3D/PhysicalBoneSimulator3D/Physical Bone Hip"

var movement_vector: Vector3 = Vector3.ZERO


func _ready() -> void:
	super._ready()
	animation_player.play("Giant_Chicken_Animations/Walk")

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	print(health_component.hp)
	movement()

func movement() -> void:
	# check if is on floor
	var is_on_floor = is_on_floor()
	
	var strength_multiplier: float = (1.0 - min(health_component.get_weakness_percentage(), 1))
	
	var acceleration: Vector3 = movement_vector * MOVEMENT_SPEED * strength_multiplier * _delta if is_on_floor else Vector3.ZERO
	
	add_movement_bone_velocity(acceleration)
	#multiply_movement_bone_velocity(DAMPING)
	
	const MOVING_FAST_THRESHOLD: float = 4.5
	const MOVING_FAST_STIFFNESS_VELOCITY_MULTIPLIER: float = -100000
	const ANGULAR_STIFFNESS_SMOOTHING_WEIGHT: float = 0.0015
	
	var moving_fast = abs(physical_bone_hip.linear_velocity.length()) > MOVING_FAST_THRESHOLD
	
	var angular_spring_stiffness_setpoint = ((MOVING_FAST_STIFFNESS_VELOCITY_MULTIPLIER * physical_bone_hip.linear_velocity.length()) if moving_fast else default_angular_spring_stiffness) * strength_multiplier
	current_angular_spring_stiffness = max(lerp(current_angular_spring_stiffness, angular_spring_stiffness_setpoint, ANGULAR_STIFFNESS_SMOOTHING_WEIGHT), 0)
