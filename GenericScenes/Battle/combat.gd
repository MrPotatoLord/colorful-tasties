class_name Combat extends Node3D

@onready var enemy_sprite : Sprite3D = $Enemy

#Buttons
@onready var left_button : TextureButton = $PlayerTurnButtons/LeftButton
@onready var right_button : TextureButton = $PlayerTurnButtons/RightButton
@onready var attack : TextureButton = $PlayerTurnButtons/Attack
@onready var cast : TextureButton = $PlayerTurnButtons/Cast
@onready var item : TextureButton = $PlayerTurnButtons/Item
@onready var run : TextureButton = $PlayerTurnButtons/Run
@onready var playerbuttons : Array[TextureButton] = [left_button, right_button, attack, cast, item, run]

#Camera and camera poistions
@onready var camera : Camera3D = $Camera3D
@onready var pos_player : Marker3D = $CameraPos/PlayerTurn
@onready var pos_player_attack : Marker3D = $CameraPos/PlayerAttack
@onready var current_pos : Marker3D = pos_player

@onready var table3d : Area3D = $Table/Area3D

enum turns {
PLAYER,
ENEMY,
PLAYER_ATTACK,
SPECIAL
}

#combat stuff
@export var encounter : Encounter
var current_turn : turns = turns.ENEMY
var turn_number : int = 0
var enemy_stats : StatHandler 
var enemy_ai : AirHAI

var puck_scene: PackedScene = preload("uid://bhueuxm7nlpes")
@onready var marker: Marker3D = $Table/Marker3D
var pucky: Puck


func update_turn() -> void:
	match current_turn:
		turns.ENEMY:
			start_enemy_turn()
		turns.PLAYER:
			start_player_turn()
		turns.PLAYER_ATTACK:
			start_player_attack()


func _process(delta: float) -> void:
	if current_turn == turns.PLAYER_ATTACK:
		current_pos = pos_player_attack
		if Input.is_action_just_pressed("close") and pucky.frame < 0.5:
			pucky.queue_free()
			current_turn = turns.PLAYER
			update_turn()
			return
		if Input.is_action_just_pressed("interact"):
			var framevang = pucky.frame - 1.175
			if absf(framevang) < 0.01:
				player_pucked(0, signf(framevang))
			elif absf(framevang) < 0.03:
				player_pucked(1, signf(framevang))
			elif absf(framevang) < 0.10:
				player_pucked(2, signf(framevang))

func player_pucked(level: int, mult: float):
	AirHManager.show_texture(level, camera.unproject_position(pucky.global_position))
	pucky.flipfail = false
	pucky.force = Vector3(0, 0, -3)
	pucky.glide()
	return
			
#Player attack
func start_player_attack():
	pucky = puck_scene.instantiate()
	pucky.state = Puck.States.FLIP
	pucky.global_position = marker.global_position
	table3d.body_entered.connect(pucky.collided)
	add_child(pucky)
	pucky.owner = self
	
	#1.18

func end_player_attack():
	current_turn = turns.ENEMY
	update_turn()

#Player optons turn shit balls man
func start_player_turn() -> void:
	for btn : TextureButton in playerbuttons:
		btn.show()
	attack.grab_focus()
	current_pos = pos_player

func end_player_turn() -> void:
	for btn : TextureButton in playerbuttons:
		btn.hide()
	if current_turn == turns.PLAYER:
		current_turn = turns.ENEMY
	update_turn()
		

#Enemy turn stuff
func start_enemy_turn() -> void:
	enemy_ai.execute(self)
	return

func end_enemy_turn() -> void:
	if current_turn == turns.ENEMY:
		current_turn = turns.PLAYER
	update_turn()



func damage_player(dmg: int) -> void:
	if not GM.Main:
		return
	GM.player_stats.take_damage(dmg)
	return

func damage_enemy() -> void:
	enemy_stats.take_damage(5)

func camera_lerp(pos: Node3D):
	camera.transform = lerp(camera.transform, pos.transform, 0.1)


func _ready() -> void:
	$Camera3D.make_current()
	attack.grab_focus()
	if not encounter:
		encounter = Encounter.new()
		encounter_ready()
	
func encounter_ready() -> void:
	enemy_sprite.texture = encounter.sprite
	enemy_stats = encounter.stats
	if encounter.ai:
		enemy_ai = encounter.ai
	else:
		enemy_ai = AirHAI.new()
	update_turn()


#Buttons
func _on_attack_pressed() -> void:	
	current_turn = turns.PLAYER_ATTACK
	end_player_turn()
	return
	
func _on_right_button_mouse_entered() -> void:
	right_button.pressed.emit()


func _on_left_button_mouse_entered() -> void:
	left_button.pressed.emit() 


func _on_run_pressed() -> void:
	GM.Main.end_battle()
