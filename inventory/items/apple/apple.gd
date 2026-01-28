extends ConsumableItem

const HEALING: float = 10

func _ready() -> void:
	on_consume = func() -> void:
		last_grabbed_by_player.health_component.heal(HEALING)
	super._ready()
