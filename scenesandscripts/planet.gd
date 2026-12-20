extends Attractable

var orbit_center: Vector2 = Vector2.ZERO #please be editable from the other script
var orbit_radius: int = 0
var orbit_speed = 0.05 # positive values go clockwise, negative go counterclockwise
var color = Color(1, 1, 1, 1)
var sun_color = Color(1, 1, 1, 1)

@onready var platformer_container = get_node_or_null("../../../platformer/platformercontainer/viewport")
@onready var platformer = preload("res://scenesandscripts/platformer.tscn")

var SEED = 0
var CHAOS = 0.02

func initialize(planet_radius: int, atmosphere_radius: int, texture_name: String, color_rgb: Color, random_seed: int, s_color: Color):
	mass = planet_radius * 0.5
	$CollisionShape2D.shape.radius = planet_radius
	
	$AtmosphereLayer.texture.width = atmosphere_radius * 2
	$AtmosphereLayer.texture.height = atmosphere_radius * 2
	
	var gradient = Gradient.new()
	
	# it seems like circular gradients take 0 from center and 1 from the corner
	# a point at the orthogonal edges is therefore at 1/sqrt2
	const weird_scaling_factor = 1/sqrt(2)
	var size_ratio = ((atmosphere_radius as float - planet_radius) / atmosphere_radius as float)*weird_scaling_factor
	
	var color_array = PackedColorArray([Color(color_rgb,0.1),Color(color_rgb,0.3),Color(color_rgb,0.4),Color(color_rgb,0)])
	var offsets = PackedFloat32Array([0,size_ratio - 0.01,size_ratio,weird_scaling_factor])
	
	color = color_rgb
	sun_color = s_color
	$sprite.modulate = color_rgb
	
	gradient.set_offsets(offsets)
	gradient.set_colors(color_array)
	
	$AtmosphereLayer.texture.gradient = gradient
	
	var new_texture = load("res://sprites/planettextures/" + texture_name)
	$sprite.texture = new_texture
	
	var texture_size = $sprite.texture.get_size()
	$sprite.scale = Vector2(planet_radius / texture_size.x, planet_radius / texture_size.y) * 2

	var rng = RandomNumberGenerator.new()
	rng.seed = random_seed
	
	CHAOS = rng.randf() * 0.05
	
	SEED = random_seed
	
	var relative_pos = orbit_center - position
	var velocity_vector = Vector2(relative_pos.y,-relative_pos.x).normalized() * orbit_radius * orbit_speed
	velocity = velocity_vector

func generate_platformer_world():
	if platformer is PackedScene:
		platformer = platformer.instantiate()

		platformer.CHAOS = CHAOS
		platformer.planet_mass = mass
		
		platformer.initialize(SEED, color, sun_color)

func load_platformer_world():
	platformer_container.call_deferred("add_child", platformer)
	while not platformer.is_inside_tree():
		await get_tree().physics_frame
	platformer.appear()

func _physics_process(_delta: float) -> void:
	for body in $attraction_radius.get_overlapping_bodies():
		if body is Attractable and body != self and body.get_parent() == get_parent():
			velocity += get_attraction_velocity_to(body) * orbit_speed
	
	move_and_slide()
