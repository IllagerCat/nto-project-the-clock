extends AnimatedSprite2D

@onready var area: Area2D = $Area2D

func _ready():
	area.mouse_entered.connect(_mouse_enter)
	area.mouse_exited.connect(_mouse_exit)

func _mouse_enter():
	if (name == "Pause" and not SignalBus.pausedByButton) or \
	(name == "Freeze" and not Engine.time_scale == 0.5 and SignalBus.freezeBalance and not \
	SignalBus.pausedByButton) or \
	(name == "SpeedUp" and not Engine.time_scale == 2.0 and not SignalBus.pausedByButton):
		play("on_cover")

func _mouse_exit():
	if name == "Pause" or \
	(name == "Freeze" and not Engine.time_scale == 0.5 and SignalBus.freezeBalance and not \
	SignalBus.pausedByButton) or \
	(name == "SpeedUp" and not Engine.time_scale == 2.0 and not SignalBus.pausedByButton):
		play("default")
