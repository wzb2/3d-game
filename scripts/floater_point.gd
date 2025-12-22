extends Marker3D

class_name FloaterPoint

func is_under_water() -> bool:
	return global_position.y < 0

func get_depth_ratio() -> float:
	return clamp(-global_position.y, 0, 1)
