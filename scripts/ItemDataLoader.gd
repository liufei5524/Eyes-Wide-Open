extends Node

var atlas_texture: Texture2D
var item_data:= {}

@onready var item_data_path = "res://data/item_data.json"

func _ready():
	load_items()

#加载物品	
func load_items():
	var file = FileAccess.open(item_data_path, FileAccess.READ)
	if file:
		var content = file.get_as_text()
		var json = JSON.parse_string(content)
		if json and json.has("items"):
			var all_items = json["items"]
			for item in all_items:
				item_data[str(item["id"])] = item
			print("成功加载 ", all_items.size(), " 个物品")
		else:
			print("JSON 解析失败")
	else:
		print("找不到 item_data.json 文件")

#根据物品id获取物品
func get_item_by_id(id: int):
	return item_data.get(str(id), {})
		
