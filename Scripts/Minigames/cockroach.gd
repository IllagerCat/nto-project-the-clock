extends CharacterBody2D

@onready var cockroachArea: Area2D = $Ricochet
@export var direction: Vector2 = Vector2(0, -1)
var speed = 500.0
var directions := [Vector2(1.0, 0.0), Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(0.0, -1.0)]
var weights := [1.0, 1.0, 1.0, 1.0]
var chance = 0.0000000001

func _ready():
	cockroachArea.area_entered.connect(_ricochet)
	cockroachArea.input_event.connect(_input_event)

@warning_ignore("unused_parameter")
func _physics_process(delta: float):
	rotation_degrees = 90.0 if direction.x == 1.0 else -90.0 if direction.x == -1.0 \
	else 180.0 if direction.y == 1.0 else 0.0
	velocity = direction * speed
	if not SignalBus.pausedByButton:
		move_and_slide()
	
	if not SignalBus.pausedByButton and RandomNumberGenerator.new().rand_weighted([1.0 - chance, chance]):
		_recounting_weights()
		var index := RandomNumberGenerator.new().rand_weighted(weights)
		direction = directions[index]
		chance = 0.0000000001
	else:
		chance *= 1.1

func _ricochet(area: Area2D):
	if area.name == 'Ricochet':
		_recounting_weights()
		var index := RandomNumberGenerator.new().rand_weighted(weights)
		direction = directions[index]
	elif area.is_in_group('CockroachDeath'):
		queue_free()

func _recounting_weights():
	for index in range(len(directions)):
		if directions[index] == direction:
			weights[index] = 0.0
		elif weights[index] == 0.0:
			weights[index] = 1.0

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
	and not SignalBus.pausedByButton:
		get_parent().get_parent().needCockroachesKill -= 1
		get_tree().current_scene.get_node('Sounds').get_node('CockroachDeath').playing = true
		queue_free()
