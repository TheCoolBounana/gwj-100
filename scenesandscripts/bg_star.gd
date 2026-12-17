extends Node2D

@onready var prev_pos = Vector2.ZERO
var glow = false
var life_time = randf() * 60
var colors = [
	Color(0.978, 1.0, 0.74, 1.0),
	Color(0.81, 0.92, 0.854, 1.0),
	Color(0.365, 0.777, 0.975, 1.0),
	Color(1.0, 1.0, 1.0, 1.0)
]


func _ready() -> void:
	modulate = colors.pick_random()
	$sprite.texture = load("res://sprites/bgstartextures/%s.png" % (randi() % 8))

func _process(_delta: float) -> void:
	self.modulate.a = 0.33+sin(life_time) * 0.34 + randf() * 0.33
	life_time += _delta
	
	prev_pos = position


#func rand_texture_from_pos():
#	var i = sin(position.dot(Vector2(12.9898, 78.233))) * 43758.5453
#	return int((i - int(i))*7)
