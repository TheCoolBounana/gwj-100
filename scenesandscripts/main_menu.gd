extends Control

signal start_clicked

var options_scene = preload("res://scenesandscripts/options_menu.tscn")

func _on_start_clicked():
	start_clicked.emit()
	
func _on_options_clicked():
	$"../OptionsMenu/CanvasLayer".visible = true
	$"../OptionsMenu".set_is_title(true)
	visible = false
	
func _on_options_back_clicked():
	$"../OptionsMenu/CanvasLayer".visible = false
	visible = true
	
func _on_credits_clicked():
	$TitleScreen.visible = false
	$CreditsScreen.visible = true
	
func _on_credits_back_clicked():
	$TitleScreen.visible = true
	$CreditsScreen.visible = false
