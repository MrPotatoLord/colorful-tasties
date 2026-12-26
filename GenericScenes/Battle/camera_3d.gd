extends Camera3D

var tween : Tween
func _ready() -> void:
	owner.camera_changed.connect(_tweeny)

func _process(delta: float) -> void:
	#transform = lerp(transform, owner.current_pos.transform, 0.1)
	return

func _tweeny():
	if not owner.current_pos:
		return
	tween = get_tree().create_tween().bind_node(self).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "transform", owner.current_pos.transform, 0.4)