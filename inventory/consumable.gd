extends PhysicalItem

class_name ConsumableItem

var on_consume: Callable

func _on_use() -> void:
	player.drop_hand(current_hand)
	on_consume.call()
	queue_free()
