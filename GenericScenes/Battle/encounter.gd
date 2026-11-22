class_name Encounter extends Resource

@export var sprite : Texture2D
@export var stats : StatHandler = StatHandler.new()
@export var level : PackedScene
@export var ai : AirHAI = AirHAI.new()

