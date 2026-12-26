class_name PlayerPuckAttack extends Node

var pucky : Puck
var combat : Combat
var puck_scene: PackedScene = preload("uid://bhueuxm7nlpes")


func _ready() -> void:
	if not combat:
		combat = GM.current_battle
	combat.current_pos = combat.pos_player_attack
	pucky = puck_scene.instantiate()
	pucky.state = Puck.States.FLIP
	pucky.flip_finished.connect(fail_input)
	add_child(pucky)
	pucky.global_position = combat.marker.global_position
	combat.table3d.body_entered.connect(pucky.collided)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("close") and pucky.frame < 0.5:
		combat.start_player_turn()
		queue_free()
	elif Input.is_action_just_pressed("interact") and pucky.frame > 0.5:
		var framevang: float = pucky.frame - 1.175
		if absf(framevang) < 0.01:
			player_pucked(0, signf(framevang))
		elif absf(framevang) < 0.03:
			player_pucked(1, signf(framevang))
		elif absf(framevang) < 0.10:
			player_pucked(2, signf(framevang))
			
func player_pucked(level: int, mult: float) -> void:
	AirHManager.show_texture(level, combat.camera.unproject_position(pucky.global_position))
	pucky.flipfail = false
	pucky.flip_finished.disconnect(fail_input)
	pucky.force = Vector3(0, 0, -3)
	pucky.glide()
	pucky.reparent(combat)
	combat.end_player_attack()
	queue_free()

func fail_input() -> void:
	combat.end_player_attack()
	queue_free()
	
