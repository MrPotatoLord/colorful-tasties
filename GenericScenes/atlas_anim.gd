@tool
extends Node

var to_animate: Array[Animatable]
var second: int
var frame_change_time := 0.2

func _process(delta: float) -> void:
	second = int(Time.get_ticks_msec() / (1000.0 * frame_change_time))
	for pic in to_animate:
		var current_frame: int = second % pic.frame_count
		var r := pic.tex.region
		r.position.x = current_frame * pic.frame_size + pic.offset
		if pic.offset == 0:
			r.end.x = r.position.x + pic.frame_size
		pic.tex.region = r

class Animatable:
	var tex: AtlasTexture
	var frame_count: int
	var max_width: int
	var frame_size: int
	var offset: int
	func _init(n: AtlasTexture, f: int, w: int) -> void:
		tex = n
		frame_count = f
		max_width = w
		frame_size = w/f
		offset = n.region.position.x
