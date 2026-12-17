extends Area3D

class_name Bomb

const RAY_MULTIPLIER: float = 1.1

@export var one_shot: bool = true
@export var explode_immidiately: bool = false

## Explosion force. 
@export var force: float = 2500
## Override blast radius. Set to a positive number to use it instead of automatically trying to find the radius of the collision shape. 
@export var override_radius: float = -1

## How many random rays to cast to check if n object in the blast is behind cover or partial cover. 
@export var ray_count: int = 8
## Maximum random ray angle spread away from the ray directly to the body. 
@export var ray_spread_degrees: float = 15

## Objects to ignore. 
@export var ignore: Array[CollisionObject3D]

## BombFX for the explosion. 
@export var fx_scene: PackedScene

var radius: float = override_radius

func _ready() -> void:
	if override_radius <= 0:
		var collsion_shapes: Array[Node] = find_children("*", "CollisionShape3D")
		assert(collsion_shapes.size() > 0, "No collision shapes and override_radius is <= 0")
		assert(collsion_shapes.size() <= 1, "More than one explosion collision shape. ")
		var collision_shape: CollisionShape3D = collsion_shapes.get(0)
		var shape: Shape3D = collision_shape.shape
		assert(shape is SphereShape3D, "Explosion collision shape is not sphere. ")
		if shape is SphereShape3D:
			radius = shape.radius


## must be called in physics process
func explode() -> void:
	spawn_fx.rpc()
	
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()
	params.from = global_position
	params.collision_mask = 1
	
	for i: PhysicsBody3D in ignore:
		params.exclude.append(i.get_rid())
	
	for b: Node3D in get_overlapping_bodies():
		if b is RigidBody3D or b is PhysicalBone3D:
			for i: int in ray_count:
				var vector_to_body: Vector3 = (b.global_position - global_position) * RAY_MULTIPLIER
				var orthagonal_vector: Vector3 = vector_to_body.cross(Vector3.UP).normalized()
				if orthagonal_vector and vector_to_body != Vector3.ZERO:
					var ray_vector: Vector3 = vector_to_body.rotated(orthagonal_vector.rotated(vector_to_body.normalized(), TAU * randf()), deg_to_rad(ray_spread_degrees) * randf())
					params.to = global_position + ray_vector
					
					var hit_dictionary: Dictionary = space_state.intersect_ray(params)
					if hit_dictionary.get("collider") == b:
						var hit_point: Vector3 = hit_dictionary.get("position")
						var force_scale_factor: float = 1 - hit_point.distance_to(global_position) / radius
						var hit_force: Vector3 = (ray_vector.normalized() * force / ray_count) * force_scale_factor
						b.apply_impulse(hit_force, hit_point)
					
	if one_shot:
		queue_free()


@rpc("call_local")
func spawn_fx() -> void:
	var fx: BombFX = fx_scene.instantiate()
	get_tree().current_scene.add_child(fx)
	fx.global_position = global_position
