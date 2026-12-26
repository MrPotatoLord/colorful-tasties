class_name Puck extends RigidBody3D


signal destroyed
signal scored
## The flip animation ended without the player hitting it.
signal flip_finished
enum States {FLIP, GLIDE}
var state: States
@onready var puck_node: Node3D = $puck
var animation: AnimationPlayer
var force: Vector3
var flipfail: bool = true
var frame: float:
	get: return animation.current_animation_position

func _ready() -> void:
	freeze = true
	animation = puck_node.get_node("AnimationPlayer")
	if state == States.FLIP:
		play("FlipOnTable")
	else:
		play("Idle")
		glide()
			
	animation.animation_finished.connect(animation_finished)
	body_entered.connect(collided)

func play(x: String) -> void:
	animation.play(x)
	return

func animation_finished(_anim_name: String) -> void:
	if state == States.FLIP:
		flip_finished.emit()
		
func glide() -> void:
	play("Idle")
	state = States.GLIDE
	freeze = false
	apply_central_impulse(force)
	return

func collided(body: Node3D):
	if state == States.GLIDE and (body.is_in_group("enemy_puckhole") or body.is_in_group("puck")):
		GM.current_battle.damage_enemy()
		queue_free()
