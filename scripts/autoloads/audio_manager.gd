extends Node

const PATH_SAVE_AUDIO: String = "user://kavaca_audio.cfg"

var bgm_players: Array[AudioStreamPlayer] = []
var active_index: int = 0
var current_stream: AudioStream = null
var fade_tween: Tween
var volume_bgm: float = 1.0
var volume_sfx: float = 1.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_muat_pengaturan_audio()
	_terapkan_bus_volume("BGM", volume_bgm)
	_terapkan_bus_volume("SFX", volume_sfx)
	
	for i in range(2):
		var player = AudioStreamPlayer.new()
		player.bus = "BGM"
		add_child(player)
		bgm_players.append(player)

func set_volume_bgm(nilai: float, simpan: bool = true) -> void:
	volume_bgm = clampf(nilai, 0.0, 1.0)
	_terapkan_bus_volume("BGM", volume_bgm)
	if simpan:
		_simpan_pengaturan_audio()

func set_volume_sfx(nilai: float, simpan: bool = true) -> void:
	volume_sfx = clampf(nilai, 0.0, 1.0)
	_terapkan_bus_volume("SFX", volume_sfx)
	if simpan:
		_simpan_pengaturan_audio()

func ambil_volume_bgm() -> float:
	return volume_bgm

func ambil_volume_sfx() -> float:
	return volume_sfx

func _terapkan_bus_volume(nama_bus: String, nilai_linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(nama_bus)
	if idx < 0:
		return
	var v: float = clampf(nilai_linear, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, v <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.001)))

func _simpan_pengaturan_audio() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("audio", "bgm", volume_bgm)
	cfg.set_value("audio", "sfx", volume_sfx)
	cfg.save(PATH_SAVE_AUDIO)

func _muat_pengaturan_audio() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(PATH_SAVE_AUDIO) != OK:
		return
	volume_bgm = clampf(float(cfg.get_value("audio", "bgm", 1.0)), 0.0, 1.0)
	volume_sfx = clampf(float(cfg.get_value("audio", "sfx", 1.0)), 0.0, 1.0)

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

func play_sfx(stream: AudioStream, pitch_variance: float = 0.0, volume_db: float = 0.0, pitch_dasar: float = 1.0) -> void:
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
	var pitch_akhir: float = maxf(0.2, pitch_dasar)
	if pitch_variance > 0.0:
		pitch_akhir = maxf(0.2, pitch_akhir + randf_range(-pitch_variance, pitch_variance))
	sfx_player.pitch_scale = pitch_akhir

	add_child(sfx_player)
	sfx_aktif.append(sfx_player)
	sfx_player.play()
	sfx_player.finished.connect(func():
		sfx_aktif.erase(sfx_player)
		if is_instance_valid(sfx_player):
			sfx_player.queue_free()
	)
