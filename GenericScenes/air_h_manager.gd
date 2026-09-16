extends Node

var battles : Dictionary[String, Encounter] = {}

func start_string(name: String) -> void:
	start_res(battles[name])
	
func start_res(data: Encounter) -> void:
	GM.Main.add_battle(data.level)
	GM.Main.current_battle.encounter = data
	GM.Main.current_battle.encounter_ready()