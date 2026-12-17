extends Parallax2D

@export var star_amount = 500
@export var star_scale = 1.0

func _ready() -> void:
	load_bg_stars()


func load_bg_stars():
	for i in range(star_amount):
		var n_star = preload("res://scenesandscripts/bg_star.tscn").instantiate()
		n_star.position.x = repeat_size.x * randf()
		n_star.position.y = repeat_size.y * randf()
		n_star.scale = Vector2.ONE * star_scale
		add_child(n_star, true)
