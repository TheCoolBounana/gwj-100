extends StaticBody2D

func _ready() -> void:
	$sprite.region_rect.position.x = (randi() % 2) * 8
	$sprite.region_rect.position.y = (randi() % 2) * 8

func destroy():
	$CollisionShape2D.set_deferred("disabled", true)
	#PLZ FIX:
	#sound doesn't work?????
	$sound.pitch_scale = randf()*0.5 + 1.5
	$sound.play()
	var t = create_tween()
	t.tween_property($sprite, "scale", Vector2.ONE * 4.0, 0.5)
	t.parallel().tween_property($sprite, "modulate:a", 0.0, 0.5)
	
	await t.finished
	
	#queue_free()


func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("jetpack") and $sprite.modulate.a == 1.0:
		body.velocity *= 0.95
		destroy()
