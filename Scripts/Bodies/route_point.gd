extends Area2D

@export var memoScene: PackedScene
@export var runningCockroachesScene: PackedScene

func _ready():
	if name != 'Ladder1Area' and name != 'Ladder2Area':
		body_entered.connect(_task_start)

func _input_event(_viewport, event, _shape_idx):
	if not SignalBus.pause:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			SignalBus.task_clicked.emit(global_position, name == 'Ladder1Area' or name == 'Ladder2Area')

func _mouse_enter():
	if not SignalBus.pause:
		if name == 'Ladder1Area' or name == 'Ladder2Area':
			get_parent().get_node('AnimatedSprite2D').play('mouse_entered')
		else:
			get_parent().scale = Vector2(1.1, 1.1)

func _mouse_exit():
	if not SignalBus.pause:
		if name == 'Ladder1Area' or name == 'Ladder2Area':
			get_parent().get_node('AnimatedSprite2D').play('default')
	if get_parent().name == 'Point':
		get_parent().scale = Vector2(1.0, 1.0)

func _task_start(body):
	if body.name == 'Player':
		if global_position in body.targets:
			SignalBus.pause = true
			SignalBus.is_minigame = true
			var minigameVariant = RandomNumberGenerator.new().rand_weighted([1.0, 1.0, 1.0])
			if minigameVariant == 0:
				var memo = memoScene.instantiate()
				var cam_pos = get_tree().current_scene.get_node('Camera').global_position
				get_tree().current_scene.add_child.call_deferred(memo)
				memo.set_deferred("global_position", cam_pos)
				get_parent().queue_free()
			else:
				var runningCockroaches = runningCockroachesScene.instantiate()
				var cam_pos = get_tree().current_scene.get_node('Camera').global_position
				get_tree().current_scene.add_child.call_deferred(runningCockroaches)
				runningCockroaches.set_deferred("global_position", cam_pos)
				get_parent().queue_free()
