extends Control

func _clicked():
	$AudioStreamPlayer2D.play()
	get_parent().visible = false
	$"../../OptionsMenu/".enable(false)
	get_tree().paused = true

func _back_clicked():
	get_parent().visible = true
	$"../../OptionsMenu/".disable()
	get_tree().paused = false
