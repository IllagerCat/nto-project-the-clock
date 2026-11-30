extends TextureProgressBar

@onready var timer: Timer = get_parent().get_node('Timer')

func _ready():
	var config := ConfigFile.new()
	config.load("user://config.cfg")
	timer.wait_time = randf_range(4.0, 7.0) + (10 - (config.get_value("level", "levelNumber", 1) * 2))
	max_value = timer.wait_time
	timer.timeout.connect(_deleting)
	timer.start()

@warning_ignore("unused_parameter")
func _process(delta: float):
	value = timer.time_left
	if SignalBus.pause:
		timer.paused = true
	elif timer.paused:
		timer.paused = false

func _deleting():
	SignalBus.was_mistake.emit()
	get_tree().current_scene.get_node('Sounds').get_node('Failure').playing = true
	get_parent().queue_free()
