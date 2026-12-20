extends Attractable

##gameplay constants##
const jetpack_depletion_speed = 2.0

##gameplay variables##
var jetpack_juice = 100.0
var has_jetpack = false
var jetpack_is_boosting = false

##MOVEMENT CONSTANTS##
const jetpack_speed = 240
const jetpack_accel = 2
const jetpack_deccel = 0.99
const normal_speed = 0.25
const normal_speed_boost = 2
const throw_boost = 32

##movement variables##
var input_dir = Vector2.ZERO
var dir = Vector2.UP
#var dir_angle = 0
var dir_smoothing_weight = 0.1

#music variables vvv
var mus_is_near_star = false

var platformer_scene_loaded = false
var in_platformer_mode = false
var our_planet = null
var platformer_char = null



func _ready() -> void:
	mass = 0.5

func _physics_process(_delta: float) -> void:
	get_node("../HUD").set_juice_val(jetpack_juice)
	get_node("../HUD/juice").visible = has_jetpack
	
	if in_platformer_mode:
		global_position = our_planet.global_position
		jetpack_is_boosting = false
		$jetpack_boost.volume_db = -80.0
		
		if platformer_char and !platformer_char.is_inside_tree() and platformer_scene_loaded:
			#^^^ planet exiting clause
			in_platformer_mode = false
			platformer_scene_loaded = false
			our_planet = null
			platformer_char = null
			
			#reset velocity on planet exit
			velocity = Vector2.ZERO
			$AudioListener2D.make_current()
			get_node("../exit_planet").play()
			
			
		elif platformer_char:
			has_jetpack = platformer_char.has_jetpack
			jetpack_juice = platformer_char.jetpack_juice
		
		return
	
	input_dir = Input.get_vector(
		"left", "right",
		"up", "down"
	)
	
	if input_dir != Vector2.ZERO:
		dir = Vector2.from_angle(lerp_angle(dir.angle(), input_dir.angle(), dir_smoothing_weight))
	
	$sprite.rotation = dir.angle() + PI/2.0
	
	
	#Physics vvvv
	#attraction to planets and stuff
	mus_is_near_star = false
	for body in $attraction_radius.get_overlapping_bodies():
		if body is Attractable and body != self:
			if body.is_in_group("star"):
				#print("near a star!")
				mus_is_near_star = true
			#print("char is hitting", body.name)
			velocity += get_attraction_velocity_to(body)
	
	#movement
	if has_jetpack:
		if Input.is_action_just_pressed("boost") and jetpack_juice <= 0:
			jetpack_juice = -1
			$jetpack_failure.pitch_scale = 0.75 + randf() * 0.25
			$jetpack_failure.play()
			jetpack_is_boosting = true
			await get_tree().create_timer(1.0).timeout
			jetpack_is_boosting = false
			jetpack_juice = 0.0
			
		elif Input.is_action_pressed("boost") and jetpack_juice > 0:
			jetpack_juice -= jetpack_depletion_speed * _delta
			
			$jetpack_boost.volume_db = -20.0
			$jetpack_boost.pitch_scale = max(abs(velocity.x), abs(velocity.y))/jetpack_speed / 0.5 + 0.5
			
			jetpack_is_boosting = true
			$sprite/jetpack.play("fire")
			velocity += (input_dir) * jetpack_accel
			#
			if velocity.length() > jetpack_speed:
				velocity *= jetpack_deccel
		else:
			jetpack_is_boosting = false
			
			$jetpack_boost.volume_db -= _delta * 80.0
			$sprite/jetpack.play("normal")
	else:
		jetpack_is_boosting = false
		$jetpack_boost.volume_db -= _delta * 80.0
		if Input.is_action_just_pressed("boost"):
			$wiggle.play()
			$wiggle.pitch_scale = randf() + 3.0
			velocity += input_dir * normal_speed_boost
		#elif Input.is_action_pressed("boost"):
		#	if !is_on_floor():
		#		$sprite.play("swim")
		#	velocity += input_dir * normal_speed
		else:
			if !$sprite.is_playing() and $sprite.frame == 0:
				$sprite.play("to_free")
	
	#throwing the jetpack lol
	if Input.is_action_just_pressed("throw"):
		if has_jetpack:
			has_jetpack = false
			var n_jetpack = preload("res://scenesandscripts/jetpack.tscn").instantiate()
			
			get_parent().add_child(n_jetpack, true)
			
			var throw_offset = Vector2.ZERO # more visually distinguishable?
			
			if input_dir == Vector2.ZERO:
				throw_offset = Vector2(((randi_range(0,1)) - 0.5) * 5,((randi_range(0,1)) - 0.5) * 5)
			
			n_jetpack.global_position = global_position + (input_dir * throw_boost) + throw_offset
			n_jetpack.velocity = input_dir * throw_boost + velocity
			n_jetpack.juice = jetpack_juice
			
			velocity -= n_jetpack.velocity
			
	
	
	$sprite/fx/lights.visible = jetpack_is_boosting
	$sprite/fx/Lparticles.emitting = jetpack_is_boosting
	$sprite/fx/Rparticles.emitting = jetpack_is_boosting
	
	$sprite/jetpack.visible = has_jetpack
	
	
	
	#Animation vvvv
	if has_jetpack:
		if input_dir != Vector2.ZERO:
			if $sprite.animation != "to_fly":
				$sprite.play("to_fly")
			if $sprite.frame == 0 and !$sprite.is_playing():
				$sprite.play()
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

func die(star_body):
	var star_color = star_body.star_color
	
	set_process(false)
	print("WE JUST DIEDDDDDD :(")
	
	get_parent().game_over(star_color, 0)

func _on_interaction_area_body_entered(body: Node2D) -> void:
	if in_platformer_mode:
		return
	
	if body.is_in_group("star"):
		die(body)
	if body.is_in_group("planet"):
		print("GOING INTO PLANET:", body.name)
		
		in_platformer_mode = true
		our_planet = body
		$"../music".on_planet = true
		
		get_node("../enter_planet").play()
		body.generate_platformer_world()
		await body.load_platformer_world()
		
		platformer_char = body.platformer.get_node("char")
		platformer_char.jetpack_juice = jetpack_juice
		platformer_scene_loaded = true
		
		platformer_char.has_jetpack = has_jetpack
