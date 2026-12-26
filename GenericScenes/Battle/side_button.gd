extends TextureButton

@export var input_action : StringName = &"ui_right"

func _input(event: InputEvent) -> void:
	if disabled or not is_visible_in_tree():
		return
	if event.is_action_pressed(input_action):
		pressed.emit()
