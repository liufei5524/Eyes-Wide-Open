extends Node2D

var right_virtual_joystick_direction: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if right_virtual_joystick_direction:
		$Player.aim_weapon(right_virtual_joystick_direction)


func _on_ui_right_joystick_direction_changed(input_direction: Vector2) -> void:
	right_virtual_joystick_direction = input_direction.normalized()
