extends DamageableRigidBody

class_name FlyingChicken

const BOMB: PackedScene = preload("uid://bdjcnjewp64a4")

@onready var health_component: RigidBodyHealthComponent = $RigidBodyHealthComponent

@export var min_pause_time: float = 5
@export var max_pause_time: float = 15

@export var wander_radius: float = 25

var time_to_pause: float = 0
var paused_time: float = 0

var circle_point_randomizer: CirclePointRandomizer = CirclePointRandomizer.new(wander_radius)

enum State {IDLE, CHASING}
var current_state: State = State.IDLE


func _physics_process(delta: float) -> void:
	if not health_component.is_alive():
		explode()
		queue_free()
	
	match current_state:
		State.IDLE:
			pass
			
		State.CHASING:
			pass
			


func explode() -> void:
	var bomb: Bomb = BOMB.instantiate()
	bomb.global_position = global_position
	add_sibling(bomb)
	
