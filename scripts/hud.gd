extends CanvasLayer

class_name Hud

@onready var red: ColorRect = $Red
@onready var action_progress_bar: TextureProgressBar = $ActionProgressBar
@onready var player: Player = get_tree().current_scene.player

const WEAK_RED_PERCENTAGE: float = 0.31
const SHOCK_RED_MULTIPLIER: float = 3
const MAX_RED: float = 0.5

func _process(delta: float) -> void:
	var dominant_grabbed_node: Node3D = player.get_grabbed_node(player.grab_joints.get(player.DOMINANT_HAND))
	var non_dominant_grabbed_node: Node3D = player.get_grabbed_node(player.grab_joints.get(player.non_dominant_hand))
	
	# DOMINANT HAND MUST BE FIRST
	if dominant_grabbed_node is PhysicalItem and dominant_grabbed_node.use_button_held_time > 0:
		action_progress_bar.value = (dominant_grabbed_node.use_button_held_time / dominant_grabbed_node.use_button_hold_time) * action_progress_bar.max_value
		
	elif non_dominant_grabbed_node is PhysicalItem and non_dominant_grabbed_node.use_button_held_time > 0:
		action_progress_bar.value = (non_dominant_grabbed_node.use_button_held_time / non_dominant_grabbed_node.use_button_hold_time) * action_progress_bar.max_value
	
	else:
		action_progress_bar.value = 0
	
	
	var shock_percentage: float = player.health_component.get_shock_percentage()
	
	red.color.a = shock_percentage * SHOCK_RED_MULTIPLIER + min(player.health_component.get_weakness_percentage() * WEAK_RED_PERCENTAGE, WEAK_RED_PERCENTAGE)
	red.color.a = min(red.color.a, MAX_RED)
