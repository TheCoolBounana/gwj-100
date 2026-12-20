extends Node2D

########## generation constants ##############

const NORMAL_SETTINGS = {
	STAR_RADIUS_MIN = 150,
	STAR_RADIUS_MAX = 250,
	STAR_ATMOSPHERE_MIN = 50, #unlike star.gd, this does not take into account the radius of the star itself
	STAR_ATMOSPHERE_MAX = 150,

	PLANET_RADIUS_MIN = 32,
	PLANET_RADIUS_MAX = 96,
	PLANET_ATMOSPHERE_MIN = 20,
	PLANET_ATMOSPHERE_MAX = 80,
	PLANET_ORBIT_GAP_MIN = 250,
	PLANET_ORBIT_GAP_MAX = 350,

	ORBIT_SPEED_MIN = 40,
	ORBIT_SPEED_MAX = 150,

	COUNTERCLOCKWISE_ORBIT_CHANCE = 0.25,
}

const SMALL_SETTINGS = {
	STAR_RADIUS_MIN = 25,
	STAR_RADIUS_MAX = 35,
	STAR_ATMOSPHERE_MIN = 15,
	STAR_ATMOSPHERE_MAX = 25,

	PLANET_RADIUS_MIN = 10,
	PLANET_RADIUS_MAX = 20,
	PLANET_ATMOSPHERE_MIN = 5,
	PLANET_ATMOSPHERE_MAX = 15,
	PLANET_ORBIT_GAP_MIN = 0,
	PLANET_ORBIT_GAP_MAX = 50,

	ORBIT_SPEED_MIN = 40,
	ORBIT_SPEED_MAX = 150,

	COUNTERCLOCKWISE_ORBIT_CHANCE = 0,
}

const PLANET_TEXTURE_AMT = 9

const STAR_COLORS = [
	Color(0.757, 0.79, 0.395, 1.0),
	Color(0.224, 0.7, 0.414, 1.0),
	Color(0.185, 0.564, 0.74, 1.0),
	Color(0.97, 0.241, 0.175, 1.0),
	Color(0.66, 0.521, 0.066, 1.0),
	Color(0.77, 0.743, 0.655, 1.0)
]

##############################################

var star_scene = preload("res://scenesandscripts/star.tscn")
var planet_scene = preload("res://scenesandscripts/planet.tscn")

func spawn_solar_system(star_pos: Vector2, number_planets: int, max_size: int, random_seed: int, is_title_screen: bool):
	var s = NORMAL_SETTINGS
	
	if is_title_screen:
		s = SMALL_SETTINGS
	
	var rng = RandomNumberGenerator.new()
	rng.seed = random_seed
	
	var star = star_scene.instantiate()
	star.position = star_pos
	
	var star_radius = rng.randi_range(s.STAR_RADIUS_MIN,s.STAR_RADIUS_MAX)
	var star_atmosphere_radius = star_radius + rng.randi_range(s.STAR_ATMOSPHERE_MIN,s.STAR_ATMOSPHERE_MAX)
	var star_color = STAR_COLORS[rng.randi_range(0,len(STAR_COLORS) - 1)]
	
	star.initialize(star_radius,star_atmosphere_radius,star_color)
	
	add_child(star)
	
	var current_orbit_radius = star_radius * 2
	
	for i in number_planets: 
		current_orbit_radius += rng.randi_range(s.PLANET_ORBIT_GAP_MIN,s.PLANET_ORBIT_GAP_MAX)
		
		if current_orbit_radius > max_size:
			if is_title_screen:
				# spawns planets all around
				current_orbit_radius -= rng.randi_range(s.PLANET_ORBIT_GAP_MIN,s.PLANET_ORBIT_GAP_MAX) * number_planets
			else:
				break
		
		var planet = planet_scene.instantiate()
		
		var planet_radius = rng.randi_range(s.PLANET_RADIUS_MIN,s.PLANET_RADIUS_MAX)
		var planet_atmosphere_radius = planet_radius + rng.randi_range(s.PLANET_ATMOSPHERE_MIN,s.PLANET_ATMOSPHERE_MAX)
		var planet_sprite = "%s.png" % (rng.randi() % PLANET_TEXTURE_AMT)
		var planet_color = Color.from_hsv(rng.randf(), rng.randf() * 0.5 + 0.25, rng.randf() * 0.25 + 0.75)
		
		var orbit_speed = rng.randi_range(s.ORBIT_SPEED_MIN,s.ORBIT_SPEED_MAX)
		if rng.randf() < s.COUNTERCLOCKWISE_ORBIT_CHANCE:
			orbit_speed = -orbit_speed
		
		planet.orbit_center = star_pos
		planet.orbit_radius = current_orbit_radius # orbit_radius
		#planet.orbit_speed = orbit_speed
		
		if is_title_screen:
			# main menu system, spawn around 1-3 planets in the visible quadrant, others away so no collision
			planet.position = star_pos + Vector2.from_angle((i*PI/4) + randf() - 0.5) * current_orbit_radius
		else:
			# place the planets at a random angle
			planet.position = star_pos + Vector2.from_angle(rng.randf() * TAU) * current_orbit_radius
		
		planet.initialize(planet_radius,planet_atmosphere_radius,planet_sprite,planet_color,random_seed,star_color)
		add_child(planet)

func _ready():
	pass
	#spawn_solar_system(Vector2(500,500),10)
