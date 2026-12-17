@icon("res://sprites/planettextures/test_planet.png")

extends CharacterBody2D
class_name attractable



@export var mass = 9.8
const G = 6.6 * pow(10, -10)

#func _ready() -> void:
#	velocity = Vector2(50/mass, 0)
#
#func _process(_delta: float) -> void:
#	for c in get_parent().get_children():
#		if c != self:
#			velocity += get_attraction_velocity_to(c) / self.mass
#	
#	move_and_slide()

func get_attraction_velocity_to(a: attractable):
	var att = a.global_position - global_position
	
	att *= a.mass
	
	return att * G

#func get_attraction_bodies_from_area2d()
