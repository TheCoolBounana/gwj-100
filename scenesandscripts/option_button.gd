extends Control

func _clicked():
	get_parent().visible = false
	$"../../OptionsMenu/CanvasLayer".visible = true
	$"../../OptionsMenu".set_is_title(false)
	get_tree().paused = true

func _back_clicked():
	get_parent().visible = true
	$"../../OptionsMenu/CanvasLayer".visible = false
	get_tree().paused = false
