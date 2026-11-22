extends Camera3D

func _process(delta: float) -> void:
	transform = lerp(transform, owner.current_pos.transform, 0.1)