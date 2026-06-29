extends Node

class_name SkinManager

const MOUTH_TEXTURES: Array[Texture2D] = [
	preload("uid://cntnd62c1pe5r"), 
	preload("uid://fpt0bvhgbtw8"), 
	preload("uid://cr6xk1nc4qvv4"), 
	preload("uid://bli5c53oj3cm4"), 
	preload("uid://bm3m7clp7qkdd"), 
	preload("uid://hnembfp7gk1b")
]
const EYEBROW_TEXTURES: Array[Texture2D] = [
	preload("uid://bylwuens7waqc"), 
	preload("uid://8iunqajn7jef"), 
	preload("uid://bdqtexn56fm0k"), 
	preload("uid://ufw2k3ep8l4g"), 
	preload("uid://cbbujp685excp")
]
const OTHER_STUFF_TEXTURES: Array[Texture2D] = [
	preload("uid://dkfnyhwaxmsan"), 
	preload("uid://lu7s4y0ey7ju")
]
const EYE_TEXTURES: Array[Texture2D] = [
	preload("uid://d0c7jxu81plgj"), 
	preload("uid://dsvrpbekquyh")
]
const PUPIL_TEXTURES: Array[Texture2D] = [
	preload("uid://dkn6p7wxt6kgf"), 
	preload("uid://r6sdp3umsq2w")
]


static var SKIN_COLORS: PackedColorArray = [
	Color.from_hsv(0, 0.8, 1),
	Color.from_hsv(0.1, 0.8, 1),
	Color.from_hsv(0.16, 0.8, 1),
	Color.from_hsv(0.3, 0.8, 1),
	Color.from_hsv(0.5, 0.8, 1),
	Color.from_hsv(0.6, 0.8, 1),
	Color.from_hsv(0.7, 0.8, 1),
	Color.from_hsv(0.85, 0.8, 1),
]


@export var mouth_decal: Decal
@export var eyebrow_decal: Decal
@export var other_stuff_decal: Decal
@export var right_eye_decal: Decal
@export var left_eye_decal: Decal
@export var left_pupil_decal: Decal
@export var right_pupil_decal: Decal

@onready var skin_material: StandardMaterial3D = StandardMaterial3D.new()

@onready var player: Player = get_parent()


func _ready() -> void:
	update_skin_color.rpc(0)


@rpc("call_local", "any_peer")
func update_skin_color(index: int) -> void:#h: float = 0, s: float = 0.8) -> void:
	skin_material.albedo_color = SKIN_COLORS[index]#Color.from_hsv(h, s, 1)
	for m: MeshInstance3D in player.meshes:
		if m.material_override != skin_material:
			m.material_override = skin_material


@rpc("call_local", "any_peer")
func set_decal_texture_mouth(index: int) -> void:
	if index == -1:
		mouth_decal.hide()
	else:
		mouth_decal.show()
		mouth_decal.texture_albedo = MOUTH_TEXTURES[index]

@rpc("call_local", "any_peer")
func set_decal_texture_eyebrow(index: int) -> void:
	if index == -1:
		eyebrow_decal.hide()
	else:
		eyebrow_decal.show()
		eyebrow_decal.texture_albedo = EYEBROW_TEXTURES[index]

@rpc("call_local", "any_peer")
func set_decal_texture_other_stuff(index: int) -> void:
	if index == -1:
		other_stuff_decal.hide()
	else:
		other_stuff_decal.show()
		other_stuff_decal.texture_albedo = OTHER_STUFF_TEXTURES[index]

@rpc("call_local", "any_peer")
func set_decal_texture_eyes(index: int) -> void:
	if index == -1:
		left_eye_decal.show()
		right_eye_decal.show()
	else:
		left_eye_decal.show()
		right_eye_decal.show()
		left_eye_decal.texture_albedo = EYE_TEXTURES[index]
		right_eye_decal.texture_albedo = EYE_TEXTURES[index]

@rpc("call_local", "any_peer")
func set_decal_texture_pupils(index: int) -> void:
	if index == -1:
		left_pupil_decal.show()
		right_pupil_decal.show()
	else:
		left_pupil_decal.show()
		right_eye_decal.show()
		right_pupil_decal.texture_albedo = PUPIL_TEXTURES[index]
		right_pupil_decal.texture_albedo = PUPIL_TEXTURES[index]
