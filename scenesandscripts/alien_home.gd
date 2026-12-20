extends StaticBody2D

func initialize(c: Color):
	$modulated_items.modulate = c

func _on_interiordetector_body_entered(body: Node2D) -> void:
	if !body.is_in_group("char"):
		return
	await get_tree().create_timer(0.5).timeout
	create_tween().tween_property($modulated_items/fg, "modulate:a", 0.0, 1.0)
