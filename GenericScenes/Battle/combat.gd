class_name Combat extends Node3D

@onready var enemy_sprite : Sprite3D = $Enemy

#Buttons
@onready var pl_allbuttons : Control = $PlayerTurnButtons
@onready var tab_player : Control = %PlayerAttribute
@onready var tab_normal : Control = %Actions
@onready var tab_enemy : Control = %EnemyAttributes
@onready var left_button : SideButton = $PlayerTurnButtons/LeftButton
@onready var right_button : SideButton = $PlayerTurnButtons/RightButton
@onready var attack : TextureButton = %Actions/Attack
@onready var cast : TextureButton = %Actions/Cast
@onready var item : TextureButton = %Actions/Item
@onready var run : TextureButton = %Actions/Run

#Camera and camera poistions
signal camera_changed(pos: Marker3D)
@onready var pos_player : Marker3D = $CameraPos/PlayerTurn
@onready var pos_player_inspect : Marker3D = $CameraPos/PlayerInspect
@onready var pos_player_attack : Marker3D = $CameraPos/PlayerAttack
@onready var pos_enemy : Marker3D = $CameraPos/EnemyInspect
var current_pos : Marker3D:
	set(i):
		current_pos = i
		camera_changed.emit(i)

@onready var camera : Camera3D = $Camera3D

@onready var table3d : Area3D = $Table/Area3D
@onready var marker: Marker3D = $Table/Marker3D

#Tabs: each UI panel paired with its camera position, by index (left to right)
@onready var tabs : Array[Control] = [tab_player, tab_normal, tab_enemy]
@onready var tab_cams : Array[Marker3D] = [pos_player_inspect, pos_player, pos_enemy]
const DEFAULT_TAB : int = 1
const TAB_FLY_TIME : float = 0.3
var current_tab : int = DEFAULT_TAB
var _tab_tween : Tween

enum turns {
PLAYER,
ENEMY,
PLAYER_ATTACK,
SPECIAL
}

#combat stuff
@export var encounter : Encounter
var current_turn : turns = turns.ENEMY
var enemy_stats : StatHandler
var enemy_ai : AirHAI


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
	var puck_attack := PlayerPuckAttack.new()
	puck_attack.combat = self
	add_child(puck_attack)

func end_player_attack():
	current_turn = turns.ENEMY
	update_turn()

#Player optons turn shit balls man
func start_player_turn() -> void:
	current_turn = turns.PLAYER
	pl_allbuttons.show()
	reset_tabs()

func end_player_turn() -> void:
	pl_allbuttons.hide()
	if current_turn == turns.PLAYER:
		current_turn = turns.ENEMY
	update_turn()

## Snap back to the default tab with no animation (used at the start of each player turn).
func reset_tabs() -> void:
	if _tab_tween:
		_tab_tween.kill()
	current_tab = DEFAULT_TAB
	for tab in tabs:
		tab.visible = tab == tabs[current_tab]
		tab.modulate.a = 1
		tab.offset_transform_scale = Vector2.ONE
		tab.offset_transform_position_ratio = Vector2.ZERO
	_update_side_buttons()
	current_pos = tab_cams[current_tab]
	attack.grab_focus()

func change_tab(i: int) -> void:
	i = clampi(i, 0, tabs.size() - 1)
	if i == current_tab:
		return
	var oldui : Control = tabs[current_tab]
	var newui : Control = tabs[i]
	current_tab = i
	_update_side_buttons()

	var oldpos: Vector3 = current_pos.position + current_pos.basis.z
	current_pos = tab_cams[i]
	var newpos: Vector3 = current_pos.position + current_pos.basis.z
	fly_ui((newpos - oldpos).normalized(), oldui, newui)
	if newui == tab_normal:
		attack.grab_focus()

func _update_side_buttons() -> void:
	left_button.set_active(current_tab > 0)
	right_button.set_active(current_tab < tabs.size() - 1)

func fly_ui(v: Vector3, oldui: Control, newui: Control) -> void:
	# A previous switch may still be animating: drop it and hide any third tab it left on screen.
	if _tab_tween:
		_tab_tween.kill()
	for tab in tabs:
		if tab != oldui and tab != newui:
			tab.hide()

	var size = remap(v.z, -1, 1, 3, 0.33)
	if not newui.visible:
		newui.show()
		newui.modulate.a = 0

	_tab_tween = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_parallel()
	_tab_tween.tween_property(oldui, "offset_transform_scale", Vector2(size, size), TAB_FLY_TIME)
	_tab_tween.tween_property(oldui, "modulate:a", 0, TAB_FLY_TIME)
	_tab_tween.tween_property(oldui, "offset_transform_position_ratio", Vector2(v.x, -v.y), TAB_FLY_TIME)

	_tab_tween.tween_property(newui, "offset_transform_scale", Vector2.ONE, TAB_FLY_TIME)
	_tab_tween.tween_property(newui, "modulate:a", 1, TAB_FLY_TIME)
	_tab_tween.tween_property(newui, "offset_transform_position_ratio", Vector2.ZERO, TAB_FLY_TIME)
	# Hide the old tab once it's gone so its buttons can't be clicked or focused while invisible.
	_tab_tween.chain().tween_callback(oldui.hide)

#Enemy turn stuff
func start_enemy_turn() -> void:
	enemy_ai.execute(self)

func end_enemy_turn() -> void:
	if current_turn == turns.ENEMY:
		current_turn = turns.PLAYER
	update_turn()


func damage_player(dmg: int) -> void:
	if not GM.Main:
		return
	GM.player_stats.take_damage(dmg)

func damage_enemy() -> void:
	enemy_stats.take_damage(5)


func _ready() -> void:
	GM.current_battle = self
	camera.make_current()
	for tab in tabs:
		tab.pivot_offset = tab.size / 2
	# Normally Main.add_battle sets the encounter before we enter the tree;
	# fall back to a default one when the scene is run on its own.
	if not encounter:
		encounter = Encounter.new()
	encounter_ready()

func encounter_ready() -> void:
	enemy_sprite.texture = encounter.sprite
	# Copy so damage doesn't persist on the shared Encounter resource between battles.
	enemy_stats = encounter.stats.duplicate()
	enemy_ai = encounter.ai if encounter.ai else AirHAI.new()
	update_turn()


#Buttons
func _on_attack_pressed() -> void:
	current_turn = turns.PLAYER_ATTACK
	end_player_turn()

func _on_right_button_mouse_entered() -> void:
	right_button.pressed.emit()

func _on_left_button_mouse_entered() -> void:
	left_button.pressed.emit()

func _on_run_pressed() -> void:
	GM.Main.end_battle()

func _on_left_button_pressed() -> void:
	change_tab(current_tab - 1)

func _on_right_button_pressed() -> void:
	change_tab(current_tab + 1)
