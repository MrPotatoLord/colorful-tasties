extends TextureButton

enum ButtonWhat {
ATTACK,
CAST,
ITEM,
RUN
}

@export var action : ButtonWhat
@export var timer : Timer

func _ready() -> void:
	#timer.timeout.connect(_framechange)
	texture_normal.region.position.y += action * 128
	# Empty neighbours are auto-picked by Godot, so point left/right (and Tab) at
	# this button itself. Pressing them then does nothing; only the up/down
	# neighbours set in the scene move focus.
	focus_neighbor_left = NodePath(".")
	focus_neighbor_right = NodePath(".")
	focus_next = NodePath(".")
	focus_previous = NodePath(".")


func _framechange() -> void:
	texture_normal.region.position.x = int(128 + texture_normal.region.position.x) % 384
	


func _on_focus_entered() -> void:
	modulate = Color("#c9c5c4")


func _on_focus_exited() -> void:
	modulate = Color("#ffffff") # Replace with function body.


func _on_mouse_entered() -> void:
	grab_focus()
