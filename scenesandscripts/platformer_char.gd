extends Attractable

##gameplay consts##
const jetpack_depletion_speed = 2.0

##gameplay vars##
var has_jetpack = true
var jetpack_juice = 100.0

var jetpack_is_boosting = false
var jumping = false
var was_on_floor = false
var jumping_in_air = false

##movement constants##

const jetpack_speed = 120
const jetpack_accel = 2
const jetpack_deccel = 0.99
const normal_speed = 0.25
const normal_speed_boost = 2
const throw_boost = 15
const jump_height = -40

const grav = 9999999

const walk_speed = 48
const walk_accel = 8
const walk_deccel = 0.8
const dir_smoothing_weight = 0.1


var input_dir = Vector2.ZERO
var dir = Vector2.ZERO

func _enter_tree() -> void:
	$AudioListener2D.make_current()

func _physics_process(_delta: float) -> void:
	velocity.y += get_parent().planet_mass * G * grav
	#print("grav:", get_parent().planet_mass * G * 200)
	
	input_dir = Input.get_vector(
		"left", "right",
		"up", "down"
	)
	
	if is_on_floor():
		if !was_on_floor:
			$floor.play()
			$floor.pitch_scale = randf() * 0.25 + 1.25
		was_on_floor = true
		jumping = false
		jumping_in_air = false
		
		$sprite.rotation = 0.0
		velocity.y = 0
		dir = Vector2.UP
		
		if Input.is_action_pressed("boost"):
			$jump.play()
			jumping = true
			jumping_in_air = true
			velocity.y = jump_height
			#print(velocity)
		if input_dir.x == 0:
			velocity.x *= walk_deccel
			$sprite.play("idle")
		elif abs(velocity.x) < walk_speed:
			$sprite.play("walk")
			$sprite.scale.x = sign(input_dir.x)
			velocity.x += input_dir.x * walk_accel
		
	else:
		was_on_floor = false
		#put normal space functionality HERE
		
		if input_dir != Vector2.ZERO:
			dir = Vector2.from_angle(lerp_angle(dir.angle(), input_dir.angle(), dir_smoothing_weight))
		#else:
		#	dir = Vector2.from_angle(lerp_angle(dir.angle(), PI*1.5, dir_smoothing_weight))
		
		$sprite.rotation = dir.angle() + PI/2.0
	
	
	if has_jetpack:
		if Input.is_action_just_pressed("boost") and jetpack_juice <= 0:
			$jetpack_failure.pitch_scale = 0.75 + randf() * 0.25
			$jetpack_failure.play()
			jetpack_is_boosting = true
			await get_tree().create_timer(1.0).timeout
			jetpack_is_boosting = false
			
		elif Input.is_action_pressed("boost") and jetpack_juice > 0 and !jumping:
			jetpack_juice -= jetpack_depletion_speed * _delta
			
			$jetpack_boost.volume_db = -20.0
			$jetpack_boost.pitch_scale = max(abs(velocity.x), abs(velocity.y))/jetpack_speed / 0.5 + 0.5
			
			jetpack_is_boosting = true
			$sprite/jetpack.play("fire")
			if $sprite.animation == "walk":
				$sprite/jetpack.play("side_fire")
			if input_dir == Vector2.ZERO:
				input_dir = Vector2.UP
			velocity += (input_dir) * jetpack_accel
			
			if velocity.length() > jetpack_speed:
				velocity.x *= jetpack_deccel
				#print("we are jetpack boosting!")
				#print(velocity)
		else:
			if !Input.is_action_pressed("boost"):
				jumping = false
			jetpack_is_boosting = false
			
			$jetpack_boost.volume_db -= _delta * 80.0
			$sprite/jetpack.play("normal")
			
			if $sprite.animation == "walk":
				$sprite/jetpack.play("side_normal")
	else:
		jetpack_is_boosting = false
		$jetpack_boost.volume_db -= _delta * 80.0
		if Input.is_action_just_pressed("boost"):
			$wiggle.play()
			$wiggle.pitch_scale = randf() + 3.0
			velocity += input_dir * normal_speed_boost
		if Input.is_action_pressed("boost"):
			velocity += input_dir * normal_speed
				
				
	if jumping_in_air and not jetpack_is_boosting:
		velocity += input_dir * normal_speed
	
	#throwing the jetpack lol its the same code somehow
	if Input.is_action_just_pressed("throw"):
		if has_jetpack:
			has_jetpack = false
			var n_jetpack = preload("res://scenesandscripts/jetpack.tscn").instantiate()
			
			get_parent().add_child(n_jetpack, true)
			n_jetpack.global_position = global_position + input_dir * throw_boost
			n_jetpack.velocity = input_dir * throw_boost + velocity
			n_jetpack.juice = jetpack_juice
			
			velocity -= n_jetpack.velocity
			
	
	
	$sprite/fx/lights.visible = jetpack_is_boosting
	$sprite/fx/Lparticles.emitting = jetpack_is_boosting
	$sprite/fx/Rparticles.emitting = jetpack_is_boosting
	
	$sprite/jetpack.visible = has_jetpack
	
	$sprite/jetpack/jetpack_straps.visible = not $sprite.animation == "walk"
	
	if is_on_floor():
		pass
	elif has_jetpack:
		$sprite.play("idle")
	else:
		if input_dir == Vector2.ZERO:
			$sprite.play("idle")
		else:
			if $sprite.animation != "swim":
				$sprite.play("swim")
	
	#print(velocity)
	move_and_slide()


func _on_sprite_frame_changed() -> void:
	if $sprite.animation == "walk" and $sprite.frame in [0, 2]:
		$step.play()
