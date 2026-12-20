extends Sprite2D

const lerp_weight = 30.0
var goal_pos = Vector2.ZERO
var start_pos = position

var value = 1.0
var jp = null

func initialize(pos: Vector2, end_pos: Vector2, jetpack: Node, val=1.0):
	goal_pos = end_pos
	position = pos
	start_pos = pos
	jp = jetpack
	value = val

func _ready() -> void:
	scale = Vector2.ONE * (randf() * 0.25 + 0.75)

func _process(_delta: float) -> void:
	if not jp:
		queue_free()
		return
	goal_pos = jp.global_position
	global_position = lerp(global_position, goal_pos, lerp_weight * _delta)
	
	$sound.pitch_scale = 0.1 * abs(goal_pos.x - position.x) / abs(start_pos.x - goal_pos.x)
	
	if abs(goal_pos - global_position) <= Vector2.ONE * 8:
		finish()

func finish():
	if jp.juice < 100.0:
		jp.juice += value
	
	jp.flash()
	
	$sound.stop()
	queue_free()
