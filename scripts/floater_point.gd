extends Marker3D

class_name FloaterPoint

func is_under_water() -> bool:
	return global_position.y < 0.0

func get_depth_ratio(max_out_depth: float = 1) -> float:
	return clamp(-global_position.y / max_out_depth, 0, 1)
