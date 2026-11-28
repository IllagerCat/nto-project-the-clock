extends CharacterBody2D

@onready var movingAnimation: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
var speed := 300.0
var direction := Vector2(0, 0)
var targets := []

func _ready():
	var config := ConfigFile.new()
	config.load("user://config.cfg")
	speed *= (config.get_value("improvements", "speedImprove", 0) + 1)
	SignalBus.task_clicked.connect(_on_task_clicked)

@warning_ignore("unused_parameter")
func _physics_process(delta: float):
	if SignalBus.pause:
		collision.set_deferred("disabled", true)
	elif collision.disabled:
		collision.set_deferred("disabled", false)
	
	if targets:
		movingAnimation.flip_h = true if direction.x == -1 else false
		if int(global_position.x) >= int(targets[0].x) - 20 and int(global_position.x) <= int(targets[0].x) + 20\
		and int(global_position.y) >= int(targets[0].y) - 10 and int(global_position.y) <= int(targets[0].y) + 10:
			global_position = targets[0]
			targets.pop_front()
		if targets:
			direction = _define_direction(targets[0])
		else:
			direction = Vector2(0, 0)
	velocity = direction * (speed / Engine.time_scale)
	movingAnimation.speed_scale = (1.0 / Engine.time_scale) * (speed / 300.0)
	if not SignalBus.pause:
		move_and_slide()
	else:
		movingAnimation.speed_scale = 0.0
	
	if direction == Vector2(0, 0):
		movingAnimation.play("idle")
	elif direction.y == 0:
		movingAnimation.play("walking")
	else:
		movingAnimation.play("ladder")

func _on_task_clicked(coords: Vector2, isLadder: bool):
	if isLadder:
		targets = [Vector2(int(coords.x), int(global_position.y)), \
		Vector2(int(coords.x), 0.0 if int(global_position.y) == -500 else -500.0)]
		if int(coords.x) == int(global_position.x):
			targets = [Vector2(int(global_position.x), 0.0 if int(global_position.y) <= int(coords.y) else -500.0)]
		elif int(coords.x) == -int(global_position.x):
			targets[0] = Vector2(global_position.x, \
			0.0 if int(global_position.y) >= int(coords.y) and int(global_position.y) != 0 \
			or int(global_position.y) == 0 else -500.0)
			targets[1] = Vector2(int(coords.x), targets[0].y)
			targets.append(Vector2(int(coords.x), 0.0 if targets[1].y == -500.0 else -500.0))
	
	elif int(coords.y) != int(global_position.y):
		targets = [Vector2(450.0, int(global_position.y)), Vector2(450.0, int(coords.y)), \
		Vector2(int(coords.x), int(coords.y))]
		if 900.0 - int(global_position.x) - int(coords.x) > abs(-900.0 - int(global_position.x) - int(coords.x)):
			targets = [Vector2(-450.0, int(global_position.y)), Vector2(-450.0, int(coords.y)), \
			Vector2(int(coords.x), int(coords.y))]
	
	elif int(coords.x) != int(global_position.x):
		targets = [Vector2(int(coords.x), int(coords.y))]
	
	else:
		targets = []

func _define_direction(target: Vector2):
	return Vector2(1 if int(target.x) > int(global_position.x) else \
	-1 if int(target.x) < int(global_position.x) else 0,
	1 if int(target.y) > int(global_position.y) else \
	-1 if int(target.y) < int(global_position.y) else 0)
