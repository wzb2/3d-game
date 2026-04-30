@tool
extends Water

class_name WavyWater

@onready var material: ShaderMaterial = mesh.material

@onready var noise: NoiseTexture2D = material.get_shader_parameter("noise")
@onready var noise_scale: float = material.get_shader_parameter("noise_scale")
@onready var height_scale: float = material.get_shader_parameter("height_scale")
@onready var speed: float = material.get_shader_parameter("speed")

func sample_noise(pos: Vector2) -> float:
	var image: Image = noise.get_image()
	
	return image.get_pixel((int(pos.x) * image.get_width()) % image.get_width(), (int(pos.y) * image.get_height()) % image.get_height()).r
	

func wave(pos: Vector2, scale_xz: float, scale_y: float, pointiness: float) -> float:
	var pos_offset: float = sample_noise(pos) - 0.5
	var new_pos: Vector2 = pos + Vector2(pos_offset, pos_offset)
	var scaled_new_pos: Vector2 = scale_xz * new_pos
	var wv: Vector2 = abs(Vector2(sin(scaled_new_pos.x), sin(scaled_new_pos.y)))
	return pow(1.0 * wv.x * wv.y, pointiness) * scale_y


func get_height(pos: Vector2) -> float:
	var base_height: float = super.get_height(pos)
	var time: float = speed * Time.get_ticks_msec() / 1000.0
	
	var h: float = wave(pos / noise_scale + Vector2(time * 0.05, time * 0.05), 8.0, 0.25, 2.0);
	h += wave(pos / noise_scale - Vector2(time * 0.03, time * 0.03), 12.0, 0.25, 1.0);
	
	return base_height + h * height_scale
	#return base_height + noise.get_image().get_pixel(int(pos.x * time / noise_scale) % noise.get_width(), int(pos.y * time / noise_scale) % noise.get_height()).r * height_scale
	
