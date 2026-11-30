extends Node2D

@export var pauseMenuScene: PackedScene
@onready var pauseButton := $Pause/Area2D
@onready var freezeButton := $Freeze/Area2D
@onready var speedUpButton := $SpeedUp/Area2D
var blocked = true
var freezeBalanceBar: TextureProgressBar
var maxFreezeBalance: float

func _ready():
	var config := ConfigFile.new()
	config.load("user://config.cfg")
	var level = config.get_value("level", "levelNumber", 0)
	maxFreezeBalance = 5.0 * (config.get_value("improvements", "timeImprove", 0) + 1)
	freezeBalanceBar = get_parent().get_node("FreezeBar")
	freezeBalanceBar.max_value = maxFreezeBalance
	pauseButton.input_event.connect(_pause)
	if level > 1:
		freezeButton.input_event.connect(_freeze)
		speedUpButton.input_event.connect(_speedUp)
	else:
		freezeButton.get_parent().visible = false
		speedUpButton.get_parent().visible = false
		freezeBalanceBar.visible = false
		freezeBalanceBar.get_parent().get_node('FreezeTimeIcon').visible = false

@warning_ignore("unused_parameter")
func _physics_process(delta: float):
	freezeBalanceBar.value = SignalBus.freezeBalance
	if Engine.time_scale == 0.5:
		if SignalBus.freezeBalance <= 0.0:
			SignalBus.freezeBalance = 0.0
			Engine.time_scale = 1.0
			get_node("Freeze").play("blocked")
			blocked = true
		else:
			if not SignalBus.pausedByButton:
				SignalBus.freezeBalance -= (delta / Engine.time_scale)
	elif Engine.time_scale == 2.0:
		if not SignalBus.pausedByButton:
				SignalBus.freezeBalance += (delta / Engine.time_scale)
	
	if SignalBus.freezeBalance > 0.0 and blocked:
		get_node("Freeze").play("default")
		blocked = false
	
	if SignalBus.freezeBalance >= maxFreezeBalance:
		SignalBus.freezeBalance = maxFreezeBalance

func _pause(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and \
	not SignalBus.pausedByButton:
		SignalBus.pause = true
		SignalBus.pausedByButton = true
		var pauseMenu = pauseMenuScene.instantiate()
		var cam_pos = get_tree().current_scene.get_node('Camera').global_position
		get_tree().current_scene.add_child.call_deferred(pauseMenu)
		pauseMenu.set_deferred("global_position", cam_pos)

func _freeze(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and \
	not SignalBus.pausedByButton and SignalBus.freezeBalance:
		if Engine.time_scale != 0.5:
			if Engine.time_scale == 2.0:
				get_node("SpeedUp").play("default")
			Engine.time_scale = 0.5
			get_node("Freeze").play("pressed")
		else:
			Engine.time_scale = 1.0
			get_node("Freeze").play("default")

func _speedUp(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and \
	not SignalBus.pausedByButton:
		if Engine.time_scale != 2.0:
			if Engine.time_scale == 0.5:
				get_node("Freeze").play("default")
			Engine.time_scale = 2.0
			get_node("SpeedUp").play("pressed")
		else:
			Engine.time_scale = 1.0
			get_node("SpeedUp").play("default")
