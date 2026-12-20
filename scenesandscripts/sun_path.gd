extends Path2D

var daylight_cycle_distance = 5000
var random_offset = 0

func set_color(color_rgb):
	random_offset = randi_range(0,daylight_cycle_distance)
	
	var gradient = Gradient.new()
	var color_array = PackedColorArray([Color(color_rgb + Color.from_rgba8(50,50,50),1),Color(color_rgb + Color.from_rgba8(30,30,30),1),Color(color_rgb,0)])
	var offsets = PackedFloat32Array([0,0.1,1/sqrt(2)]) 
	
	gradient.set_offsets(offsets)
	gradient.set_colors(color_array)
	
	$PathFollow2D/SunColor.texture.gradient = gradient
	$PathFollow2D/SunColor/PointLight2D.color = color_rgb
	
	$"../../DaylightBg/ColorRect".color = color_rgb

#var current_time_ratio = 0

func _process(_delta: float) -> void:
	var current_time_ratio = float((int($"../../char".position.x) + random_offset) % daylight_cycle_distance) / daylight_cycle_distance
	
	#current_time_ratio += 0.001
	#current_time_ratio = current_time_ratio - floor(current_time_ratio)
	
	if current_time_ratio < 0.25:
		var bright_percent = current_time_ratio / 0.25
		var true_brightness = max(bright_percent - 0.5,0)
		$PathFollow2D/SunColor.self_modulate = Color(1,1,1,true_brightness)
		$PathFollow2D/SunColor/PointLight2D.energy = true_brightness
		$"../../DaylightBg/ColorRect".modulate = Color(1,1,1,true_brightness / 1.6)
		
		$PathFollow2D.progress_ratio = 0
	elif current_time_ratio < 0.75:
		var sunrise_progress = ((current_time_ratio - 0.25) / 0.5)
		$PathFollow2D.progress_ratio = sunrise_progress
		
		var bright_percent = 1 - (abs(0.5 - current_time_ratio) * 2)
		$PathFollow2D/SunColor.self_modulate = Color(1,1,1,bright_percent)
		$PathFollow2D/SunColor/PointLight2D.energy = bright_percent
		$"../../DaylightBg/ColorRect".modulate = Color(1,1,1,bright_percent / 1.6)
	else:
		var bright_percent = 1 - ((current_time_ratio - 0.75) / 0.25)
		var true_brightness = max(bright_percent - 0.5,0)
		$PathFollow2D/SunColor.self_modulate = Color(1,1,1,true_brightness)
		$PathFollow2D/SunColor/PointLight2D.energy = true_brightness
		$"../../DaylightBg/ColorRect".modulate = Color(1,1,1,true_brightness / 1.6)
		
		$PathFollow2D.progress_ratio = 1
	
