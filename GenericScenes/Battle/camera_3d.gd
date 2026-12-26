extends Camera3D

var tween : Tween

func _ready() -> void:
	owner.camera_changed.connect(_on_camera_changed)

func _on_camera_changed(pos: Marker3D) -> void:
	if tween:
		tween.kill()
	tween = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "transform", pos.transform, 0.4)
