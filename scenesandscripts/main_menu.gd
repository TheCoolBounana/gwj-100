extends Control

signal start_clicked
signal options_clicked

func _on_start_clicked():
	start_clicked.emit()
	
func _on_options_clicked():
	options_clicked.emit()
	
func _on_credits_clicked():
	$TitleScreen.visible = false
	$CreditsScreen.visible = true
	
func _on_credits_back_clicked():
	$TitleScreen.visible = true
	$CreditsScreen.visible = false
