extends StaticBody2D

const energy_min = 15
const energy_max = 30

var energy_scene = preload("res://scenesandscripts/energy_orb.tscn")

func _ready() -> void:
	$sprite.region_rect.position.x = (randi() % 2) * 8
	$sprite.region_rect.position.y = (randi() % 2) * 8


func destroy(from_jetpack: Node):
	$CollisionShape2D.set_deferred("disabled", true)
	#PLZ FIX:
	#sound doesn't work?????
	$sound.pitch_scale = randf()*0.5 + 1.5
	$sound.play()
	var t = create_tween()
	t.tween_property($sprite, "scale", Vector2.ONE * 4.0, 0.5)
	t.parallel().tween_property($sprite, "modulate:a", 0.0, 0.5)
	
	generate_energy(from_jetpack)
	
	await t.finished
	
	#queue_free()

func generate_energy(jetpack: Node):
	var goal_pos = jetpack.position - Vector2(160, 0)
	
	for i in range(randi_range(energy_min, energy_max)):
		var n_energy = energy_scene.instantiate()
		get_parent().add_child(n_energy, true)
		if !n_energy.is_inside_tree():
			return
		n_energy.initialize(position, goal_pos, jetpack, 1.0)
		await get_tree().create_timer(randf() * 0.1).timeout


func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("jetpack") and $sprite.modulate.a == 1.0 and body.juice < 100.0:
		body.velocity *= 0.95
		destroy(body)
