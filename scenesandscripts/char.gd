extends attractable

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

var rng = RandomNumberGenerator.new()

func _ready() -> void:
	mass = 0.5

func _physics_process(_delta: float) -> void:
	
	input_dir = Input.get_vector(
		"left", "right",
		"up", "down"
	)
	
	if input_dir != Vector2.ZERO:
		dir = Vector2.from_angle(lerp_angle(dir.angle(), input_dir.angle(), dir_smoothing_weight))
	
	$sprite.rotation = dir.angle() + PI/2.0
	
	
	#Physics vvvv
	#attraction to planets and stuff
	for body in $attraction_radius.get_overlapping_bodies():
		if body is attractable and body != self:
			print("char is hitting", body.name)
			velocity += get_attraction_velocity_to(body)
	
	#movement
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
	
	#throwing the jetpack lol
	if Input.is_action_just_pressed("throw"):
		if has_jetpack:
			has_jetpack = false
			
	
	$sprite/fx/lights.visible = jetpack_is_boosting
	$sprite/fx/Lparticles.emitting = jetpack_is_boosting
	$sprite/fx/Rparticles.emitting = jetpack_is_boosting
	
	$sprite/jetpack.visible = has_jetpack
	
	
	
	#Animation vvvv
	if has_jetpack:
		if input_dir != Vector2.ZERO:
			if $sprite.animation != "to_fly":
				$sprite.play("to_fly")
			if $sprite.frame == 0:
				$sprite.playing = true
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
