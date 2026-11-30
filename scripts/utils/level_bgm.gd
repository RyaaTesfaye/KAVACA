extends Node

@export var bgm: AudioStream
@export var fade_duration: float = 1.0

func _ready() -> void:
	if bgm:
		AudioManager.play_bgm(bgm, fade_duration)
