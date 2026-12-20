extends Node2D

var rng = RandomNumberGenerator.new()

var planet_mass = 32
var CHAOS = 0.01

func initialize(seed: int, planet_color: Color, sun_color: Color):
	$tiles.modulate = planet_color
	$Sun/SunPath.set_color(sun_color)
	$procgen.initialize(seed, CHAOS)
	$char.set_physics_process(false)

#func _ready() -> void:
#	appear()
#	initialize(Color(1.0, 0.518, 0.578, 1.0))

func _process(delta: float) -> void:
	if $char.position.y < -256:
		print("char position is:", $char.position.y)
		print("LEAVING THIS PLANET!!!")
		leave()

func appear():
	get_node("../../..").visible = true
	$char.position.y = -128
	
	#idk when to put this line but it fixes a lot of stuff
	$char.velocity = Vector2.DOWN
	$char.set_physics_process(false)
	get_node("../..").scale = Vector2(0.3, 0.3)
	var t = get_tree().create_tween()
	#cute visual effect?
	t.tween_property(get_node("../.."), "scale", Vector2(0.95, 0.95), 2.0)
	await t.finished
	get_node("../..").scale = Vector2.ONE
	$char.set_physics_process(true)
	
	#so we put it down here too lol
	$char.velocity = Vector2.DOWN
	set_process(true)
	

func leave():
	$"../../../../music".on_planet = false
	
	$char.set_physics_process(false)
	$char.position.y = -164
	set_process(false)
	var t = get_tree().create_tween()
	#cute visual effect?
	t.tween_property(get_node("../.."), "modulate:a", 0.0, 0.5)
	await t.finished
	get_node("../../..").visible = false
	get_node("../..").visible = true
	get_node("../..").modulate.a = 1.0
	get_parent().remove_child(self)
