extends Area2D

var speed: float = 200.0
var direction: Vector2 = Vector2.RIGHT
var damage: float = 12.0
var source: Node2D = null

@onready var animated_sprite = $AnimatedSprite2D
@onready var life_timer = $LifeTimer

func _ready():
	# 设置动画
	if animated_sprite and animated_sprite.sprite_frames:
		animated_sprite.play("fly")
	
	# 生命周期
	life_timer.timeout.connect(queue_free)
	life_timer.start()
	
	# 碰撞信号
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func _process(delta):
	position += direction * speed * delta
	rotation = direction.angle()

func _on_area_entered(area: Area2D):
	if area == source:
		return
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()

func _on_body_entered(body: Node2D):
	if body == source:
		return
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
