extends CharacterBody2D

##gameplay variables##
var has_jetpack = true
var jetpack_is_boosting = false

##MOVEMENT CONSTANTS##
const jetpack_speed = 120
const jetpack_accel = 2
const normal_speed = 1

##movement variables##
var input_dir = Vector2.ZERO
var dir = Vector2.UP
#var dir_angle = 0
var dir_smoothing_weight = 0.1


func _physics_process(delta: float) -> void:
	
	
	input_dir = Input.get_vector(
		"left", "right",
		"up", "down"
	)
	
	if input_dir != Vector2.ZERO:
		dir = Vector2.from_angle(lerp_angle(dir.angle(), input_dir.angle(), dir_smoothing_weight))
	
	$sprite.rotation = dir.angle() + PI/2.0
	
	#Physics vvvv
	
	if has_jetpack:
		if Input.is_action_pressed("boost"):
			jetpack_is_boosting = true
			$sprite/jetpack.play("fire")
			if velocity != input_dir * jetpack_speed:
				velocity += input_dir * jetpack_accel
		else:
			jetpack_is_boosting = false
			$sprite/jetpack.play("normal")
	else:
		jetpack_is_boosting = false
		if Input.is_action_just_pressed("boost"):
			velocity += input_dir * normal_speed
	
	$sprite/fx/lights.visible = jetpack_is_boosting
	$sprite/fx/Lparticles.emitting = jetpack_is_boosting
	$sprite/fx/Rparticles.emitting = jetpack_is_boosting
	
	$sprite/jetpack.visible = has_jetpack
	
	#Animation vvvv
	if has_jetpack:
		if input_dir != Vector2.ZERO:
			if $sprite.animation != "to_fly":
				$sprite.play("to_fly")
		#else:
		#	if $sprite.animation == "to_fly":
		#		$sprite.play("swim")
	else:
		if input_dir == Vector2.ZERO:
			if $sprite.animation != "to_free":
				$sprite.play("to_free")
		else:
			if $sprite.animation == "to_free":
				$sprite.play("swim")
	
	
	move_and_slide()
