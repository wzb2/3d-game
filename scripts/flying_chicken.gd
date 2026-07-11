extends DamageableRigidBody

class_name FlyingChicken

const BOMB: PackedScene = preload("uid://bdjcnjewp64a4")

@onready var health_component: RigidBodyHealthComponent = $RigidBodyHealthComponent

@export var min_wander_time: float = 5
@export var max_wander_time: float = 15

@export var wander_radius: float = 15

@onready var wander_center: Vector3 = global_position
@onready var circle_point_randomizer: CirclePointRandomizer = CirclePointRandomizer.new(wander_radius)
var position_pd: PDController = PDController.new(0.4, 0.5)

enum State {IDLE, CHASING}
var current_state: State = State.IDLE
var time_to_wander: float = 0
var wander_time: float = 0
var wander_pos: Vector3 = global_position


func _physics_process(delta: float) -> void:
	if not health_component.is_alive():
		explode()
		queue_free()
	
	match current_state:
		State.IDLE:
			if wander_time >= time_to_wander:
				wander_time = 0
				time_to_wander = min_wander_time + (max_wander_time - min_wander_time) * randf()
				var xz: Vector2 = circle_point_randomizer.get_random_point()
				wander_pos = Vector3(xz.x, 0, xz.y) + wander_center
			else:
				wander_time += delta
				linear_velocity += position_pd.update_with_velocity(global_position, wander_pos, linear_velocity) * delta
			
		State.CHASING:
			pass
			


func explode() -> void:
	var bomb: Bomb = BOMB.instantiate()
	bomb.global_position = global_position
	add_sibling(bomb)
	
