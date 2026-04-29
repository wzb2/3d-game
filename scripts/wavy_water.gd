@tool
extends Water

class_name WavyWater

@onready var material: ShaderMaterial = mesh.material

@onready var noise: NoiseTexture2D = material.get_shader_parameter("noise")
@onready var noise_scale: float = material.get_shader_parameter("noise_scale")
@onready var height_scale: float = material.get_shader_parameter("height_scale")

func get_height(pos: Vector2) -> float:
	var base_height: float = super.get_height(pos)
	var time: float = Time.get_ticks_msec() / 1000.0
	
	return base_height + noise.get_image().get_pixel(int(pos.x * time / noise_scale) % noise.get_width(), int(pos.y * time / noise_scale) % noise.get_height()).r * height_scale
	
