class_name Combat extends Node3D

@onready var enemy_sprite : Sprite3D = $Enemy

#Buttons
@onready var pl_allbuttons : Control = $PlayerTurnButtons
@onready var tab_normal : Control = %Actions
@onready var tab_enemy : Control = %EnemyAttributes
@onready var left_button : TextureButton = $PlayerTurnButtons/LeftButton
@onready var right_button : TextureButton = $PlayerTurnButtons/RightButton
@onready var attack : TextureButton = %Actions/Attack
@onready var cast : TextureButton = %Actions/Cast
@onready var item : TextureButton = %Actions/Item
@onready var run : TextureButton = %Actions/Run
@onready var playerbuttons : Array[TextureButton] = [left_button, right_button, attack, cast, item, run]

#Camera and camera poistions
signal camera_changed
@onready var pos_player : Marker3D = $CameraPos/PlayerTurn
@onready var pos_player_attack : Marker3D = $CameraPos/PlayerAttack
@onready var pos_enemy : Marker3D = $CameraPos/EnemyInspect
@onready var current_pos : Marker3D:
	set(i): 
		current_pos = i
		camera_changed.emit()
		
@onready var camera : Camera3D = $Camera3D

@onready var table3d : Area3D = $Table/Area3D
@onready var marker: Marker3D = $Table/Marker3D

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
var current_tab : int = 1
var button_tweens : Dictionary = {}


func update_turn() -> void:
	match current_turn:
		turns.ENEMY:
			start_enemy_turn()
		turns.PLAYER:
			start_player_turn()
		turns.PLAYER_ATTACK:
			start_player_attack()


			
#Player attack
func start_player_attack():
	var attack = PlayerPuckAttack.new()
	add_child(attack)
	attack.owner = self

func end_player_attack():
	current_turn = turns.ENEMY
	update_turn()

#Player optons turn shit balls man
func start_player_turn() -> void:
	current_turn = turns.PLAYER
	pl_allbuttons.show()
	attack.grab_focus()
	current_pos = pos_player

func end_player_turn() -> void:
	pl_allbuttons.hide()
	if current_turn == turns.PLAYER:
		current_turn = turns.ENEMY
	update_turn()

func change_tab(i: int) -> void:
	var oldui : Control = match_tab(current_tab)
	var newui : Control = match_tab(i)
#	oldui.hide()
#	newui.show()
	current_tab = i
	fade_button(right_button, current_tab <= 1)
	fade_button(left_button, current_tab > 1)
	
	var oldpos: Vector3 = current_pos.position +current_pos.basis.z
	match i:
		1:
			current_pos = pos_player
		2: 
			current_pos = pos_enemy
	var newpos: Vector3 = current_pos.position +current_pos.basis.z
	var vector: Vector3 = (newpos-oldpos).normalized()
	fly_ui(vector, oldui, newui)

func match_tab(i: int) -> Control:
	match i:
		0:
			return null
		1:
			return tab_normal
		2:
			return tab_enemy
	return null

func fade_button(button: TextureButton, fade_in: bool) -> void:
	if button_tweens.has(button):
		button_tweens[button].kill()

	button.disabled = not fade_in
	button.mouse_filter = Control.MOUSE_FILTER_STOP if fade_in else Control.MOUSE_FILTER_IGNORE

	if fade_in:
		button.show()

	var tween := create_tween()
	button_tweens[button] = tween
	tween.tween_property(button, "modulate:a", 1.0 if fade_in else 0.0, 0.25)

	if not fade_in:
		tween.tween_callback(button.hide)

var fsp : float = 0.3
func fly_ui(v: Vector3, oldui: Control, newui: Control) -> void:
	var size = remap(v.z, -1, 1, 3, 0.33)
	newui.show()
	newui.modulate.a = 0

	var tween = get_tree().create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	tween.tween_property(oldui, "offset_transform_scale", Vector2(size, size), fsp)
	tween.tween_property(oldui, "modulate:a", 0, fsp)
	tween.tween_property(oldui, "offset_transform_position_ratio", Vector2(v.x, -v.y), fsp)
	
	tween.tween_property(newui, "offset_transform_scale", Vector2.ONE, fsp)
	tween.tween_property(newui, "modulate:a", 1, fsp)
	tween.tween_property(newui, "offset_transform_position_ratio", Vector2.ZERO, fsp)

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


func _ready() -> void:
	GM.current_battle = self
	$Camera3D.make_current()
	tab_normal.pivot_offset = tab_normal.size/2
	tab_enemy.pivot_offset = tab_enemy.size/2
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


func _on_left_button_pressed() -> void:
	change_tab(current_tab-1)


func _on_right_button_pressed() -> void:
	change_tab(current_tab+1)
