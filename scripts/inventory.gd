extends Control
class_name Inventory

@onready var background: TextureRect = $Background

@onready var slot_scene = preload("res://scenes/slot.tscn")
@onready var item_scene = preload("res://scenes/item.tscn")

var grid_container: Control					#自定义网格容器
var grid_arry:= []							#槽位索引
var item_hold:Item = null					#当前持有的物品
var current_slot = null						#当前鼠标所在槽位
var 	can_place:= false						#当前物品是否可以放置
var icon_anchor: Vector2						#当前物品左上角锚点缓存

var columns:= 10								#列数
var rows:= 5									#行数
var slot_size:= Vector2(70, 70)				#槽位大小
var slot_spacing:= Vector2(0, 0)				#槽位间隔
var grid_start_pos:= Vector2(0, 140)			#网格在背景中的起始位置

var unlocked_slots:= {}
var expansion_mode:= false
var expansion_slots:= {}
var center_start_slots:= 9


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	#init_grid_container()
	#init_center_grid()

func init_grid_container():
	grid_container = Control.new()
	grid_container.name = "CustomGridContainer"
	grid_container.custom_minimum_size = Vector2(columns * (slot_size.x + slot_spacing.x), rows * (slot_size.y + slot_spacing.y))
	background.add_child(grid_container)
	
	var grid_width = columns * (slot_size.x + slot_spacing.x)
	var center_x = (background.size.x - grid_width) / 2
	var center_y = grid_start_pos.y
	grid_container.position = Vector2(center_x, center_y)
	
func init_center_grid():
	var center_start_row = int((rows - 3) /2)
	var center_start_col = int((columns - 3) /2)
	var center_start_id = center_start_row * columns + center_start_col

	for row in range(3):
		for col in range(3):
			var slot_id = center_start_id + row * columns + col
			create_slot_by_id(slot_id)
			unlocked_slots[slot_id] = true
	
func create_slot_by_id(slot_id: int):
	var new_slot = slot_scene.instantiate()
	new_slot.slot_id = slot_id
	var slot_x = (slot_id % columns -1 ) * slot_size.x
	var slot_y = int(slot_id / columns) * slot_size.y

	new_slot.position = Vector2(slot_x, slot_y)
	
	grid_container.add_child(new_slot)
	grid_arry.push_back(new_slot)
	new_slot.slot_entered.connect(_on_slot_mouse_entered)
	new_slot.slot_exited.connect(_on_slot_mouse_exited)
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_get_item_pressed() -> void:
	load_item()

func unlock_expansion_slot(slot_id: int):
	if expansion_slots.has(slot_id):
		var slot = expansion_slots[slot_id]

func create_next_slot():
	var new_slot: Slot = slot_scene.instantiate()
	new_slot.slot_id = grid_arry.size()
	
	var row = grid_arry.size() / columns
	var col = grid_arry.size() % columns
	var slot_pos = Vector2(
		col * (slot_size.x + slot_spacing.x),
		row * (slot_size.y + slot_spacing.y)
	)
	
	new_slot.postion = slot_pos
	grid_container.add_child(new_slot)
	grid_arry.push_back(new_slot)
	new_slot.slot_entered.connect(_on_slot_mouse_entered)
	new_slot.slot_exited.connect(_on_slot_mouse_exited)

func _on_slot_mouse_entered(a_slot):
	if expansion_mode:
		return
		
	icon_anchor = Vector2(10000, 100000)
	current_slot = a_slot
	#if item_hold:
		#can_place_item_at_slot(current_slot)
		#update_perview_highlights.call_deferred(current_slot)

func _on_slot_mouse_exited(a_slot):
	if expansion_mode:
		return
	
	clear_all_slot_highlights()
	if not grid_container.get_global_rect().has_point(get_global_mouse_position()):
		current_slot = null
	
func _on_expansion_slot_pressed() -> void:
	expansion_mode = !expansion_mode
		
func load_item():
	if item_hold:
		item_hold.queue_free()
	var new_item = item_scene.instantiate()
	new_item.load_item(randi_range(1,2))
	new_item.selected = true
	item_hold = new_item
	
	background.add_child(new_item)

func can_place_item_at_slot(a_slot):
	for grid in item_hold.item_grids:
		var grid_to_check = a_slot.slot_id + grid[0] + grid[1] * columns
		var line_switch_check = a_slot.slot_id / columns + grid[0]
		if  line_switch_check < 0 or line_switch_check >= columns:
			can_place = false
			return
			
		if 	grid_to_check < 0 or grid_to_check >= grid_arry.size():
			can_place = false
			return
			
		if not grid_arry[grid_to_check]:
			can_place = false
			return
			
		if not unlocked_slots.has(grid_to_check):
			can_place = false
			return
			
		if not grid_arry[grid_to_check].state ==  grid_arry[grid_to_check].State.TAKEN:
			can_place = false
			return
			
		can_place = true	
			
			
func update_perview_highlights(a_slot):
	for grid in item_hold.item_grids:
		var grid_to_check = a_slot.slot_id + grid[0] + grid[1] * columns
		if grid_to_check < 0 or grid_to_check >= grid_arry.size():
			pass
	
	
func place_item():
	if not can_place or not current_slot:
		return
	
	item_hold.get_parent().remove_child(item_hold)
	grid_container.add_child(item_hold)	
	
	item_hold.global_position = get_global_mouse_position()		
	
	var calculated_grid_id = current_slot.slot_id + icon_anchor.x * columns + icon_anchor.y
	item_hold._snap_to(grid_arry[calculated_grid_id].global_position)
	
	
	item_hold.grid_anchor = current_slot
	for grid in item_hold.item_grid:
		var grid_to_check = current_slot.slot_id + grid[0] + grid[1] * columns
		if grid_to_check < grid_arry.size() and grid_arry[grid_to_check]:
			grid_arry[grid_to_check].state = grid_arry[grid_to_check].State.TAKEN
			grid_arry[grid_to_check].item_stored = item_hold
			
	item_hold = null
	clear_all_slot_highlights();
	
	
func clear_all_slot_highlights():
	pass
	
	
func pick_item():
	if not current_slot or not current_slot.	item_stored:
		return
		
	item_hold = current_slot.item_stored
