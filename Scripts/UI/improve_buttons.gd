extends Area2D

@onready var buttonVariants: AnimatedSprite2D = $AnimatedSprite2D
var isPressed: bool = false
var config := ConfigFile.new()

func _ready():
	config.load("user://config.cfg")

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if isPressed:
			isPressed = false
			buttonVariants.play("default")
			config.load("user://config.cfg")
			config.set_value("player", "coins", config.get_value("player", "coins", 0) + 300)
			config.set_value("improvements", "speedImprove" if name == "SpeedImprove" \
			else "timeImprove" if name == "TimeImprove" else "gamesImprove", 0)
			config.save("user://config.cfg")
		else:
			if config.get_value("player", "coins", 0) >= 300:
				isPressed = true
				buttonVariants.play("pressed")
				config.load("user://config.cfg")
				config.set_value("player", "coins", config.get_value("player", "coins", 0) - 300)
				config.set_value("improvements", "speedImprove" if name == "SpeedImprove" \
				else "timeImprove" if name == "TimeImprove" else "gamesImprove", 1)
				config.save("user://config.cfg")

func _mouse_enter():
	
	if not isPressed:
		get_parent().get_node("Description").text = 'Увеличивает скорость персонажа' if name == "SpeedImprove" \
		else 'Увеличивает запас замедления времени' if name == 'TimeImprove' else 'Упрощает починку поломок'
		buttonVariants.play("on_cover")

func _mouse_exit():
	get_parent().get_node("Description").text = ''
	if not isPressed:
		buttonVariants.play("default")
