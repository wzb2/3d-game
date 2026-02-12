extends CanvasLayer

class_name Hud

@onready var red: ColorRect = $Red
@onready var action_progress_bar: TextureProgressBar = $ActionProgressBar
## Set in level local_player setter
var local_player: Player

const WEAK_RED_PERCENTAGE: float = 0.31
const SHOCK_RED_MULTIPLIER: float = 3
const MAX_RED: float = 0.5

func _process(delta: float) -> void:
	if local_player:
		if local_player.display_use_button_held_percentage:
			action_progress_bar.value = local_player.display_use_button_held_percentage * action_progress_bar.max_value
		else:
			action_progress_bar.value = 0
		
		var shock_percentage: float = local_player.health_component.get_shock_percentage()
		
		red.color.a = shock_percentage * SHOCK_RED_MULTIPLIER + min(local_player.health_component.get_weakness_percentage() * WEAK_RED_PERCENTAGE, WEAK_RED_PERCENTAGE)
		red.color.a = min(red.color.a, MAX_RED)
