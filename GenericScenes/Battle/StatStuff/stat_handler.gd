class_name StatHandler extends Resource

signal yup
@export var name : String
@export var base_hp : int = 30
@export var base_atk : int = 5

var hp: int: get = _get_hp, set = _set_hp
var atk: int = base_atk

func _init() -> void:
	hp = base_hp
	
func _get_hp() -> int:
	if hp == null:
		hp = base_hp
	return hp
		
func _set_hp(value: int):
	hp = clampi(0, value, base_hp)
	if hp == 0:
		print("this nigga  dead")
	return

func take_damage(dmg: int):
	hp = hp - dmg
	print(hp)