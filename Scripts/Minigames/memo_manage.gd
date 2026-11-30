extends Node2D

@export var cardScene: PackedScene
@onready var helper := $Helper
@onready var gameTimer := $Timer
@onready var timebar := $TimeBar

var cardsTypes = [0, 0, 1, 1, 2, 2, 3, 3, 4]
var cardsPositions = \
[Vector2(-250.0, -130.0), \
Vector2(-125.0, -130.0), \
Vector2(0.0, -130.0), \
Vector2(125.0, -130.0), \
Vector2(250.0, -130.0), \
Vector2(-187.5, 43.0), \
Vector2(-62.5, 43.0), \
Vector2(62.5, 43.0), \
Vector2(187.5, 43.0)]
var openedCards = []
var canOpening = true

signal accept()
signal refuse()


func _enter_tree():
	var config := ConfigFile.new()
	config.load("user://config.cfg")
	if config.get_value("improvements", "gamesImprove", 0):
		cardsPositions.erase(Vector2(-250.0, -130.0))
		cardsPositions.erase(Vector2(250.0, -130.0))
		cardsTypes.erase(0)
		cardsTypes.erase(0)
	cardsTypes.shuffle()

func _ready():
	helper.timeout.connect(_access)
	var config := ConfigFile.new()
	config.load("user://config.cfg")
	var level: int = config.get_value("level", "levelNumber", 1)
	gameTimer.wait_time = randf_range(10.0 / (float(level) / (float(level) + 1)), 20.0 / (float(level) / (float(level) + 1)))
	gameTimer.timeout.connect(_failure)
	timebar.max_value = gameTimer.wait_time
	gameTimer.start()
	for cardIndex in range(cardsTypes.size()):
		var card = cardScene.instantiate()
		card.global_position = cardsPositions[cardIndex]
		card.cardType = cardsTypes[cardIndex]
		add_child(card)

@warning_ignore("unused_parameter")
func _physics_process(delta: float):
	if openedCards.size() == 2:
		canOpening = false
		if helper.is_stopped():
			helper.start()
	if cardsPositions.size() == openedCards.size() and openedCards.size() == 1:
		gameTimer.paused = true
		await get_tree().create_timer(1.0).timeout
		var config := ConfigFile.new()
		config.load("user://config.cfg")
		config.set_value("level", "coinsOnLevel", config.get_value("level", "coinsOnLevel", 0) + 100)
		config.save("user://config.cfg")
		SignalBus.pause = false
		SignalBus.is_minigame = false
		queue_free()
	timebar.value = gameTimer.time_left
	
	if SignalBus.pausedByButton:
		gameTimer.paused = true
	elif gameTimer.paused:
		gameTimer.paused = false

func _access():
	if openedCards[0][0] == openedCards[1][0]:
		accept.emit()
		cardsPositions.erase(Vector2(openedCards[0][1].x, \
		openedCards[0][1].y - get_tree().current_scene.get_node('Camera').global_position.y))
		cardsPositions.erase(Vector2(openedCards[1][1].x, \
		openedCards[1][1].y - get_tree().current_scene.get_node('Camera').global_position.y))
		openedCards = []
		canOpening = true
	else:
		refuse.emit()
		get_tree().current_scene.get_node('Sounds').get_node('Failure').playing = true
		openedCards = []
		canOpening = true

func _failure():
	SignalBus.was_mistake.emit()
	SignalBus.pause = false
	get_tree().current_scene.get_node('Sounds').get_node('Failure').playing = true
	queue_free()
