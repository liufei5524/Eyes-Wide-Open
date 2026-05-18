extends Node2D

enum Emotion { CALM, EXCITED, NERVOUS, SAD, PROUD }

var current_emotion: Emotion = Emotion.CALM
var emotion_updated: Signal

@export var owner_node: Node2D

func _ready():
	$EmotionTimer.wait_time = 1.0
	$EmotionTimer.timeout.connect(_update_emotion_by_health)

func _update_emotion_by_health():
	if not owner_node: return
	var health_percent = owner_node.health / owner_node.max_health if owner_node.health else 1.0
	if health_percent < 0.3:
		set_emotion(Emotion.NERVOUS)
	elif health_percent > 0.8:
		set_emotion(Emotion.CALM)

func set_emotion(emotion: Emotion):
	if current_emotion == emotion: return
	current_emotion = emotion
	emotion_updated.emit(emotion)
	var voice = get_node("../VoicePlayer")
	match emotion:
		Emotion.NERVOUS:
			voice.pitch_scale = 1.15
		Emotion.SAD:
			voice.pitch_scale = 0.9
		Emotion.EXCITED:
			voice.pitch_scale = 1.2
		_:
			voice.pitch_scale = 1.0

func get_emotion_name() -> String:
	match current_emotion:
		Emotion.CALM: return "calm"
		Emotion.EXCITED: return "excited"
		Emotion.NERVOUS: return "nervous"
		Emotion.SAD: return "sad"
		Emotion.PROUD: return "proud"
	return "calm"
