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

const MAKS_SFX_AKTIF: int = 14

var sfx_aktif: Array[AudioStreamPlayer] = []

func play_sfx(stream: AudioStream, pitch_variance: float = 0.0, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	var baru: Array[AudioStreamPlayer] = []
	for p in sfx_aktif:
		if is_instance_valid(p) and p.is_inside_tree():
			baru.append(p)
	sfx_aktif = baru
	if sfx_aktif.size() >= MAKS_SFX_AKTIF:
		var lama: AudioStreamPlayer = sfx_aktif.pop_front()
		if is_instance_valid(lama):
			lama.stop()
			lama.queue_free()

	var sfx_player: AudioStreamPlayer = AudioStreamPlayer.new()
	sfx_player.stream = stream
	sfx_player.bus = "SFX"
	sfx_player.volume_db = volume_db
	if pitch_variance > 0.0:
		sfx_player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)

	add_child(sfx_player)
	sfx_aktif.append(sfx_player)
	sfx_player.play()
	sfx_player.finished.connect(func():
		sfx_aktif.erase(sfx_player)
		if is_instance_valid(sfx_player):
			sfx_player.queue_free()
	)
