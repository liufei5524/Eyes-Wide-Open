extends Node2D

# ========== 地图参数 ==========
@export var map_size: Vector2 = Vector2(2000, 2000)
@export var player_scene: PackedScene
@export var ai_scene: PackedScene
@export var ai_count: int = 6

# 迷雾参数
@export var fog_distance: float = 350.0  # 视野半径

# 固定8个外围出生点
var spawn_points = [
	Vector2(100, 100), Vector2(1000, 100), Vector2(1900, 100),
	Vector2(100, 1000), Vector2(1900, 1000),
	Vector2(100, 1900), Vector2(1000, 1900), Vector2(1900, 1900)
]

var player: Node2D
var ai_container: Node2D
var fog_material: ShaderMaterial
var explore_image: Image
var explore_texture: ImageTexture

func _ready():
	randomize()
	
	# 设置迷雾
	setup_fog()
	
	# 设置出生点
	var available_spawn_points = spawn_points.duplicate()
	available_spawn_points.shuffle()
	
	spawn_player(available_spawn_points)
	spawn_ais(available_spawn_points)

# 设置迷雾系统
func setup_fog():
	var fog_layer = $FogLayer
	if fog_layer:
		fog_material = fog_layer.material
		if fog_material:
			# 视野半径 = 350 / 2000 = 0.175
			var view_radius = 350.0 / map_size.x
			fog_material.set_shader_parameter("view_radius", view_radius)
			print("迷雾已启动，视野半径: ", view_radius)

# 更新迷雾（每帧调用）
func update_fog():
	if not fog_material or not player:
		return
	
	fog_material.set_shader_parameter("player_world_pos", player.global_position)
	fog_material.set_shader_parameter("view_radius", fog_distance)
	
# 记录已探索区域
func record_explored_area(center: Vector2):
	if not explore_image:
		return
	
	var cx = int(center.x)
	var cy = int(center.y)
	var r = int(fog_distance)
	
	var x_start = max(0, cx - r)
	var x_end = min(int(map_size.x), cx + r)
	var y_start = max(0, cy - r)
	var y_end = min(int(map_size.y), cy + r)
	
	for x in range(x_start, x_end):
		for y in range(y_start, y_end):
			var dx = x - cx
			var dy = y - cy
			if dx*dx + dy*dy <= r*r:
				explore_image.set_pixel(x, y, Color.WHITE)
	
	explore_texture.update(explore_image)
	if fog_material:
		fog_material.set_shader_parameter("explore_texture", explore_texture)

func _process(delta):
	update_fog()

func spawn_player(available_spawn_points):
	if player_scene == null:
		print("错误：请设置 player_scene")
		return
	
	var spawn_pos = available_spawn_points.pop_front()
	player = player_scene.instantiate()
	player.global_position = spawn_pos
	add_child(player)
	print("玩家出生在: ", spawn_pos)

func spawn_ais(available_spawn_points):
	if ai_scene == null:
		print("错误：请设置 ai_scene")
		return
	
	ai_container = Node2D.new()
	ai_container.name = "AI_Container"
	add_child(ai_container)
	
	for i in range(ai_count):
		if available_spawn_points.is_empty():
			break
		var spawn_pos = available_spawn_points.pop_front()
		var ai = ai_scene.instantiate()
		ai.global_position = spawn_pos
		ai_container.add_child(ai)
		print("AI", i+1, " 出生在: ", spawn_pos)

func get_alive_ais() -> Array:
	var alive = []
	if ai_container:
		for ai in ai_container.get_children():
			if is_instance_valid(ai):
				alive.append(ai)
	return alive

func check_game_over():
	if player == null or not is_instance_valid(player):
		print("游戏结束：玩家死亡")
		get_tree().reload_current_scene()
		return
	
	var alive_ais = get_alive_ais()
	if alive_ais.is_empty():
		print("游戏胜利：消灭所有AI")
		get_tree().reload_current_scene()
