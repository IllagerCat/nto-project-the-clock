extends Area2D

@onready var buttonVariants: AnimatedSprite2D = $AnimatedSprite2D
var isPressed: bool = false
var config := ConfigFile.new()
var moneyLabel: Label
var costs: Dictionary = {'speedImprove': 200, 'timeImprove': 500, 'gamesImprove': 1000}
var descriptions: Dictionary = {'speedImprove': 'Увеличивает скорость персонажа.\nСтоимость: 200', \
'timeImprove': 'Увеличивает запас замедления времени.\nСтоимость: 500', \
'gamesImprove': 'Упрощает починку поломок.\nСтоимость: 1000'}

func _ready():
	moneyLabel = get_parent().get_node('Money')
	config.load("user://config.cfg")
	buttonVariants.play("default")

@warning_ignore("unused_parameter")
func _physics_process(delta: float):
	config.load("user://config.cfg")
	moneyLabel.text = str(config.get_value("player", "coins", 0))

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if isPressed:
			isPressed = false
			buttonVariants.play("default")
			config.set_value("player", "coins", config.get_value("player", "coins", 0) + costs[name])
			config.set_value("improvements", name, 0)
			config.save("user://config.cfg")
		else:
			if config.get_value("player", "coins", 0) >= costs[name]:
				isPressed = true
				buttonVariants.play("pressed")
				config.set_value("player", "coins", config.get_value("player", "coins", 0) - costs[name])
				config.set_value("improvements", name, 1)
				config.save("user://config.cfg")
			else:
				get_parent().get_node('CantBuy').playing = true

func _mouse_enter():
	if not isPressed:
		get_parent().get_node("Description").text = descriptions[name]
		get_parent().get_node("Description").label_settings.font_color = Color(1.0, 1.0, 1.0, 1.0) \
		if config.get_value("player", "coins", 0) >= costs[name] else Color(1.0, 0.307, 0.294, 1.0)
		buttonVariants.play("on_cover")

func _mouse_exit():
	get_parent().get_node("Description").text = ''
	if not isPressed:
		buttonVariants.play("default")
