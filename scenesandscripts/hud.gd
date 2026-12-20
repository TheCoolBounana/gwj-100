extends CanvasLayer

var t = null
var animating = false


func _process(delta: float) -> void:
	if $juice.scale < Vector2.ONE:
		$juice.scale *= 1.025
	elif $juice.scale > Vector2.ONE:
		$juice.scale  = Vector2.ONE
		$juice.position.y = 0.0
		$juice.rotation_degrees = 0.0

func set_juice_val(val: float):
	if animating:return
	val = snapped(val, 0.01)
	
	if val > $juice.value:
		animating = true
		while $juice.value < val-0.5:
			$juice.value = lerp($juice.value, val, 0.45)
			if !is_inside_tree():return
			await get_tree().physics_frame
		animating = false
	
	if val < $juice.value:
		$juice.scale = Vector2(0.85, 0.85)
		#$juice.position.y = (randf() * 4 - 1)
	
	#if val == $juice.value:
	#	$juice.scale = Vector2.ONE
	
		if val < 50.0:
			$juice.rotation_degrees = (randf() * 2 - 1) * (50-val)/12.5
	
	print("from val of: ", $juice.value)
	print($juice.scale)
	print("setting to: ", val)
	
	$juice.value = val
