extends Node3D

class_name World

@export var terrain: Terrain3D
@export var spawn_orgin_marker: Marker3D
var spawn_pos: Vector3:
	get():
		return spawn_orgin_marker.global_position if spawn_orgin_marker else Vector3.ZERO
