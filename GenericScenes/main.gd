class_name Main extends Node
@onready var ddd: Node3D = $"3D"
@onready var ui: Control = $UI



var overworld_scene : PackedScene = load("res://Environments/template_level.tscn")
var title_scene : PackedScene
var menu_scene : PackedScene = preload("res://GenericScenes/Menus/PauseMenu/menu.tscn")
var menu : Control = null

var player_stats : StatHandler


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GM.Main = self
	GM.current_ui = $UI/Title
	player_stats = GM.player_stats
	begin_game()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("menu"):
		if is_instance_valid(GM.current_battle):
			return
		if !menu:
			menu = menu_scene.instantiate()
			#menu.get_node("LeftPanel").position.x = -1000
			ui.add_child(menu)
		else:
			menu.queue_free()

func begin_game():
	remove_ui(GM.current_ui)
	title_scene = null
	replace_world(overworld_scene)

func to_title():
	remove_all_3d()
	replace_ui(title_scene)
	
	
	

func replace_world(scene: PackedScene) -> Node3D:
	if is_instance_valid(GM.current_world):
		GM.current_world.queue_free()
	GM.current_world = add_3d(scene)
	return GM.current_world


func add_battle(scene: PackedScene, encounter: Encounter = null, destroy_world := false) -> void:
	if destroy_world and is_instance_valid(GM.current_world):
		GM.current_world.queue_free()
		GM.current_world = null
	else:
		GM.current_world.process_mode = Node.PROCESS_MODE_DISABLED
		GM.current_world.hide()
	ui.hide()
	# Set the encounter before the battle enters the tree so its _ready() sets it up once.
	var battle : Combat = scene.instantiate()
	battle.encounter = encounter
	ddd.add_child(battle)
	GM.current_battle = battle

func end_battle(new_world: PackedScene = null):
	if GM.current_battle:
		GM.current_battle.queue_free()
		GM.current_battle = null
	if new_world:
		replace_world(new_world)
	elif is_instance_valid(GM.current_world):
		GM.current_world.process_mode = Node.PROCESS_MODE_INHERIT
		GM.current_world.show()
	ui.show()
	

func add_3d(scene: PackedScene) -> Node3D:
	var node := scene.instantiate()
	ddd.add_child(node)
	return node

func remove_all_3d() -> void:
	for node: Node3D in ddd.get_children():
		node.queue_free()
	GM.current_battle = null
	GM.current_world = null
		
func replace_ui(scene: PackedScene) -> Control:
	if GM.current_ui:
		remove_ui(GM.current_ui)
	GM.current_ui = add_ui(scene)
	return GM.current_ui

func add_ui(scene: PackedScene) -> Control:
	var node := scene.instantiate()
	ui.add_child(node)
	return node
		
func remove_ui(node: Control) -> void:
	node.queue_free()
	node = null
