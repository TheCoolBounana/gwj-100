extends attractable


var boosting = false

var friction = 0.8

func _process(_delta: float) -> void:
	velocity *= friction
	
	
	
	move_and_slide()
	
