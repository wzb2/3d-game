extends RigidBody3D

class_name Bullet


func _on_timer_timeout() -> void:
	queue_free()
