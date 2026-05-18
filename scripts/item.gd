extends Node2D
class_name Item

var item_id: String						#物品ID
var item_grid:= []					#物品形状：由若干[dx, dy]的相对锚坐标组成
var selected:= false					#是否被玩家拿在手上
var grid_anchor = null				#放置后记录的锚点槽位


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#被拿起时，跟随鼠标平滑移动
	if selected:
		global_position = lerp(global_position, get_global_mouse_position(), 25 * delta)
		
func load_item(item_id : int) -> void:
	var iconImage = ItemDataLoader.get_item_by_id(item_id)
	if iconImage:
		$Icon.texture = iconImage
		
	
