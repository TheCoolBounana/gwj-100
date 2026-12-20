extends Control


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		if get_tree().paused:
			_back_clicked()
		elif !get_tree().paused:
			_clicked()


func _clicked():
	$AudioStreamPlayer2D.play()
	get_parent().visible = false
	$"../../OptionsMenu/".enable(false)
	get_tree().paused = true

func _back_clicked():
	get_parent().visible = true
	$"../../OptionsMenu/".disable()
	get_tree().paused = false
