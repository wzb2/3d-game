extends PhysicalItem

func _on_use() -> void:
	%Lights.visible = not %Lights.visible
