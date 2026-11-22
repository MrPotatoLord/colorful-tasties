class_name Main extends Node
@onready var ddd: Node3D = $"3D"
@onready var ui: Control = $UI

var current_world : Node3D
var current_battle : Node3D
@onready var current_ui : Control = $UI/Title

var overworld_scene : PackedScene = load("res://Environments/template_level.tscn")
var title_scene : PackedScene
var menu_scene : PackedScene = preload("res://GenericScenes/Menus/PauseMenu/menu.tscn")
var menu : Control = null

var player_stats : StatHandler


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GM.Main = self
	player_stats = GM.player_stats
	begin_game()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("menu"):
		if is_instance_valid(current_battle):
			return
		if !menu:
			menu = menu_scene.instantiate()
			#menu.get_node("LeftPanel").position.x = -1000
			ui.add_child(menu)
		else:
			menu.queue_free()

func begin_game():
	remove_ui(current_ui)
	title_scene = null
	replace_world(overworld_scene)

func to_title():
	remove_all_3d()
	replace_ui(title_scene)
	
	
	

func replace_world(scene: PackedScene) -> Node3D:
	if is_instance_valid(current_world):
		current_world.queue_free()
	current_world = add_3d(scene)
	return current_world


func add_battle(scene: PackedScene, destroy_world = false):
#	if scene == null:
#		scene = load("uid://bd6iy2lp3cbef")
	if destroy_world and is_instance_valid(current_world):
		current_world.queue_free()
		current_world = null
	else:
		current_world.process_mode = Node.PROCESS_MODE_DISABLED
		current_world.hide()
	ui.hide()
	current_battle = add_3d(scene)

func end_battle(new_world: PackedScene = null):
	if current_battle:
		current_battle.queue_free()
		current_battle = null
	if new_world:
		replace_world(new_world)
	elif is_instance_valid(current_world):
		current_world.process_mode = Node.PROCESS_MODE_INHERIT
		current_world.show()
	ui.show()
	

func add_3d(scene: PackedScene) -> Node3D:
	var node := scene.instantiate()
	ddd.add_child(node)
	return node

func remove_all_3d() -> void:
	for node: Node3D in ddd.get_children():
		node.queue_free()
	current_battle = null
	current_world = null
		
func replace_ui(scene: PackedScene) -> Control:
	if current_ui:
		remove_ui(current_ui)
	current_ui = add_ui(scene)
	return current_ui

func add_ui(scene: PackedScene) -> Control:
	var node := scene.instantiate()
	ui.add_child(node)
	return node
		
func remove_ui(node: Control) -> void:
	node.queue_free()
	node = null
