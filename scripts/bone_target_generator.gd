@tool
extends Node

class_name BoneTargetGenerator

@export_tool_button("Generate") var generate_action: Callable = generate

func _ready() -> void:
	if not Engine.is_editor_hint():
		queue_free()

func generate() -> void:
	var skeleton: Skeleton3D = get_parent()
	var bone_attachments: Array[BoneAttachment3D] = []
	for i: int in skeleton.get_bone_count():
		var bone_attatchment: BoneAttachment3D = BoneAttachment3D.new()
		bone_attachments.append(bone_attatchment)
		add_sibling(bone_attatchment, true)
		bone_attatchment.owner = get_tree().edited_scene_root
		bone_attatchment.bone_idx = i
		bone_attatchment.bone_name = skeleton.get_bone_name(i)
		#skeleton.force_update_all_bone_transforms()
		#bone_attatchment.force_update_transform()
		var target: BoneTarget = BoneTarget.new()
		bone_attatchment.add_child(target)
		target.owner = get_tree().edited_scene_root
		target.name = skeleton.get_bone_name(i) + " BoneTarget"
		target.zero()
		
	
	for b: BoneAttachment3D in bone_attachments:
		if b.bone_idx != 0:
			var target: BoneTarget = b.get_child(0)
			target.parnet_bone_target = bone_attachments[skeleton.get_bone_parent(b.bone_idx)].get_child(0)
	
	print("Generated bone targets")
	EditorInterface.mark_scene_as_unsaved()


func _get_configuration_warnings() -> PackedStringArray:
	if not (get_parent() is Skeleton3D):
		return ["Should be parented to Skeleton3D. "]
	return []

func _notification(what: int) -> void:
	if what == NOTIFICATION_PARENTED:
		update_configuration_warnings()
		
