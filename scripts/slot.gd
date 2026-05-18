extends TextureRect
class_name Slot

signal clicked(slot_index: int)

var slot_index: int = -1
var is_occupied: bool = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_mouse_entered():
	pass

func _on_mouse_exited():
	pass

func _input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if get_global_rect().has_point(get_global_mouse_position()):
			clicked.emit(slot_index)

func set_occupied(master_index: int):
	is_occupied = true

func set_as_main(item: Dictionary, occupied_indices: Array):
	is_occupied = true

func clear_slot():
	is_occupied = false
				
# 添加 has_item 函数
func has_item() -> bool:
	return is_occupied

func set_highlight(active: bool):
	if active:
		modulate = Color(1.2, 1.2, 1.2)  # 变亮
	else:
		modulate = Color.WHITE
