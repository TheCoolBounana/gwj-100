extends Attractable

# *seriously lowers lil boosts until it has been picked up once
var is_initial_state = false

var juice = 100
var juice_depletion_speed = 0.5
var boosting = false

var friction = 0.99

var lil_boost_chance = 0.0025

var dir = Vector2.UP
var lerp_to = Vector2.UP
var accel = 4
var speed = 24

const PICKUP_COOLDOWN = 1.5
var on_pickup_cooldown = true

func _ready():
	on_pickup_cooldown = true
	await get_tree().create_timer(PICKUP_COOLDOWN,false).timeout
	on_pickup_cooldown = false
	
	# check if player is touching after cooldown ends
	for i in $equip_area.get_overlapping_bodies():
		_on_equip_area_body_entered(i)
	

func _process(_delta: float) -> void:
	
	if juice >= 100.0:
		juice = 100.0
	
	$fx/lights.visible = boosting
	$fx/Lparticles.emitting = boosting
	$fx/Rparticles.emitting = boosting
	
	rotation = dir.angle() + PI/2.0
	
	dir = Vector2.from_angle(lerp_angle(dir.angle(), lerp_to.angle(), 0.03))
	
	if boosting:
		juice -= juice_depletion_speed * _delta
		
		$jetpack_boost.volume_db = -20.0
		$jetpack_boost.pitch_scale = max(abs(velocity.x), abs(velocity.y))/speed / 0.5 + 0.5
		
		$jetpack.play("fire")
		#velocity += dir * accel
	else:
		
		$jetpack_boost.volume_db -= _delta * 80.0
		
		$jetpack.play("normal")
	
	velocity *= friction
	
	
	if randf() < lil_boost_chance and !boosting:
		lil_boost()
	
	move_and_slide()
	

func lil_boost():
	if juice <= 0.0:
		return
	
	boosting = true
	if !is_initial_state:
		velocity += dir * speed
	else:
		velocity += dir * speed/8.0
	lerp_to = Vector2(randf()-0.5, randf()-0.5).normalized()
	await get_tree().create_timer(randf()*0.5).timeout
	boosting = false


func _on_equip_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("char"):
		if not on_pickup_cooldown:
			is_initial_state = false
			
			body.has_jetpack = true
			body.get_node("jetpack_pickup").play()
			body.jetpack_juice = juice
			queue_free()

func flash():
	modulate = Color(8, 8, 8, 8)
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1, 1)
