extends Node

var noise = FastNoiseLite.new()

const CHUNK_SIZE = 40
var MAX_HEIGHT = 24
var MIN_HEIGHT = 8

var NOISE_LAYERS = 4
var CHAOS = 0.02

var curr_chunk = 0

var chunks = {
	
}

var SEED = 0

@onready var c = get_node("../char")


func initialize(s: int, c: float):
	SEED = s
	CHAOS = c
	
	noise.seed = SEED
	noise.fractal_octaves = NOISE_LAYERS
	noise.frequency = CHAOS
	
	for i in range(-5, 5):
		generate_chunk(i)
		load_chunk(i)


func generate_chunk(id: int):
	if id in chunks:
		return false
		
	print("GENERATING CHUNK", id)
	
	#var rng = RandomNumberGenerator.new()
	
	#rng.seed = 123456789 * id + SEED
	
	var vectors = []
	
	for x in range(CHUNK_SIZE+1):
		vectors.append(Vector2i(x, (MIN_HEIGHT+MAX_HEIGHT)/2.0 + noise.get_noise_1d(id * CHUNK_SIZE + x) * (MAX_HEIGHT - MIN_HEIGHT)))
	
	chunks[id] = vectors
	
	return true

func load_chunk(id: int):
	print("LOADING CHUNK", id)
	
	var cells = []
	
	for vect in chunks[id]:
		for y in range(vect.y):
			var pos = Vector2(id*CHUNK_SIZE + vect.x, 16-y)
			if y > 20:
				get_node("../tiles").set_cell(pos, 0, Vector2i(0, 0), 1)
			else:
				cells.append(pos)
			
	
	get_node("../tiles").set_cells_terrain_connect(cells, 0, 0)
	

func _process(delta: float) -> void:
	var char_chunk = floor(c.position.x/CHUNK_SIZE)
	
	if char_chunk != curr_chunk:
		curr_chunk = char_chunk
		
		for i in 7:
			var load_chunk_offset = i - 4 # -2 to 2
			var chunk_to_load = curr_chunk + load_chunk_offset
			
			#var half_screen_size = $"../..".size.x / 2
			
			
			#ok this works?
			#sorry yifu it seems like we only have to load the chunk if it didnt exist prior
			#since we're not unloading anything i guess
			#ok now we gotta implement aliens... ugh
			
			if generate_chunk(chunk_to_load):
				#var chunk_left_abs_pos = chunk_to_load * CHUNK_SIZE
				#var chunk_right_abs_pos = (chunk_to_load + 1) * CHUNK_SIZE
				
				# i think this line was causing trouble vvv
				#if abs(chunk_left_abs_pos - c.position.x) > half_screen_size and abs(chunk_right_abs_pos - c.position.x) > half_screen_size:
				load_chunk(chunk_to_load)
		
		
