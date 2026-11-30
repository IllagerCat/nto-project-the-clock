extends Label


func _ready() -> void:
	var config := ConfigFile.new()
	config.load("user://config.cfg")
	var level: int = config.get_value("level", "levelNumber", 1)
	var coinsOnLevel: int = min(config.get_value("level", "coinsOnLevel", 0) + min(100 * (level - 1), 500), 50000)
	var coins: int = config.get_value("player", "coins", 0)
	text = str(coinsOnLevel)
	config.set_value("player", "coins", coins + coinsOnLevel)
	config.save("user://config.cfg")
