extends Marker3D

class_name TargetingComponent

@export var fov: float = 160
@export var notice_range: float = 1
@export var max_notice_range: float = 50

var level: Level = get_tree().current_scene

var current_target: Player

var current_target_last_seen_pos: Player

var target_visible_time: float = 0
var target_invisible_time: float = 0


func update() -> void:
	pass


func get_visible_players() -> Array[Player]:
	return []


func select_target() -> void:
	pass


func select_different_target() -> void:
	pass
