extends Node3D

class_name World

@export var terrain: Terrain3D
@export var spawn_orgin_marker: Marker3D
@export var water_navigation_region: NavigationRegion3D

#var water: Array[Dictionary]

var spawn_pos: Vector3:
	get():
		return spawn_orgin_marker.global_position if spawn_orgin_marker else Vector3.ZERO

#func _ready() -> void:
	#for i: Node in water_navigation_region.get_children():
		#if i is MeshInstance3D:
			#var mesh: Mesh = i.mesh
			#if mesh is PlaneMesh:
				#water.append({"position": i.global_position + mesh.center_offset, "size": mesh.size})
			#
