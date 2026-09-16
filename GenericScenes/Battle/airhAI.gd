class_name AirHAI extends Resource

@export var custom_logic: GDScript 
@export var attacks: JSON

func execute(combat: Combat):
	combat.damage_player(5)
	combat.end_enemy_turn()
	if custom_logic:
		# Create an instance of the built-in script in memory
		var logic_instance = custom_logic.new()
		
		# Call the specific function you expect the script to have
		if logic_instance.has_method("run"):
			logic_instance.run(combat, self)
		else:
			push_warning("Custom logic script is missing a 'run()' method.")
