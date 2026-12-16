extends CharacterBody2D

func initialize(planet_size: int, atmosphere_size: int, texture_name: String, color_rgb: Color):
		$AtmosphereGlow.texture.width = atmosphere_size
		$AtmosphereGlow.texture.height = atmosphere_size
		
		var gradient = Gradient.new()
		
		# it seems like circular gradients take 0 from center and 1 from the corner
		# a point at the orthogonal edges is therefore at 1/sqrt2
		const weird_scaling_factor = 1/sqrt(2)
		var size_ratio = ((atmosphere_size as float - planet_size) / atmosphere_size as float) * weird_scaling_factor
		
		var color_array = PackedColorArray([Color(0,0,0),Color(0,0,0),Color(color_rgb,0.2),Color(color_rgb,0)])
		var offsets = PackedFloat32Array([0,size_ratio - 0.01,size_ratio,weird_scaling_factor]) 
		
		gradient.set_offsets(offsets)
		gradient.set_colors(color_array)
		
		$AtmosphereGlow.texture.gradient = gradient
		
		var new_texture = load("res://sprites/planettextures/" + texture_name)
		$Sprite2D.texture = new_texture
		
		$CollisionShape2D.shape.radius = planet_size
		
		var texture_size = $Sprite2D.texture.get_size()
		$Sprite2D.scale = Vector2(planet_size / texture_size.x, planet_size / texture_size.y)
		
func _ready():
	pass
	#transform = Transform2D(0,Vector2(200,200))
	#initialize(200,400,"colorless_test_planet_texture.png",Color.SADDLE_BROWN)
