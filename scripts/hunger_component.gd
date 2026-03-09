extends Node

class_name HungerComponent

@export var health_component: HealthComponent

@export var max_food: float = 100

@export var starvation_per_second: float = 1

@export var food: float = max_food


func _process(delta: float) -> void:
	inflict_hunger(starvation_per_second * delta)


func inflict_hunger(amount: float) -> void:
	food -= amount
	if food < 0:
		health_component.inflict_damage(-food)
		food = 0

func feed(amount: float) -> void:
	food += amount
	if food > max_food:
		food = max_food
