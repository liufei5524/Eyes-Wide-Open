extends Node2D

@export var perception_radius: float = 450.0
@export var owner_node: Node2D

var memory: Dictionary = {
	"enemy_positions": []
}
var last_threat_level: int = 0
var threat_changed: Signal

func _ready():
	$ScanTimer.wait_time = 0.5
	$ScanTimer.timeout.connect(_on_scan)

func _on_scan():
	var nearby_enemies = get_tree().get_nodes_in_group("players")
	var current_threat = 0
	for enemy in nearby_enemies:
		if enemy == owner_node: continue
		var dist = global_position.distance_to(enemy.global_position)
		if dist < perception_radius:
			var weapon_level = enemy.weapon_level if enemy.has_method("get_weapon_level") else 1
			memory["enemy_positions"].append({
				"pos": enemy.global_position,
				"time": Time.get_ticks_msec(),
				"weapon_level": weapon_level
			})
			var level_diff = weapon_level - owner_node.weapon_level
			var distance_factor = max(0, 1.0 - dist / perception_radius)
			var threat = level_diff * distance_factor
			current_threat = max(current_threat, int(threat))
	clean_memory()
	if current_threat != last_threat_level:
		last_threat_level = current_threat
		threat_changed.emit(current_threat)

func clean_memory():
	var now = Time.get_ticks_msec()
	memory["enemy_positions"] = memory["enemy_positions"].filter(func(entry): return now - entry.time < 10000)
