extends Control

signal back_pressed
signal back_pressed_on_title

var is_title_screen = false

var music_index = AudioServer.get_bus_index("Music")
var sfx_index = AudioServer.get_bus_index("SFX")

func enable(is_title):
	$CanvasLayer.visible = true
	$"../music".in_game_menu = true
	
	is_title_screen = is_title
	
	if is_title:
		$CanvasLayer/MarginContainer/VBoxContainer/BackButton.set_text("Back")
		$CanvasLayer/MarginContainer/VBoxContainer/CustomSeed.visible = true
	else:
		$CanvasLayer/MarginContainer/VBoxContainer/BackButton.set_text("Resume")
		$CanvasLayer/MarginContainer/VBoxContainer/CustomSeed.visible = false
	
func disable():
	$CanvasLayer.visible = false
	$"../music".in_game_menu = false

func _volume_dragged(value):
	AudioServer.set_bus_volume_db(music_index, (-80 + (value * 0.8)))
		
func _sfx_volume_dragged(value):
	AudioServer.set_bus_volume_db(sfx_index, (-80 + (value * 0.8)))
		
func _back_pressed():
	var custom_seed_text = $CanvasLayer/MarginContainer/VBoxContainer/CustomSeed/LineEdit.text
	var custom_seed_int = int(custom_seed_text)
	
	if custom_seed_int == 0:
		custom_seed_int = custom_seed_text.hash()
	
	$"..".setting_custom_seed = custom_seed_int
	
	if is_title_screen:
		back_pressed_on_title.emit()
	else:
		back_pressed.emit()
		
func _ready():
	$CanvasLayer.visible = false
	
	var music_volume = AudioServer.get_bus_volume_db(music_index)
	var sfx_volume = AudioServer.get_bus_volume_db(sfx_index)
	$CanvasLayer/MarginContainer/VBoxContainer/MusicVolume/HSlider.value = (music_volume + 80) / 0.8
	$CanvasLayer/MarginContainer/VBoxContainer/SFXVolume/HSlider.value = (sfx_volume + 80) / 0.8
	
