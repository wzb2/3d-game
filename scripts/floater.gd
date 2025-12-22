extends Node3D

class_name Floater

const FLOATER_POINT = preload("res://scenes/floater_point.tscn")

const DAMPING: float = 2

const ANGULAR_VELOCITY_MULTIPLIER: float = 0.99

@export var relative_density: float = 1

@export var generate_floater_points_from_collision_shapes: bool = true
@export var collision_shapes: Array[CollisionShape3D]


@onready var parent: PhysicsBody3D = get_parent()

var floater_points: Array = []


func _ready() -> void:
	assert(parent is RigidBody3D or parent is PhysicalBone3D, "Floater not parented to RigidBody3D or PhysicalBone3D")
	
	PhysicsServer3D.body_set_force_integration_callback(parent.get_rid(), on_parent_integrate_forces)
	
	var verices: Array[Vector3] = []
	
	if generate_floater_points_from_collision_shapes:
		for s in collision_shapes:
			var mesh: ArrayMesh = s.shape.get_debug_mesh()
			
			for i in mesh.get_surface_count():
				var mdt = MeshDataTool.new()
				mdt.create_from_surface(mesh, i)
				for v in mdt.get_vertex_count():
					var position_local_to_parent = (mdt.get_vertex(v) * s.transform) * transform
					
					if not verices.has(position_local_to_parent):
						verices.append(position_local_to_parent)
					
						var floater_point: FloaterPoint = FLOATER_POINT.instantiate()
						add_child(floater_point)
						floater_point.position = position_local_to_parent
			
	floater_points = get_children().filter(func(child): return child is FloaterPoint)


func on_parent_integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	for point: FloaterPoint in floater_points:
		if point.is_under_water():
			var num_of_floater_points: int = len(floater_points)
			var bouyancy_force: Vector3 = ((point.get_depth_ratio() * parent.mass * ProjectSettings.get_setting("physics/3d/default_gravity") * -ProjectSettings.get_setting("physics/3d/default_gravity_vector")) / float(num_of_floater_points)) / relative_density
			state.apply_force(bouyancy_force, point.position)
			
			var damping_force: Vector3 = state.get_velocity_at_local_position(point.position) * DAMPING * parent.mass / float(num_of_floater_points)
			state.apply_force(-damping_force, point.position)
			
			state.angular_velocity *= ANGULAR_VELOCITY_MULTIPLIER
