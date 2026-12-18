extends TextureButton

@export var button_text = "button"

signal pressed2 # yea this is not gonna be confusing down the line...

func on_click():
	pressed2.emit()

func set_text(text):
	$Label.text = text

func _ready():
	set_text(button_text)
