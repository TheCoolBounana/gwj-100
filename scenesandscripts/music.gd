extends Node

var near_star = false
var on_planet = false
var has_jetpack = false

@onready var c = get_node("../char")

func _process(d: float) -> void:
	near_star = c.mus_is_near_star
	
	
	
	if near_star:
		fade(d, $"03", 180.0)
	else:
		fade(d, $"03", -120.0)


func fade(delta: float, who: AudioStreamPlayer, how_much: float, maximum: float=0.0):
	if who.volume_db > maximum:
		who.volume_db = maximum
		return
	if who.volume_db < -80.0:
		who.volume_db = -80.0
		return
	
	who.volume_db += how_much * delta
	
