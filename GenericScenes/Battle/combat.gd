class_name Combat extends Node3D

@onready var left_button : TextureButton = $LeftButton
@onready var right_button : TextureButton = $RightButton
@onready var enemy_sprite : Sprite3D = $Enemy
@onready var attack : TextureButton = $Attack
@onready var cast : TextureButton = $Cast
@onready var item : TextureButton = $Item
@onready var run : TextureButton = $Run
@onready var playerbuttons : Array[TextureButton] = [left_button, right_button, attack, cast, item, run]
var encounter : Encounter
enum turns {
PLAYER,
ENEMY,
SPECIAL
}

var current_turn : turns = turns.ENEMY
var turn_number : int = 0
var enemy_stats : StatHandler 
var enemy_ai : AirHAI


func update_turn() -> void:
	await get_tree().create_timer(2).timeout
	match current_turn:
		turns.ENEMY:
			start_enemy_turn()
		turns.PLAYER:
			start_player_turn()
		turns.SPECIAL:
			return

func start_player_turn() -> void:
	for btn : TextureButton in playerbuttons:
		btn.show()

func start_enemy_turn() -> void:
	enemy_ai.execute(self)
	return

func end_player_turn() -> void:
	for btn : TextureButton in playerbuttons:
		btn.hide()
	if current_turn == turns.PLAYER:
		current_turn = turns.ENEMY
	update_turn()

func end_enemy_turn() -> void:
	if current_turn == turns.ENEMY:
		current_turn = turns.PLAYER
	update_turn()
	
func damage_player(dmg: int) -> void:
	GM.Main.player_stats.take_damage(dmg)
	return

func _on_attack_pressed() -> void:
	enemy_stats.take_damage(3)
	end_player_turn()
	return

func _ready() -> void:
	$Camera3D.make_current()
	attack.grab_focus()
	
func encounter_ready() -> void:
	enemy_sprite.texture = encounter.sprite
	enemy_stats = encounter.stats
	if encounter.ai:
		enemy_ai = encounter.ai
	else:
		enemy_ai = AirHAI.new()
	update_turn()
	

func _on_right_button_mouse_entered() -> void:
	right_button.pressed.emit()


func _on_left_button_mouse_entered() -> void:
	left_button.pressed.emit() 


func _on_run_pressed() -> void:
	GM.Main.end_battle()
