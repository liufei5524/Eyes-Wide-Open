extends Node2D

var speech_queue: Array = []
var is_speaking: bool = false
var voice_player: AudioStreamPlayer2D
var voice_base_path: String = "res://voice/"

func _ready():
	voice_player = get_node("../VoicePlayer")
	voice_player.finished.connect(_on_voice_finished)

func speak(event_id: String, priority: int = 2):
	if priority == 1:
		if is_speaking:
			voice_player.stop()
		_play_immediately(event_id)
	else:
		if speech_queue.size() < 5:
			speech_queue.append({"event_id": event_id, "priority": priority})

func _play_immediately(event_id: String):
	is_speaking = true
	var gender = GlobalSettings.get("drone_gender", "female")
	var personality = GlobalSettings.get("drone_personality", "gentle")
	var path = voice_base_path + gender + "/" + personality + "/" + event_id + ".ogg"
	var stream = ResourceLoader.load(path, "AudioStream", ResourceLoader.CACHE_MODE_REUSE)
	if stream:
		voice_player.stream = stream
		voice_player.play()
	else:
		push_warning("Voice not found: " + path)
		is_speaking = false

func _on_voice_finished():
	is_speaking = false
	_process_queue()

func _process_queue():
	if speech_queue.is_empty(): return
	speech_queue.sort_custom(func(a,b): return a.priority > b.priority)
	var next = speech_queue.pop_front()
	_play_immediately(next.event_id)
