extends Panel
class_name	Backpack

signal bag_closed
signal bag_opened

@export var rows: int = 6
@export var cols: int = 6
@export var slot_size: int = 80

@onready var slot_container: GridContainer = $MarginContainer/SlotContainer
@onready var item_layer: Control = $MarginContainer/ItemLayer
@onready var slot_scene = preload("res://scenes/slot.tscn")

var slot_icon = preload("res://asset/slot-normal.png")

var slots: Array = []
var item_nodes: Array = []  # 存储跨格物品图片节点

# 拖拽相关（从战利品栏拖入）
var is_waiting_for_drop: bool = false
var pending_drag_data: Dictionary = {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	create_inventory()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func create_inventory():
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

# ========== 战利品栏拖拽处理 ==========

# 战利品栏开始拖拽，高亮可放置区域
func _on_loot_drag_started(drag_data: Dictionary):
	pending_drag_data = drag_data
	is_waiting_for_drop = true
	
	var shape_matrix = drag_data["shape_matrix"]
	var shape_width = shape_matrix[0].size()
	var shape_height = shape_matrix.size()
	
	clear_all_highlight()
	highlight_placeable_areas(shape_matrix)

# 检查指定位置是否可以放置
func can_place_at(shape_matrix: Array, start_x: int, start_y: int) -> bool:
	for y in range(shape_matrix.size()):
		for x in range(shape_matrix[y].size()):
			if shape_matrix[y][x] == 1:
				var idx = (start_y + y) * cols + (start_x + x)
				if idx >= slots.size() or slots[idx].has_item():
					return false
	return true

# 高亮指定区域的所有格子
func highlight_area(shape_matrix: Array, start_x: int, start_y: int):
	for y in range(shape_matrix.size()):
		for x in range(shape_matrix[y].size()):
			if shape_matrix[y][x] == 1:
				var idx = (start_y + y) * cols + (start_x + x)
				slots[idx].set_highlight(true)

# 清除所有高亮
func clear_all_highlight():
	for slot in slots:
		slot.set_highlight(false)

# 放置物品到背包（创建图片节点覆盖多个格子）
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
	
	# 创建物品图片节点
	var item_node = TextureRect.new()
	item_node.texture = load(item.get("icon", ""))
	item_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item_node.stretch_mode = TextureRect.STRETCH_SCALE
	
	var slot_container_pos = slot_container.global_position
	var slot_pos = Vector2(start_x * slot_size, start_y * slot_size)
	var slot_global = slot_container_pos + slot_pos
	
	item_node.size = Vector2(shape_width * slot_size, shape_height * slot_size)
	item_node.position = slot_global - global_position
	
	item_node.set_meta("item_data", item)
	item_node.set_meta("shape_matrix", shape_matrix)
	item_node.set_meta("start_pos", Vector2(start_x, start_y))
	
	item_layer.add_child(item_node)
	item_nodes.append(item_node)

# 获取拖拽等待状态
func is_waiting_for_drag_drop() -> bool:
	return is_waiting_for_drop

# 取消拖拽
func cancel_drag():
	clear_all_highlight()
	is_waiting_for_drop = false
	pending_drag_data = {}

# ========== 背包内部功能 ==========

func add_item(item: Dictionary) -> bool:
	var shape_matrix = item.get("shape", [[1]])
	var shape_width = shape_matrix[0].size()
	var shape_height = shape_matrix.size()
	
	for y in range(rows - shape_height + 1):
		for x in range(cols - shape_width + 1):
			if can_place_at(shape_matrix, x, y):
				place_item(item, shape_matrix, x, y)
				return true
	return false

func remove_item(slot_index: int):
	if slot_index >= 0 and slot_index < slots.size():
		var slot = slots[slot_index]
		if slot.is_main_slot():
			var master_idx = slot.get_master_index()
			# 清除所有占用格子
			for i in range(slots.size()):
				if slots[i].get_master_index() == master_idx:
					slots[i].clear_slot()
			# 清除物品图片节点
			for node in item_nodes:
				if node.get_meta("main_index", -1) == master_idx:
					node.queue_free()
					item_nodes.erase(node)
					break

func clear_all():
	for slot in slots:
		slot.clear_slot()
	for node in item_nodes:
		node.queue_free()
	item_nodes.clear()

func auto_sort():
	# 简单整理：收集所有物品
	var items = []
	for node in item_nodes:
		var item = node.get_meta("item_data")
		var shape_matrix = node.get_meta("shape_matrix")
		items.append({"item": item, "shape": shape_matrix})
	
	clear_all()
	
	# 按大小排序后重新放置
	items.sort_custom(func(a, b): return a["item"].get("damage", 0) > b["item"].get("damage", 0))
	
	for item_data in items:
		add_item(item_data["item"])

# ========== 按钮功能 ==========

func _on_close_pressed():
	close()

func _on_sort_pressed():
	auto_sort()

func _on_discard_pressed():
	# 进入丢弃模式
	pass

func _on_expand_pressed():
	print("扩展背包")

# ========== 外部调用 ==========

func open():
	visible = true
	bag_opened.emit()

func close():
	visible = false
	bag_closed.emit()

func has_item() -> bool:
	return item_nodes.size() > 0

func get_item_count() -> int:
	return item_nodes.size()

# 由 Game 调用的高亮函数
func highlight_placeable_areas(shape_matrix: Array):
	clear_all_highlight()
	var shape_height = shape_matrix.size()
	var shape_width = shape_matrix[0].size()
	
	for y in range(rows - shape_height + 1):
		for x in range(cols - shape_width + 1):
			if can_place_at(shape_matrix, x, y):
				highlight_area(shape_matrix, x, y)

# 由 Game 调用的放置尝试
func try_place_drag_item(mouse_pos: Vector2) -> bool:
	if not is_waiting_for_drop:
		return false
	
	var shape_matrix = pending_drag_data["shape_matrix"]
	var shape_height = shape_matrix.size()
	var shape_width = shape_matrix[0].size()
	
	# 使用绝对坐标计算鼠标在格子容器上的位置
	var slot_container_global = slot_container.global_position
	var local_x = mouse_pos.x - slot_container_global.x
	var local_y = mouse_pos.y - slot_container_global.y
	
	var grid_x = floor(local_x / slot_size)
	var grid_y = floor(local_y / slot_size)
	
	# 边界检查
	if grid_x < 0 or grid_y < 0 or grid_x + shape_width > cols or grid_y + shape_height > rows:
		clear_all_highlight()
		is_waiting_for_drop = false
		return false
	
	if can_place_at(shape_matrix, grid_x, grid_y):
		place_item(pending_drag_data["item"], shape_matrix, grid_x, grid_y)
		clear_all_highlight()
		is_waiting_for_drop = false
		return true
	
	clear_all_highlight()
	is_waiting_for_drop = false
	return false
