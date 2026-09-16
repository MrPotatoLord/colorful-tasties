extends Node

@export var encounter_name : String
@export var encounter_res : Encounter

func _ready() -> void:
	AirHManager.battles[encounter_name] = encounter_res

func _exit_tree():
	AirHManager.battles.erase(encounter_name)
