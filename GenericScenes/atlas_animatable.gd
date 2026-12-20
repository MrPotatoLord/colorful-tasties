
class_name AtlasAnimatable extends Node

@export var frames : int
var thing 

func _ready() -> void:
	thing = AtlasManager.Animatable.new(get_parent().texture_normal, frames, get_parent().texture_normal.atlas.get_width())
	AtlasManager.to_animate.append(thing)

func _exit_tree() -> void:
	AtlasManager.to_animate.erase(thing)
