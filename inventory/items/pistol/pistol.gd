extends PhysicalItem

@onready var light: OmniLight3D = $OmniLight3D

func _on_use() -> void:
	apply_impulse(Vector3(0, 0.2, 0))
	light.light_energy = 1
	light.show()
	var tween = create_tween()
	tween.tween_property(light, "light_energy", 0.5, 0.1)
	tween.tween_callback(light.hide)
