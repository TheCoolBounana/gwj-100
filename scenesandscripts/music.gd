extends Node

var near_star = false
var on_planet = false
var has_jetpack = false
var is_boosting = false

var char_node = null
var in_main_menu = true
var in_death_screen = false
var in_game_menu = false # pause menu/options menu etc

func _ready():
	in_main_menu = true

func _process(d: float) -> void:
	if in_main_menu == true:
		fade(0.1, $"02", 60.0)
		
		fade(0.1, $"01", -60.0)
		fade(0.1, $"03", -60.0)
		fade(0.1, $"04", -60.0)
	elif in_death_screen == true:
		fade(0.1, $"03", 60.0, -5.0)
		
		fade(0.1, $"01", -5.0)
		fade(0.1, $"02", -5.0)
		fade(0.1, $"04", -5.0)
	elif in_game_menu == true:
		pass
	elif on_planet == true and char_node:
		has_jetpack = char_node.has_jetpack
		fade(d, $"03", -60.0)
		
		if !has_jetpack:
			fade(d, $"01", -20.0)
			fade(d, $"04", -10.0)
			fade(d, $"02", 10.0)
		else:
			fade(d, $"01", 20.0)
			fade(d, $"04", 10.0)
			fade(d, $"02", -10.0)
	elif on_planet == false and char_node:
		near_star = char_node.mus_is_near_star
		has_jetpack = char_node.has_jetpack
		is_boosting = char_node.jetpack_is_boosting
		
		if !has_jetpack:
			fade(d, $"01", -60.0)
			fade(d, $"03", -60.0)
			fade(d, $"04", -60.0)
			
			fade(d, $"02", 20.0)
		else:
			fade(d, $"01", 60.0)
			
			if is_boosting:
				fade(d, $"04", 60.0)
				fade(d, $"02", -10.0)
			else:
				var char_speed = abs(char_node.velocity.length())
				var fade_factor = clamp(23 - (char_speed / 10), 1, 10) # the slower the player is moving, the faster it fades out
				fade(d, $"04", -fade_factor)
				fade(d, $"02", 20.0)
		
		if near_star:
			fade(d, $"03", 180.0, -5.0)
			fade(d, $"02", -120.0)
		else:
			fade(d, $"03", -120.0)
		
	else:
		char_node = get_node_or_null("../char")


func fade(delta: float, who: AudioStreamPlayer, how_much: float, maximum: float=0.0, minimum: float=-80.0):
	if who.volume_db > maximum:
		who.volume_db = maximum
		return
	if who.volume_db < minimum:
		who.volume_db = minimum
		return
	
	who.volume_db += how_much * delta
	
