class_name Encounter extends Resource

@export var sprite : Texture2D = preload("res://textures/Dudes/turtle.png")
@export var stats : StatHandler = StatHandler.new()
@export var level : PackedScene
@export var ai : AirHAI = AirHAI.new()

