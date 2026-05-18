extends Node2D

@export var owner_player: Node2D
@export var follow_offset: Vector2 = Vector2(30, -20)
@export var rotation_speed: float = 2.0

var perception: Node
var emotion: Node
var dialogue: Node
var ui_avatar: Control

func _ready():
	perception = $Perception
	emotion = $Emotion
	dialogue = $Dialogue
	ui_avatar = $UI/Avatar
	
	perception.threat_changed.connect(_on_threat_changed)
	emotion.emotion_updated.connect(_on_emotion_updated)
	dialogue.speak("greeting", 2)

func _process(delta):
	if owner_player:
		var angle = rotation + rotation_speed * delta
		rotation = angle
		global_position = owner_player.global_position + follow_offset.rotated(angle)
		$Sprite2D.look_at(owner_player.global_position)

func _on_threat_changed(threat_level: int):
	if threat_level >= 2:
		dialogue.speak("high_threat", 1)
		emotion.set_emotion(emotion.Emotion.NERVOUS)
	elif threat_level == 0 and emotion.current_emotion == emotion.Emotion.NERVOUS:
		dialogue.speak("safe_now", 2)
		emotion.set_emotion(emotion.Emotion.CALM)

func _on_emotion_updated(emotion_type):
	ui_avatar.update_face(emotion.get_emotion_name())

func notify_player_damaged():
	dialogue.speak("take_damage", 1)
	emotion.set_emotion(emotion.Emotion.NERVOUS)

func notify_player_killed_enemy():
	dialogue.speak("kill_praise", 2)
	emotion.set_emotion(emotion.Emotion.PROUD)

func notify_low_health():
	dialogue.speak("low_health", 1)

func notify_death():
	dialogue.speak("death_comfort", 1)
	emotion.set_emotion(emotion.Emotion.SAD)
