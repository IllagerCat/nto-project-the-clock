extends Node

var pause = false
var pausedByButton = false
var is_minigame = false
var freezeBalance = 0.0

@warning_ignore("unused_signal")
signal task_clicked(coords: Vector2, isLadder: bool)
@warning_ignore("unused_signal")
signal was_mistake()
