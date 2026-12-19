extends Label

const TUTORIAL_TEXTS = [
	"Press W/A/S/D to orient yourself\nand Space to wiggle in that direction",
	"Your jetpack is here →\nIt allows you to\ntravel quickly."
]

var showing = false
var root_position = Vector2.ZERO

func show_tutorial(pos: Vector2, root_pos: Vector2, tutorial_text_id: int):
	showing = true
	root_position = root_pos
	position = pos - (size / 2)
	text = TUTORIAL_TEXTS[tutorial_text_id]

func _process(_delta: float) -> void:
	if get_node_or_null("../char") and ($"../char".position - root_position).length() > 100 and showing == true:
		showing = false
		
		var tween = get_tree().create_tween()
		tween.tween_property(self,"modulate",Color(1,1,1,0),1)
		await tween.finished
		queue_free()
