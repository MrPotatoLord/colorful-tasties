extends Node

var battles : Dictionary[String, Encounter] = {}

func start_string(name: String) -> void:
	start_res(battles[name])
	
func start_res(data: Encounter) -> void:
	GM.Main.add_battle(data.level)
	GM.Main.current_battle.encounter = data
	GM.Main.current_battle.encounter_ready()

func show_texture(qu: int, pos: Vector2):
	var text_ure = TextureRect.new()
	get_tree().root.add_child(text_ure)
	text_ure.texture = load("res://Obama.png")
	text_ure.position = pos - Vector2(50, 50)
	text_ure.scale = Vector2(0.25, 0.25)
	
	var audio_player = AudioStreamPlayer.new()
	text_ure.add_child(audio_player)
	match qu:
		0:
			text_ure.modulate = Color(1, 0, 0, 1)
			audio_player.stream = load("uid://ubvtot6786td")
		1:
			text_ure.modulate = Color(0, 1, 0, 1)
			audio_player.stream = load("uid://cg0ughjvv7lql")
		2: 
			text_ure.modulate = Color(0, 0, 1, 1)
			audio_player.stream = load("uid://dr1dm1j2hp1mb")
	audio_player.volume_db = -35.0
	audio_player.play()
	
	var tween = get_tree().create_tween()
	tween.tween_property(text_ure, "position", text_ure.position - Vector2(150, 0).rotated(randf_range(0, PI)), 1.0)
	tween.parallel().tween_property(text_ure, "modulate", Color(1, 1, 1, 0), 1)
	tween.tween_callback(text_ure.queue_free)
