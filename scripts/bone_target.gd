@tool
extends Marker3D

class_name BoneTarget

@export var parnet_bone_target: BoneTarget

@export_tool_button("Zero") var zero_action: Callable = zero

func zero() -> void:
	rotation = -get_parent_node_3d().rotation
