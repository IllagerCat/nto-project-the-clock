extends TextureProgressBar

var timer: Timer

func _ready():
	timer = get_tree().current_scene.get_node('Timer')
	var config := ConfigFile.new()
	config.load("user://config.cfg")
	var level: int = config.get_value("level", "levelNumber", 1)
	timer.wait_time = min(30 * (level - 1) + 60, 180)
	self.max_value = timer.wait_time
	timer.start()

func _process(_delta: float):
	if SignalBus.pause:
		timer.paused = true
	elif timer.paused:
		timer.paused = false
	self.value = timer.time_left
