extends Node2D

@export var cockroachScene: PackedScene
@onready var gameTimer := $Timer
@onready var timebar := $TimeBar
@onready var cockroachesLeft := $CockroachesLeft

var spawnProperties = \
[[Vector2(-310.0, 150.0), Vector2(1.0, 0.0)],\
[Vector2(310.0, 150.0), Vector2(-1.0, 0.0)], \
[Vector2(-310.0, 0.0), Vector2(1.0, 0.0)], \
[Vector2(310.0, 0.0), Vector2(-1.0, 0.0)], \
[Vector2(-310.0, -150.0), Vector2(1.0, 0.0)], \
[Vector2(310.0, -150.0), Vector2(-1.0, 0.0)], \
[Vector2(150.0, -200.0), Vector2(0.0, 1.0)], \
[Vector2(0.0, -200.0), Vector2(0.0, 1.0)], \
[Vector2(-150.0, -200.0), Vector2(0.0, 1.0)]]
var needCockroachesKill: int
var config := ConfigFile.new()
var level: int = 1
var chanceCoef: float = 0.02

func _ready():
	config.load("user://config.cfg")
	level = config.get_value("level", "levelNumber", 1)
	needCockroachesKill = 4 + int(level * 1.5)
	gameTimer.wait_time = 25.0 + level
	gameTimer.timeout.connect(_failure)
	timebar.max_value = gameTimer.wait_time
	gameTimer.start()

@warning_ignore("unused_parameter")
func _physics_process(delta: float):
	cockroachesLeft.text = str(needCockroachesKill)
	if needCockroachesKill <= 0:
		config.set_value("level", "coinsOnLevel", config.get_value("level", "coinsOnLevel", 0) + 100)
		config.save("user://config.cfg")
		SignalBus.pause = false
		SignalBus.is_minigame = false
		queue_free()
	if not SignalBus.pausedByButton and \
	not RandomNumberGenerator.new().rand_weighted([max(chanceCoef, chanceCoef * (level - 1)), \
	1.0 - max(chanceCoef, chanceCoef * (level - 1))]):
		var properties: Array = spawnProperties.pick_random()
		var cockroach = cockroachScene.instantiate()
		cockroach.global_position = properties[0]
		cockroach.direction = properties[1]
		cockroach.speed = 100.0 * level / (config.get_value("improvements", "gamesImprove", 0) + 1)
		get_node("CockroachContainer").add_child(cockroach)
	timebar.value = gameTimer.time_left
	
	if SignalBus.pausedByButton:
		gameTimer.paused = true
	elif gameTimer.paused:
		gameTimer.paused = false

func _failure():
	SignalBus.was_mistake.emit()
	SignalBus.pause = false
	get_tree().current_scene.get_node('Sounds').get_node('Failure').playing = true
	queue_free()
