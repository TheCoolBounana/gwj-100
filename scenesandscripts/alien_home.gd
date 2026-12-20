extends StaticBody2D

var c = null

func initialize(c: Color):
	$modulated_items.modulate = c
	$aliens.visible = randf() < 0.5
	$aliens.play("all")

func _on_interiordetector_body_entered(body: Node2D) -> void:
	if !body.is_in_group("char") or !body is Attractable:
		return
	
	c = body
	await get_tree().create_timer(0.5).timeout
	create_tween().tween_property($modulated_items/fg, "modulate:a", 0.0, 1.0)

func _process(delta: float) -> void:
	if c != null:
		$aliens.speed_scale = 10 / abs(c.global_position.x - global_position.x)
		
