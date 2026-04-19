extends Marker3D

class_name FloaterPoint

const MAX_DEPTH: float = 100

## If true, will be deleted by floater meshes before generating new floater points
@export var is_generated: bool = false
@onready var level: Level = get_tree().current_scene

func _ready() -> void:
	if not multiplayer.is_server():
		print(get_path())
		queue_free()

func get_depth_ratio(max_out_depth: float = 1) -> float:
	var world: World = level.world
	if world:
		for i: Dictionary in world.water:
			var water_pos: Vector3 = i.get("position")
			#if global_position.y < water_pos.y:
			var water_size: Vector2 = i.get("size")
			var water_half_size: Vector2 = water_size * 0.5
			var aabb: AABB = AABB(
				Vector3(water_pos.x - water_half_size.x, water_pos.y - MAX_DEPTH, water_pos.z - water_half_size.y),
				Vector3(water_size.x, MAX_DEPTH, water_size.y)
			)
			if aabb.has_point(global_position):
				return clamp(water_pos.y - global_position.y / max_out_depth, 0, 1)
	return 0

#func _process(delta: float) -> void:
	#var debug_mesh_instance_3d: MeshInstance3D = $DebugMeshInstance3D
	#if debug_mesh_instance_3d.visible:
		#var material: StandardMaterial3D = debug_mesh_instance_3d.get_active_material(0)
		#if get_depth_ratio() != 0:
			#material.albedo_color = Color.BLUE
		#else:
			#material.albedo_color = Color.RED
		#
