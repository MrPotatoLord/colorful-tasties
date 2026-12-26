class_name StatHandler extends Resource

signal died
@export var name : String
@export var base_hp : int = 30
@export var base_atk : int = 5

# Stored as damage taken rather than hp, so hp always derives from the exported
# base_hp (which isn't loaded yet when _init or var initialisers run).
var _damage_taken : int = 0
var hp : int:
	get: return base_hp - _damage_taken
	set(value):
		_damage_taken = base_hp - clampi(value, 0, base_hp)
		if _damage_taken == base_hp:
			died.emit()
var atk : int:
	get: return base_atk

func take_damage(dmg: int) -> void:
	hp -= dmg
