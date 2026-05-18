extends Node2D

var life_time: float = 5.0

func _ready():
	$Timer.wait_time = life_time
	$Timer.timeout.connect(queue_free)
	add_to_group("death_markers")
