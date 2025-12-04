extends ConsumableItem

const HEALING: float = 10

func _ready() -> void:
	on_consume = func() -> void:
		player.health_component.heal(HEALING)
	super._ready()
