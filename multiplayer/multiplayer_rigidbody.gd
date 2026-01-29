extends RigidBody3D

class_name MultiplayerRigidBody

func _ready() -> void:
	if not multiplayer.is_server():
		set_physics_process(false)
		freeze = true
