extends Node

var bgm_players: Array[AudioStreamPlayer] = []
var active_index: int = 0
var current_stream: AudioStream = null
var fade_tween: Tween

func _ready() -> void:
	
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	
	for i in range(2):
		var player = AudioStreamPlayer.new()
		player.bus = "BGM"
		add_child(player)
		bgm_players.append(player)

func play_bgm(stream: AudioStream, fade_duration: float = 1.0) -> void:
	if stream == null:
		return
	if stream is AudioStreamMP3:
		stream.loop = true
	
	
	if stream == current_stream and bgm_players[active_index].playing:
		return
	
	if fade_tween and fade_tween.is_running():
		fade_tween.kill()
	
	var old_player = bgm_players[active_index]
	active_index = 1 - active_index
	var new_player = bgm_players[active_index]
	
	current_stream = stream
	new_player.stream = stream
	new_player.volume_db = -35.0
	new_player.play()
	
	fade_tween = create_tween().set_parallel(true)
	fade_tween.tween_property(new_player, "volume_db", 0.0, fade_duration).set_trans(Tween.TRANS_SINE)
	
	if old_player.playing:
		fade_tween.tween_property(old_player, "volume_db", -35.0, fade_duration).set_trans(Tween.TRANS_SINE)
		fade_tween.chain().tween_callback(old_player.stop)

func stop_bgm(fade_duration: float = 1.0) -> void:
	var active_player = bgm_players[active_index]
	if not active_player.playing:
		return
	
	if fade_tween and fade_tween.is_running():
		fade_tween.kill()
	
	current_stream = null
	fade_tween = create_tween()
	fade_tween.tween_property(active_player, "volume_db", -35.0, fade_duration)
	fade_tween.tween_callback(active_player.stop)

func play_sfx(stream: AudioStream, pitch_variance: float = 0.0) -> void:
	if stream == null:
		return
	
	var sfx_player = AudioStreamPlayer.new()
	sfx_player.stream = stream
	sfx_player.bus = "SFX"
	if pitch_variance > 0.0:
		sfx_player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	
	add_child(sfx_player)
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)
