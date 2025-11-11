extends PhysicalItem

func _on_use() -> void:
	%Light.visible = not %Light.visible
