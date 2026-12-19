extends Node

var seed = 500

const USE_RANDOM_SEED = true
const STATIC_SEED = 500

const SOLAR_SYSTEM_MAX_SIZE = 2000
const CHUNK_SIZE = 2000
const SPAWN_EXCLUSION_RADIUS = 500

const PLANET_COUNT_MIN = 2
const PLANET_COUNT_MAX = 4

var solar_system_scene = preload("res://scenesandscripts/solar_system.tscn")

var enable_generation = false

var generated_chunks = {}
var generated_chunk_nodes = {}

func generate_chunk(x_chunk_coord: int, y_chunk_coord: int):
	#print("GENERATING CHUNK: %s" % Vector2(x_chunk_coord, y_chunk_coord))
	
	var chunk_rng = RandomNumberGenerator.new()
	var chunk_seed = seed + x_chunk_coord * 1293 + y_chunk_coord * 6472
	
	chunk_rng.seed = chunk_seed
	
	var planet_pos_x = chunk_rng.randi_range(0,CHUNK_SIZE)
	var planet_pos_y = chunk_rng.randi_range(0,CHUNK_SIZE)
	var number_planets = chunk_rng.randi_range(PLANET_COUNT_MIN,PLANET_COUNT_MAX)
	
	var chunk_coord = Vector2(x_chunk_coord,y_chunk_coord)
	var chunk_abs_pos = chunk_coord * CHUNK_SIZE
	
	var chunk_solarsystem_pos = Vector2(planet_pos_x, planet_pos_y)
	var solarsystem_abs_pos = chunk_abs_pos + chunk_solarsystem_pos
	var can_generate = true
	
	for i in 3:
		for j in 3:
			var x = i - 1
			var y = j - 1
			
			if i != 0 or j != 0:
				var coords = Vector2(x+x_chunk_coord,y+y_chunk_coord)
				
				if generated_chunks.has(coords) and generated_chunks[coords] != null:
					var this_chunk_star_pos = generated_chunks[coords]
					
					if abs((this_chunk_star_pos - solarsystem_abs_pos).length()) <= SOLAR_SYSTEM_MAX_SIZE * 3:
						#print("can't gnerate cuz chunk %s has a system too close!" % coords)
						can_generate = false
						break
				elif abs((solarsystem_abs_pos - Vector2.ZERO)).length() <= SPAWN_EXCLUSION_RADIUS:
					can_generate = false
					break
	
	if can_generate:
		var solar_system = solar_system_scene.instantiate()
		solar_system.spawn_solar_system(solarsystem_abs_pos,number_planets,SOLAR_SYSTEM_MAX_SIZE,chunk_seed,false)
		add_child(solar_system, true)
		
		#print("	generated a solar system at: %s" % solarsystem_abs_pos)
	
		generated_chunks[chunk_coord] = solarsystem_abs_pos
		generated_chunk_nodes[chunk_coord] = solar_system
	else:
		generated_chunks[chunk_coord] = null
	
func start_generation(custom_seed):
	if not USE_RANDOM_SEED:
		print("using static seed " + str(STATIC_SEED))
		seed = STATIC_SEED
	elif custom_seed:
		print("using custom seed " + str(custom_seed))
		seed = custom_seed
	else:
		var random_seed = randi_range(0,100000)
		print("using random seed " + str(random_seed))
		seed = random_seed
		
	enable_generation = true
	
func stop_generation():
	enable_generation = false
	
func reset_all():
	generated_chunks = {}
	generated_chunk_nodes = {}
	
	for i in get_children():
		i.queue_free()
	
func _process(_delta: float) -> void:
	if enable_generation:
		var player_pos = $"../char".position
		var current_chunk_pos = Vector2(floor(player_pos.x / CHUNK_SIZE), floor(player_pos.y / CHUNK_SIZE))
		
		for i in 3:
			for j in 3:
				var x = i - 1
				var y = j - 1
				
				var target_chunk_pos = current_chunk_pos + Vector2(x, y)
				
				if not generated_chunks.has(target_chunk_pos):
					generate_chunk(target_chunk_pos.x, target_chunk_pos.y)
					
		#despawning faraway chunks (relative chunks -6 and 6)
		
		for i in 13:
			for j in 13:
				var x = i - 6
				var y = j - 6
				
				if abs(x) == 6 or abs(y) == 6:	
					var target_chunk_pos = current_chunk_pos + Vector2(x, y)
					
					if generated_chunks.has(target_chunk_pos) and generated_chunks[target_chunk_pos] != null:
						generated_chunk_nodes[target_chunk_pos].queue_free()
						
						generated_chunks.erase(target_chunk_pos)
						generated_chunk_nodes.erase(target_chunk_pos)
