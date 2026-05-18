extends Node

var settings = {
	"drone_gender": "female",
	"drone_personality": "gentle",
	"drone_volume": 0.8,
	"drone_subtitles": true
}

func get_setting(key: String, default = null):
	return settings.get(key, default)

func set_setting(key: String, value):
	settings[key] = value
