extends Node2D


var SEED = 0

var rng = RandomNumberGenerator.new()

var planet_mass = 32

func initialize():
	$procgen.initialize(SEED)

func _ready() -> void:
	initialize()
