extends MeshInstance3D

class_name FloaterMesh

const FLOATER_POINT = preload("res://scenes/floater_point.tscn")

func _ready() -> void:
	assert(mesh, "No mesh assigned to FloaterMesh in " + get_parent().get_parent().name + "/" + get_parent().name)
	
	if multiplayer.is_server():
		var verices: Array[Vector3] = []
		
		for i in mesh.get_surface_count():
			var array_mesh: ArrayMesh = ArrayMesh.new()
			array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.surface_get_arrays(i))
			
			var mdt: MeshDataTool = MeshDataTool.new()
			mdt.create_from_surface(array_mesh, 0)
			
			for v in mdt.get_vertex_count():
				var local_position: Vector3 = transform * mdt.get_vertex(v)
				
				if not verices.has(local_position):
					verices.append(local_position)
				
					var floater_point: FloaterPoint = FLOATER_POINT.instantiate()
					add_sibling.call_deferred(floater_point)
					floater_point.position = local_position
	
	queue_free()
