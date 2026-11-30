extends Node2D

@export var mistakePoint: PackedScene
@onready var timer := $Timer
@onready var mistakePointsContainer := $UI/Control/Mistakes
var mistakes = 0
var mistakesPos = [Vector2(75.0, 3.0), Vector2(0.0, 3.0), Vector2(-75.0, 3.0)]
var config := ConfigFile.new()

func _ready():
	SignalBus.freezeBalance = 0.0
	mistakes = 0
	config.load("user://config.cfg")
	config.set_value("level", "coinsOnLevel", 0)
	config.save("user://config.cfg")
	SignalBus.was_mistake.connect(_mistake)
	timer.timeout.connect(_win)
	SignalBus.pause = false

func _mistake():
	mistakes += 1
	var mistake = mistakePoint.instantiate()
	mistake.global_position = mistakesPos[mistakes - 1]
	mistakePointsContainer.add_child(mistake)
	if mistakes == 3:
		mistakes = 0
		SignalBus.pause = true
		timer.paused = true
		await get_tree().create_timer(1.0).timeout
		config.load("user://config.cfg")
		config.set_value("improvements", "speedImprove", 0)
		config.set_value("improvements", "timeImprove", 0)
		config.set_value("improvements", "gamesImprove", 0)
		config.save("user://config.cfg")
		get_tree().change_scene_to_file("res://Scenes/World/failure.tscn")

func _win():
	SignalBus.pause = true
	config.load("user://config.cfg")
	var level: int = config.get_value("level", "levelNumber", 1) + 1
	config.set_value("level", "levelNumber", level)
	config.set_value("improvements", "speedImprove", 0)
	config.set_value("improvements", "timeImprove", 0)
	config.set_value("improvements", "gamesImprove", 0)
	config.save("user://config.cfg")
	get_tree().change_scene_to_file("res://Scenes/World/winning.tscn")
