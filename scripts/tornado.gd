extends Area3D

class_name Tornado

@export var radius: float = 12
@export var height: float = 40
@export var strength: float = 0.07
@export var up_strength: float = 0.11

var t: float = 0

func _physics_process(_delta: float) -> void:
	if multiplayer.is_server():
		t += _delta
		position.x += cos(t * 0.3) * _delta * 2.5
		position.z += sin(t * 0.3) * _delta * 2.5
		
		for b: Node3D in get_overlapping_bodies():
			if b is RigidBody3D or b is PhysicalBone3D:
				var relative_pos: Vector3 = (b.global_position - global_position)
				var relative_xz_pos: Vector3 = relative_pos * Vector3(1, 0, 1)
				var relative_y: float = relative_pos.y
				var distance_ratio: float = clampf(lerpf(1, 0, relative_xz_pos.length() / radius), 0, radius)
				var height_ratio: float = clampf(lerpf(1, 0, relative_y / height), 0, height)
				var force: float = distance_ratio * strength
				var up_force: float = height_ratio * distance_ratio * up_strength
				
				var tangent_dir: Vector3 = relative_xz_pos.rotated(Vector3.UP, -PI * 0.5).normalized()
				
				b.linear_velocity += (tangent_dir * force + Vector3.UP * up_force) / b.mass
				
