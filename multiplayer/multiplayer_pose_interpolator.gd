extends Object

class_name MultiplayerPoseInterpolator

var interpolation_rate: float = 15
var interpolation_percentage: float = 0

var prev_position: Vector3
var prev_rotation: Vector3

var target_position: Vector3
var target_rotation: Vector3


func update(body, synchronized_position: Vector3, synchronized_rotation: Vector3, delta: float):
	if synchronized_position != target_position or synchronized_rotation != target_rotation:
		# Unpack and apply bone poses
		target_position = synchronized_position
		target_rotation = synchronized_rotation
		
		prev_position = body.global_position
		prev_rotation = body.global_rotation
		
		interpolation_percentage = 0
		
	interpolation_percentage += delta * interpolation_rate
	interpolation_percentage = min(interpolation_percentage, 1.0)
	
	body.global_position = lerp(prev_position, target_position, interpolation_percentage)
	body.global_rotation = Basis.from_euler(prev_rotation).slerp(Basis.from_euler(target_rotation), interpolation_percentage).get_euler()
	
