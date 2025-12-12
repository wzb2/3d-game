extends PhysicalItem

const BULLET: PackedScene = preload("res://scenes/bullet.tscn")

const RELOAD_TIME: float = 2
const MAX_AMMO: int = 6

const RECOIL_FORCE: float = -0.8
const BULLET_FORCE: float = 5

@onready var light: OmniLight3D = $OmniLight3D
@onready var bullet_spawn_pose: Marker3D = $BulletSpawnPose

func _ready() -> void:
	super._ready()
	
	item_resource.data.set("remaining_ammo", MAX_AMMO)
	set_description(MAX_AMMO)
	use_button_hold_time = 0


func set_description(remaining_ammo: int) -> void:
	item_resource.description = "Remaining ammo: " + str(remaining_ammo) + "/6"

func _on_use() -> void:
	super._on_use()
	
	var remaining_ammo: int = item_resource.data.get("remaining_ammo")
	if remaining_ammo > 0:
		if remaining_ammo == 1:
			use_button_hold_time = RELOAD_TIME
		
		item_resource.data.set("remaining_ammo", remaining_ammo - 1)
		set_description(remaining_ammo - 1)
		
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


func _on_reached_use_button_hold_time() -> void:
	use_button_hold_time = 0
	item_resource.data.set("remaining_ammo", MAX_AMMO)
	set_description(MAX_AMMO)
