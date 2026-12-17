extends Attractable


var boosting = false

var friction = 0.99

var lil_boost_chance = 0.0025

var dir = Vector2.UP
var lerp_to = Vector2.UP
var accel = 4
var speed = 24

func _process(_delta: float) -> void:
	
	$fx/lights.visible = boosting
	$fx/Lparticles.emitting = boosting
	$fx/Rparticles.emitting = boosting
	
	rotation = dir.angle() + PI/2.0
	
	dir = Vector2.from_angle(lerp_angle(dir.angle(), lerp_to.angle(), 0.03))
	
	if boosting:
		$jetpack.play("fire")
		#velocity += dir * accel
	else:
		$jetpack.play("normal")
	
	velocity *= friction
	
	
	if randf() < lil_boost_chance and !boosting:
		lil_boost()
	
	move_and_slide()
	

func lil_boost():
	boosting = true
	velocity += dir * speed
	lerp_to = Vector2(randf()-0.5, randf()-0.5).normalized()
	await get_tree().create_timer(randf()*0.5).timeout
	boosting = false
