extends Node2D

var char_scene = preload("res://scenesandscripts/char.tscn")
var jetpack_scene = preload("res://scenesandscripts/jetpack.tscn")
var solar_system_scene = preload("res://scenesandscripts/solar_system.tscn")
var death_screen_scene = preload("res://scenesandscripts/death_screen.tscn")
var tutorial_scene = preload("res://scenesandscripts/tutorial.tscn")

var current_menu_solar_system = null
var start_button_cooldown = false

var setting_custom_seed = null

@onready var camera = $Camera2D

var FADE_COLOR_TRANSPARENT = Color.from_rgba8(20,18,29,0)
var FADE_COLOR_SOLID = Color.from_rgba8(20,18,29,255)

func show_tutorial(pos, root_pos, tutorial_id):
	var new_tutorial = tutorial_scene.instantiate()
	add_child(new_tutorial)
	new_tutorial.show_tutorial(pos, root_pos, tutorial_id)

func fade_transition(enabled, transition_duration):
	if enabled:
		$FadeUI.visible = true
		$FadeUI/ColorRect.color = FADE_COLOR_TRANSPARENT
		get_tree().create_tween().tween_property($FadeUI/ColorRect,"color",FADE_COLOR_SOLID,transition_duration)
	else:
		$FadeUI/ColorRect.color = FADE_COLOR_SOLID
		get_tree().create_tween().tween_property($FadeUI/ColorRect,"color",FADE_COLOR_TRANSPARENT,transition_duration)
		
	await get_tree().create_timer(transition_duration).timeout
	
	if not enabled:
		$FadeUI.visible = false

func start_game():
	if not start_button_cooldown:
		start_button_cooldown = true
		await fade_transition(true,0.5)
		
		$MainMenu.hide()
		$OptionsButton.show()
		$HUD.show()
		
		if current_menu_solar_system:
			current_menu_solar_system.queue_free()
			current_menu_solar_system = null
			
		show_tutorial(Vector2(0,-80),Vector2.ZERO,0)
		show_tutorial(Vector2(-90,-10),Vector2.ZERO,1)
		
		var playerchar = char_scene.instantiate()
		var jetpack = jetpack_scene.instantiate()
		
		jetpack.is_initial_state = true
		jetpack.global_position = Vector2(-25,-25)
		
		add_child(playerchar)
		add_child(jetpack)
		
		camera.reparent(playerchar)
		camera.offset = Vector2.ZERO
		
		$music.in_main_menu = false
		$ProcGen.start_generation(setting_custom_seed)
		$HUD.visible = true
		
		fade_transition(false,0.5)
		start_button_cooldown = false

func main_menu():
	await fade_transition(true,0)
	
	$HUD.hide()
	$OptionsButton.hide()
	$MainMenu.show()
	
	if get_node_or_null("char"):
		$char.queue_free()
	
	var screen_size = $"..".size
	
	if not current_menu_solar_system:
		var menu_system = solar_system_scene.instantiate()
		current_menu_solar_system = menu_system
		
		menu_system.spawn_solar_system(screen_size, 8, 1000, randi(), true)
		
		add_child(menu_system)
		move_child(menu_system,0) # prevents it from going on top of gui
		
	camera.reparent(self)
	camera.offset = screen_size / 2
	
	$music.in_main_menu = true
	$ProcGen.stop_generation()
	
	fade_transition(false,0.5)
	
func game_over(star_color,death_message_id):
	camera.reparent(self)
	
	$death.play()
	$music.in_death_screen = true
	
	var score = int($char.global_position.length())
	$ProcGen.stop_generation()
	$char.queue_free()
	
	var death_screen = death_screen_scene.instantiate()
	
	add_child(death_screen)
	move_child(death_screen,10)
	
	await death_screen.show_death_screen(star_color,death_message_id, score)
	
	$ProcGen.reset_all()

func _ready():
	main_menu()
