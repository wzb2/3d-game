extends Node3D

class_name Floater

const DAMPING: float = 2

const ANGULAR_VELOCITY_MULTIPLIER: float = 0.99

@export var relative_density: float = 1
@export var max_bouyancy_depth: float = 1

@onready var parent: PhysicsBody3D = get_parent()

var floater_points: Array = []


func update_floater_points() -> void:
	floater_points = get_children().filter(func(child): return child is FloaterPoint)

func _ready() -> void:
	assert(parent is RigidBody3D or parent is PhysicalBone3D, "Floater not parented to RigidBody3D or PhysicalBone3D")
	
	PhysicsServer3D.body_set_force_integration_callback(parent.get_rid(), on_parent_integrate_forces)
	
	update_floater_points.call_deferred()


func on_parent_integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	for point: FloaterPoint in floater_points:
		if point.is_under_water():
			var num_of_floater_points: int = len(floater_points)
			var bouyancy_force: Vector3 = ((point.get_depth_ratio(max_bouyancy_depth) * parent.mass * ProjectSettings.get_setting("physics/3d/default_gravity") * -ProjectSettings.get_setting("physics/3d/default_gravity_vector")) / float(num_of_floater_points)) / relative_density
			state.apply_force(bouyancy_force, point.position)
			
			var damping_force: Vector3 = state.get_velocity_at_local_position(point.position) * DAMPING * parent.mass / float(num_of_floater_points)
			state.apply_force(-damping_force, point.position)
			
			state.angular_velocity *= ANGULAR_VELOCITY_MULTIPLIER
