extends Node3D

func _physics_process(delta: float) -> void:
	if randf() > 0.95:
		$SpotLight3D.visible = !$SpotLight3D.visible
		$OmniLight3D.visible = !$OmniLight3D.visible
