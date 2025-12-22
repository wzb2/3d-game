@tool

extends Node3D

class_name FloaterMesh

const FLOATER_POINT = preload("res://scenes/floater_point.tscn")

var preview_meshinstance: MeshInstance3D

@export var mesh: Mesh:
	set(value):
		mesh = value
		if preview_meshinstance:
			preview_meshinstance.mesh = value
		else:
			preview_meshinstance = MeshInstance3D.new()
			add_child(preview_meshinstance)
			preview_meshinstance.mesh = mesh

func _ready() -> void:
	if not Engine.is_editor_hint():
		var verices: Array[Vector3] = []
		
		for i in mesh.get_surface_count():
			var array_mesh: ArrayMesh = ArrayMesh.new()
			array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.surface_get_arrays(i))
			
			var mdt = MeshDataTool.new()
			mdt.create_from_surface(array_mesh, i)
			
			for v in mdt.get_vertex_count():
				var local_position = mdt.get_vertex(v) * transform
				
				if not verices.has(local_position):
					verices.append(local_position)
				
					var floater_point: FloaterPoint = FLOATER_POINT.instantiate()
					add_sibling.call_deferred(floater_point)
					floater_point.position = local_position
		
		queue_free()

func _enter_tree() -> void:
	mesh = mesh
