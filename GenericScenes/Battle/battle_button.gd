extends TextureButton

enum ButtonWhat {
ATTACK,
CAST,
ITEM,
RUN
}

@export var action : ButtonWhat
@export var timer : Timer
@onready var sprite : AtlasTexture = texture_normal

func _ready() -> void:
	timer.timeout.connect(_framechange)
	sprite.region.position.y += action * 128
	

func _framechange() -> void:
	sprite.region.position.x = int(128 + sprite.region.position.x) % 384
	


func _on_focus_entered() -> void:
	modulate = Color("#c9c5c4")


func _on_focus_exited() -> void:
	modulate = Color("#ffffff") # Replace with function body.


func _on_mouse_entered() -> void:
	grab_focus()
