extends Node

var to_animate: Array[Node]
var second: int

func _physics_process(delta: float) -> void:
	second = int(Time.get_ticks_msec() / 1000.0)

