extends Attractable

# todo: kill player
var atmosphere_multi = 4
var star_color = Color()

func initialize(star_radius: int, atmosphere_radius: int, color_rgb: Color):
	star_color = color_rgb
	
	mass = star_radius * 20000
	$CollisionShape2D.shape.radius = star_radius - 6
	#doing the - 6 just to give some leeway to player
	#the collision is a bit harsh otherwise
	
	$AtmosphereLayer.scale = Vector2.ONE * atmosphere_radius * 2 * atmosphere_multi/$AtmosphereLayer.texture.width
	#$AtmosphereLayer.texture.height = atmosphere_radius * 2
	
	$CoreLayer.texture.width = star_radius * 2
	$CoreLayer.texture.height = star_radius * 2
	
	# it seems like circular gradients take 0 from center and 1 from the corner
	# a point at the orthogonal edges is therefore at 1/sqrt2
	const weird_scaling_factor = 1/sqrt(2)
	
	# for the outer atmosphere glow
	var gradient = Gradient.new()
	var size_ratio = ((atmosphere_radius as float - star_radius) / atmosphere_radius as float) * weird_scaling_factor
	
	var color_array = PackedColorArray([Color(color_rgb,0.5),Color(color_rgb,0.2),Color(color_rgb,0)])
	var offsets = PackedFloat32Array([0,size_ratio,weird_scaling_factor]) 
	
	gradient.set_offsets(offsets)
	gradient.set_colors(color_array)
	
	$AtmosphereLayer.texture.gradient = gradient
	
	# for the gradient that makes up the core of the star
	var core_gradient = Gradient.new()
	
	var core_color_array = PackedColorArray([Color(color_rgb,1),Color(color_rgb,1),Color(color_rgb,0)])
	var core_offsets = PackedFloat32Array([0,weird_scaling_factor - 0.05,weird_scaling_factor]) 
	
	core_gradient.set_offsets(core_offsets)
	core_gradient.set_colors(core_color_array)
	
	$CoreLayer.texture.gradient = core_gradient
	
func _ready():
	#transform = Transform2D(0,Vector2(200,200))
	#initialize(200,400,Color.SADDLE_BROWN)
	pass
