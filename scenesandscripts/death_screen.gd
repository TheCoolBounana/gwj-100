extends Control

const LY_CONSTANT = 3.104 * pow(10, 16)
const DEATH_MESSAGES = [
	"The sun is a deadly laser",
	"You received a deadly heatstroke",
	"Sunburn :("
]

const TRANSITION_DURATION = 0.5
var FADE_COLOR_SOLID = Color.from_rgba8(20,18,29,255)

func show_death_screen(star_color,death_message_id, score):
	var star_color_start = star_color + Color.from_rgba8(50,50,50)
	var star_color_end = star_color + Color.from_rgba8(90,90,90)
	
	$GuiContainer/VBoxContainer.modulate = Color(1,1,1,0)
	$GuiContainer/VBoxContainer/TopText2.text = DEATH_MESSAGES[death_message_id]
	$GuiContainer/VBoxContainer/Score.text = "You traveled %s feet" % score
	$GuiContainer/VBoxContainer/ly.text = "(That's %s light years)" % (score / LY_CONSTANT)
	
	$FadeUI.visible = true
	$FadeUI/ColorRect.color = Color(star_color_start,0)
	get_tree().create_tween().tween_property($FadeUI/ColorRect,"color",star_color_end,TRANSITION_DURATION)
	await get_tree().create_timer(TRANSITION_DURATION * 2).timeout
	get_tree().create_tween().tween_property($FadeUI/ColorRect,"color",FADE_COLOR_SOLID,TRANSITION_DURATION)
	get_tree().create_tween().tween_property($GuiContainer/VBoxContainer,"modulate",Color(1,1,1,1),TRANSITION_DURATION)
	await get_tree().create_timer(TRANSITION_DURATION).timeout
	
func _on_title_button_clicked():
	await $"..".fade_transition(true,0.5)
	
	get_tree().reload_current_scene()
