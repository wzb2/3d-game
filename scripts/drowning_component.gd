extends Node3D

class_name DrowningComponent

@onready var level: Level = get_tree().current_scene

@export var health_component: BaseHealthComponent
@export var start_drowning_time: float = 10
@export var damage_per_second: float = 10

var time_under_water: float = 0:
	set(value):
		time_under_water = clamp(value, 0, start_drowning_time)

func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		if is_under_water():
			time_under_water += delta
		else:
			time_under_water -= delta
		
		if time_under_water >= start_drowning_time:
			health_component.inflict_damage(damage_per_second * delta)
	

func is_under_water() -> bool:
	if level.world:
		for w: Water in level.world.water:
			var mesh: PlaneMesh = w.mesh
			var water_pos: Vector3 = w.global_position
			var water_size: Vector2 = mesh.size
			var water_half_size: Vector2 = water_size * 0.5
			
			# NOTE: Wont work with rotated water yet
			if (abs(global_position.x - water_pos.x) < water_half_size.x and abs(global_position.z - water_pos.z) < water_half_size.y) and global_position.y - water_pos.y < FloaterPoint.MAX_HEIGHT_ABOVE_PLANE:
				if w.get_height(Vector2(global_position.x, global_position.z)) - global_position.y > 0:
					return true
	return false
