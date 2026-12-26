class_name SideButton extends TextureButton

@export var input_action : StringName = &"ui_right"

var _fade_tween : Tween

func _input(event: InputEvent) -> void:
	if disabled or not is_visible_in_tree():
		return
	if event.is_action_pressed(input_action):
		pressed.emit()

## Fades the button in (enabled) or out (disabled, then hidden).
func set_active(active: bool) -> void:
	if _fade_tween:
		_fade_tween.kill()
	disabled = not active
	mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
	if active:
		show()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "modulate:a", 1.0 if active else 0.0, 0.25)
	if not active:
		_fade_tween.tween_callback(hide)
