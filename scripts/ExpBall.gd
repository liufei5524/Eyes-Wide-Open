extends Area2D

@export var exp_amount: int = 5

func _ready():
	add_to_group("exp_balls")
	$AttractTimer.wait_time = 0.2
	$AttractTimer.timeout.connect(_on_attract_timer_timeout)

func _on_attract_timer_timeout():
	var nearest = null
	var nearest_dist = INF
	for unit in get_tree().get_nodes_in_group("enemies"):
		var dist = global_position.distance_to(unit.global_position)
		if dist < 150 and dist < nearest_dist:
			nearest = unit
			nearest_dist = dist
	if nearest:
		var dir = (nearest.global_position - global_position).normalized()
		position += dir * 5
