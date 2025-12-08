extends PhysicalItem

const BULLET: PackedScene = preload("res://scenes/bullet.tscn")

const RECOIL_FORCE: float = -0.8
const BULLET_FORCE: float = 10

@onready var light: OmniLight3D = $OmniLight3D
@onready var bullet_spawn_pose: Marker3D = $BulletSpawnPose

func _on_use() -> void:
	apply_impulse(global_basis.y * RECOIL_FORCE)
	
	var bullet: Bullet = BULLET.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_transform = bullet_spawn_pose.global_transform
	
	bullet.apply_central_impulse(bullet_spawn_pose.global_basis.y * BULLET_FORCE)
	
	light.light_energy = 1
	light.show()
	var tween = create_tween()
	tween.tween_property(light, "light_energy", 0.5, 0.1)
	tween.tween_callback(light.hide)
