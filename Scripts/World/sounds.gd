extends Node

@onready var melodyAmbient: AudioStreamPlayer = $MelodyAmbient
@onready var clocksTicking: AudioStreamPlayer = $ClocksTicking


@warning_ignore("unused_parameter")
func _physics_process(delta: float):
	if SignalBus.pausedByButton:
		melodyAmbient.volume_db = -17.0
		clocksTicking.stream_paused = true
	elif melodyAmbient.volume_db == -17.0:
		melodyAmbient.volume_db = -6.0
		clocksTicking.stream_paused = false
