extends Object

class_name ArrayMultiplayerPoseInterpolator

var interpolation_rate: float = 15
var interpolation_percentage: float = 0

var prev_positions: PackedVector3Array
var prev_rotations: PackedVector3Array

var target_positions: PackedVector3Array
var target_rotations: PackedVector3Array


func update(body_array: Array[Node], synchronized_positions: PackedVector3Array, synchronized_rotations: PackedVector3Array, delta: float):
	if len(synchronized_positions) == len(body_array):
		if synchronized_positions != target_positions or synchronized_rotations != target_rotations:
			# Unpack and apply bone poses
			target_positions = synchronized_positions.duplicate()
			target_rotations = synchronized_rotations.duplicate()
			
			prev_positions = body_array.map(func(value: Node3D): return value.global_position)
			prev_rotations = body_array.map(func(value: Node3D): return value.global_rotation)
			
			interpolation_percentage = 0
			
		interpolation_percentage += delta * interpolation_rate
		interpolation_percentage = min(interpolation_percentage, 1.0)
		
		
		for i: int in len(body_array):
			var body: Node3D = body_array[i]
			body.global_position = lerp(prev_positions[i], target_positions[i], interpolation_percentage)
			body.global_rotation = Basis.from_euler(prev_rotations[i]).slerp(Basis.from_euler(target_rotations[i]), interpolation_percentage).get_euler()
			
