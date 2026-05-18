extends CanvasLayer

signal backpack_btn_pressed()			#打开关闭背包
signal loot_taken()						#拾取战利品
signal right_joystick_direction_changed(input_direction: Vector2) #右边方向盘滑动
@onready var backpack: Backpack = $Backpack
@onready var loot_bar: LootBar = $LootBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_backpack_btn_pressed() -> void:
	backpack.visible = !backpack.visible
	loot_bar.visible = false
	emit_signal("backpack_btn_pressed")



func _on_test_pressed() -> void:
	loot_bar.visible = true
	backpack.visible = true
	emit_signal("loot_taken")


func _on_right_virtual_joystick_direction_changed(input_direction: Vector2) -> void:
	emit_signal("right_joystick_direction_changed", input_direction)
