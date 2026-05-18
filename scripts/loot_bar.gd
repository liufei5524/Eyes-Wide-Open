extends Panel
class_name LootBar

# 声明信号
signal drag_started(drag_data: Dictionary)
signal loot_taken(item: Dictionary, slot_index: int)
signal all_loot_taken(items: Array)

@export var rows: int = 3
@export var cols: int = 6
@export var slot_size: int = 80

@onready var slot_container: GridContainer = $MarginContainer/SlotContainer
@onready var item_layer: Control = $MarginContainer/ItemLayer
@onready var take_all_btn: Button = $BottomBar/Control/TakeAllBtn

@onready var slot_scene = preload("res://scenes/slot.tscn")
var slot_icon = preload("res://asset/slot-light.png")

var slots: Array = []
var item_nodes: Array = []

# 拖拽相关
var dragging_node: TextureRect = null
var dragging_offset: Vector2 = Vector2.ZERO
var dragging_original_parent: Node = null
var dragging_original_position: Vector2 = Vector2.ZERO  # 记录原始位置
var dragging_original_z_index: int = 0
var drop_result: bool = false
var is_waiting_for_drop: bool = false


func _ready() -> void:
	create_loot_bar()
	add_test_item()

func _process(delta: float) -> void:
	if dragging_node:
		# 直接移动原物品
		dragging_node.global_position = get_global_mouse_position() - dragging_offset

# 添加测试物品
func add_test_item():
	var item_data = ItemDataLoader.get_item_by_id(0)
	if not item_data.is_empty():
		add_loot(item_data)
		
func create_loot_bar():
	for child in slot_container.get_children():
		child.queue_free()
	slots.clear()
	slot_container.columns = cols
	
	for i in range(rows * cols):
		var slot = slot_scene.instantiate()
		slot.slot_index = i
		slot.texture = slot_icon
		slot_container.add_child(slot)
		slots.append(slot)

func add_loot(item: Dictionary) -> bool:
	var shape_matrix = item.get("shape", [[1]])
	var shape_width = shape_matrix[0].size()
	var shape_height = shape_matrix.size()
	
	for start_y in range(rows - shape_height + 1):
		for start_x in range(cols - shape_width + 1):
			if can_place_at(shape_matrix, start_x, start_y):
				place_item(item, shape_matrix, start_x, start_y)
				return true
	return false

func can_place_at(shape_matrix: Array, start_x: int, start_y: int) -> bool:
	for y in range(shape_matrix.size()):
		for x in range(shape_matrix[y].size()):
			if shape_matrix[y][x] == 1:
				var idx = (start_y + y) * cols + (start_x + x)
				if idx >= slots.size() or slots[idx].has_item():
					return false
	return true

func place_item(item: Dictionary, shape_matrix: Array, start_x: int, start_y: int):
	var shape_width = shape_matrix[0].size()
	var shape_height = shape_matrix.size()
	
	# 标记所有占用的格子
	for y in range(shape_height):
		for x in range(shape_width):
			if shape_matrix[y][x] == 1:
				var idx = (start_y + y) * cols + (start_x + x)
				slots[idx].set_occupied(idx)
	
	var main_idx = start_y * cols + start_x
	slots[main_idx].set_as_main(item, [])
	
	var item_node: TextureRect = TextureRect.new()
	item_node.texture = load(item.get("icon", ""))
	item_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item_node.stretch_mode = TextureRect.STRETCH_SCALE
	
	var slot_container_pos = slot_container.global_position
	var slot_pos = Vector2(start_x * slot_size, start_y * slot_size)
	var slot_global = slot_container_pos + slot_pos
	
	item_node.size = Vector2(shape_width * slot_size, shape_height * slot_size)
	item_node.position = slot_global - global_position
	
	item_node.set_meta("item_data", item)
	item_node.set_meta("main_index", main_idx)
	item_node.set_meta("shape_matrix", shape_matrix)
	item_node.set_meta("start_pos", Vector2(start_x, start_y))
	
	item_node.gui_input.connect(_on_item_gui_input.bind(item_node))
	
	item_layer.add_child(item_node)
	item_nodes.append(item_node)

func _on_take_all_btn_pressed() -> void:
	take_all_item()

func take_all_item():
	var items = []
	for item_node in item_nodes.duplicate():
		var item = item_node.get_meta("item_data")
		items.append(item)
		
		var shape_matrix = item_node.get_meta("shape_matrix")
		var start_pos = item_node.get_meta("start_pos")
		
		for y in range(shape_matrix.size()):
			for x in range(shape_matrix[y].size()):
				if shape_matrix[y][x] == 1:
					var idx = (start_pos.y + y) * cols + (start_pos.x + x)
					slots[idx].clear_slot()
		
		item_node.queue_free()
	
	item_nodes.clear()
	
	if items.size() > 0:
		all_loot_taken.emit(items)

func has_loot() -> bool:
	return item_nodes.size() > 0

func _on_item_gui_input(event: InputEvent, item_node: TextureRect):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			start_drag(item_node)
		else:
			end_drag(item_node)

func start_drag(item_node: TextureRect):
	dragging_node = item_node
	dragging_original_parent = item_node.get_parent()
	dragging_original_position = item_node.position
	dragging_original_z_index = item_node.z_index
	
	dragging_offset = item_node.get_global_mouse_position() - item_node.global_position
	
	item_node.z_index = 100
	item_node.modulate = Color(1, 1, 1, 0.8)
	
	# 获取物品数据
	var item = item_node.get_meta("item_data")
	var shape_matrix = item_node.get_meta("shape_matrix")
	
	# 发出拖拽开始信号
	var drag_data = {
		"item": item,
		"shape_matrix": shape_matrix,
		"source_node": item_node,
		"source_index": item_node.get_meta("main_index")
	}
	is_waiting_for_drop = true
	drag_started.emit(drag_data)

func end_drag(item_node: TextureRect):
	if dragging_node == null:
		return
	
	# 等待背包返回结果（通过信号或直接检查）
	# 这里简化：延迟一帧后检查结果
	await get_tree().process_frame
	
	if drop_result:
		# 背包接受了物品
		var item = item_node.get_meta("item_data")
		var main_idx = item_node.get_meta("main_index")
		var shape_matrix = item_node.get_meta("shape_matrix")
		var start_pos = item_node.get_meta("start_pos")
		
		for y in range(shape_matrix.size()):
			for x in range(shape_matrix[y].size()):
				if shape_matrix[y][x] == 1:
					var idx = (start_pos.y + y) * cols + (start_pos.x + x)
					slots[idx].clear_slot()
		
		item_node.queue_free()
		item_nodes.erase(item_node)
		
		loot_taken.emit(item, main_idx)
	else:
		# 回到原位
		item_node.position = dragging_original_position
		item_node.z_index = dragging_original_z_index
		item_node.modulate = Color(1, 1, 1, 1)
	
	dragging_node = null
	drop_result = false
	is_waiting_for_drop = false  # 重置状态

# 由背包调用，设置拖拽结果
func set_drop_result(accepted: bool):
	drop_result = accepted
