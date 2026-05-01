@tool
extends Water

class_name WavyWater

@onready var material: ShaderMaterial = mesh.material

@onready var noise_scale: float = material.get_shader_parameter("noise_scale")
@onready var height_scale: float = material.get_shader_parameter("height_scale")
@onready var speed: float = material.get_shader_parameter("speed")


func wave(pos: Vector2, scale_xz: float, scale_y: float, pointiness: float) -> float:
	var scaled_pos: Vector2 = scale_xz * pos
	var wv: Vector2 = abs(Vector2(sin(scaled_pos.x), sin(scaled_pos.y)))
	return pow(1.0 * wv.x * wv.y, pointiness) * scale_y


func get_height(pos: Vector2) -> float:
	var base_height: float = super.get_height(pos)
	var time: float = speed * Time.get_ticks_msec() / 1000.0
	
	var h: float = wave(pos * noise_scale + Vector2(time * 0.05, time * 0.05), 8.0, 0.25, 2.0);
	h += wave(pos * noise_scale - Vector2(time * 0.03, time * 0.03), 12.0, 0.25, 1.0);
	
	return base_height + h * height_scale
	#return base_height + noise.get_image().get_pixel(int(pos.x * time / noise_scale) % noise.get_width(), int(pos.y * time / noise_scale) % noise.get_height()).r * height_scale
	
