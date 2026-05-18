extends Area2D

var is_active: bool = false
var activation_cost_percent: float = 0.5

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if is_active: return
	if body.has_method("take_damage") and body.health > 0:
		var cost = body.max_health * activation_cost_percent
		if body.health > cost:
			body.take_damage(cost, self)
			activate_shrine()

func activate_shrine():
	is_active = true
	# 全屏公告
	var msg = "神坛已开启！所有幸存者将被传送至中央！"
	$UI/Announcement.text = msg
	# 传送所有单位
	for unit in get_tree().get_nodes_in_group("enemies"):
		unit.global_position = Vector2(500, 500)  # 神坛中心坐标
	# 封锁外围区域
	get_tree().call_group("walls", "set_disabled", true)
	# 启动缩圈
	$ShrinkCircle.start()
