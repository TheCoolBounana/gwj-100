extends Control

signal back_pressed
signal back_pressed_on_title

var is_title_screen = false

var music_index = AudioServer.get_bus_index("Music")
var sfx_index = AudioServer.get_bus_index("SFX")

const VOLUME_DB_RANGE = 30.0 # will go from -x to 0

func enable(is_title):
	$CanvasLayer.visible = true
	$"../music".in_game_menu = true
	
	is_title_screen = is_title
	
	if is_title:
		$CanvasLayer/MarginContainer/VBoxContainer/BackButton.set_text("Back")
		$CanvasLayer/MarginContainer/VBoxContainer/CustomSeed.visible = true
		$CanvasLayer/MarginContainer/VBoxContainer/RestartButton.visible = false
	else:
		$CanvasLayer/MarginContainer/VBoxContainer/BackButton.set_text("Resume")
		$CanvasLayer/MarginContainer/VBoxContainer/CustomSeed.visible = false
		$CanvasLayer/MarginContainer/VBoxContainer/RestartButton.visible = true
	
func disable():
	$CanvasLayer.visible = false
	$"../music".in_game_menu = false

func set_volume(index,slider_value):
	var volume = (-VOLUME_DB_RANGE + (slider_value * VOLUME_DB_RANGE/100))
	
	if volume == -VOLUME_DB_RANGE:
		volume = -80.0
	
	AudioServer.set_bus_volume_db(index, volume)

func _volume_dragged(value):
	set_volume(music_index, value)
		
func _sfx_volume_dragged(value):
	set_volume(sfx_index, value)
		
func _back_pressed():
	var custom_seed_text = $CanvasLayer/MarginContainer/VBoxContainer/CustomSeed/LineEdit.text
	var custom_seed_int = int(custom_seed_text)
	
	if custom_seed_text == "":
		custom_seed_int = null
	elif custom_seed_int == 0 and custom_seed_text != "":
		custom_seed_int = custom_seed_text.hash()
	
	$"..".setting_custom_seed = custom_seed_int
	
	if is_title_screen:
		back_pressed_on_title.emit()
	else:
		back_pressed.emit()
		
func _restart_pressed():
	get_tree().paused = false
	await get_parent().fade_transition(true,0.5)
	get_tree().reload_current_scene()
		
func _ready():
	$CanvasLayer.visible = false
	
	var music_volume = AudioServer.get_bus_volume_db(music_index)
	var sfx_volume = AudioServer.get_bus_volume_db(sfx_index)
	$CanvasLayer/MarginContainer/VBoxContainer/MusicVolume/HSlider.value = (music_volume + VOLUME_DB_RANGE) / (VOLUME_DB_RANGE/100)
	$CanvasLayer/MarginContainer/VBoxContainer/SFXVolume/HSlider.value = (sfx_volume + VOLUME_DB_RANGE) / (VOLUME_DB_RANGE/100)
	
