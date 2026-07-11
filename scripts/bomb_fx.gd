extends Node3D

class_name BombFX

@export var particles: Array[GPUParticles3D]

var particles_finished: int = 0

func _ready() -> void:
	for i: GPUParticles3D in particles:
		i.emitting = true
		i.finished.connect(func() -> void: particles_finished += 1)
	

func _process(delta: float) -> void:
	if particles_finished == particles.size():
		queue_free()
