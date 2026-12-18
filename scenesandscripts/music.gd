extends Node

var near_star = false
var on_planet = false
var has_jetpack = false
var is_boosting = false

@onready var c = get_node("../char")

func _process(d: float) -> void:
	near_star = c.mus_is_near_star
	has_jetpack = c.has_jetpack
	is_boosting = c.jetpack_is_boosting
	
	if !has_jetpack:
		fade(d, $"01", -60.0)
		fade(d, $"03", -60.0)
		fade(d, $"04", -60.0)
		
		fade(d, $"02", 20.0)
	else:
		fade(d, $"01", 60.0)
		
		if is_boosting:
			fade(d, $"04", 200.0)
		else:
			var char_speed = abs(c.velocity.length())
			var fade_factor = -clamp(23 - (char_speed / 10), 1, 10) # the slower the player is moving, the faster it fades out
			fade(d, $"04", fade_factor)
		
		fade(d, $"02", 20.0)
	
	
	if near_star:
		fade(d, $"03", 180.0)
		fade(d, $"02", -120.0)
	else:
		fade(d, $"03", -120.0)


func fade(delta: float, who: AudioStreamPlayer, how_much: float, maximum: float=0.0, minimum: float=-80.0):
	if who.volume_db > maximum:
		who.volume_db = maximum
		return
	if who.volume_db < minimum:
		who.volume_db = minimum
		return
	
	who.volume_db += how_much * delta
	
