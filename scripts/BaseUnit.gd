class_name BaseUnit
extends CharacterBody2D

# ========== 基础属性 ==========
@export var max_health: int = 100
@export var move_speed: float = 150.0
@export var shoot_range: float = 200.0
@export var damage_base: float = 12.0
@export var shoot_cooldown: float = 0.6
@export var bullet_count: int = 1
@export var bullet_scene: PackedScene
@export var test_shoot: bool = false

# ========== 内部变量 ==========
var health: int = max_health
var can_shoot: bool = true
var current_target: Node2D = null
var is_dead: bool = false

# ========== 信号 ==========
signal health_changed(current_health, max_health)
signal died(source)

func _ready():
	add_to_group("enemies")
	
	# 自动加载子弹场景
	if not bullet_scene:
		bullet_scene = preload("res://scenes/Bullet.tscn")
	
	# 设置射击定时器
	if $ShootTimer:
		$ShootTimer.wait_time = shoot_cooldown
		$ShootTimer.timeout.connect(_on_shoot_timer_timeout)
	
	# 设置自动射击定时器
	if $AutoShootTimer:
		$AutoShootTimer.wait_time = 0.2
		$AutoShootTimer.timeout.connect(_on_auto_shoot_timer_timeout)
		$AutoShootTimer.start()

func _physics_process(_delta):
	move_and_slide()

# ========== 血量系统 ==========
func take_damage(amount: int, source: Node2D):
	if is_dead or health <= 0:
		return
	
	health -= amount
	health = max(0, health)
	
	health_changed.emit(health, max_health)
	flash_on_damage()
	
	if health <= 0:
		is_dead = true
		died.emit(source)
		die(source)

# 受伤闪烁（子类可重写）
func flash_on_damage():
	var sprite = get_node_or_null("Body")
	if sprite:
		sprite.modulate = Color.RED
		await get_tree().create_timer(0.1).timeout
		sprite.modulate = Color.WHITE

# 死亡（子类重写）
func die(_source: Node2D):
	queue_free()

# 恢复血量
func heal(amount: int):
	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)

# 获取血量百分比
func get_health_percent() -> float:
	return float(health) / float(max_health)

# ========== 射击系统 ==========
func _on_auto_shoot_timer_timeout():
	auto_shoot()

func auto_shoot():
	if test_shoot:
		if can_shoot:
			shoot_forward()
		return
	
	var closest = get_closest_enemy()
	if closest and can_shoot:
		shoot_at(closest)

func get_closest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var best = null
	var best_dist = INF
	
	for e in enemies:
		if e == self:
			continue
		
		var dist = global_position.distance_to(e.global_position)
		if dist < shoot_range and dist < best_dist:
			if has_line_of_sight(e):
				best = e
				best_dist = dist
	
	return best

func has_line_of_sight(target: Node2D) -> bool:
	var space = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, target.global_position)
	query.collision_mask = 2  # 墙壁层
	query.exclude = [self]
	var result = space.intersect_ray(query)
	return result.is_empty() or result.collider == target

func shoot_forward():
	if not can_shoot:
		return
	
	can_shoot = false
	$ShootTimer.start()
	
	for i in range(bullet_count):
		if bullet_scene:
			var bullet = bullet_scene.instantiate()
			bullet.global_position = $GunPoint.global_position
			
			var angle_offset = deg_to_rad(randf_range(-10, 10)) * (i - bullet_count / 2.0)
			var dir = Vector2.RIGHT.rotated(angle_offset)
			
			bullet.direction = dir
			bullet.damage = damage_base
			bullet.source = self
			
			get_tree().current_scene.add_child(bullet)

func shoot_at(target: Node2D):
	can_shoot = false
	$ShootTimer.start()
	
	for i in range(bullet_count):
		if bullet_scene:
			var bullet = bullet_scene.instantiate()
			bullet.global_position = $GunPoint.global_position
			
			var dir = (target.global_position - global_position).normalized()
			var angle_offset = deg_to_rad(randf_range(-15, 15)) * (i - bullet_count / 2.0)
			dir = dir.rotated(angle_offset)
			
			bullet.direction = dir
			bullet.damage = damage_base
			bullet.source = self
			
			get_tree().current_scene.add_child(bullet)

func _on_shoot_timer_timeout():
	can_shoot = true

# ========== 经验系统（子类重写） ==========
func gain_exp(_amount: int):
	pass
