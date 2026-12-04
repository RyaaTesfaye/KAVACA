class_name DialogBaris
extends Resource

@export var target_bicara: String = "npc"
@export var nama_tampil: String = ""
@export_multiline var teks: String = ""
@export var speed_ketik: float = 42.0
@export var auto_lanjut: float = 0.0
@export var sfx_ketik: AudioStream

static func buat(p_target: String, p_teks: String, p_nama: String = "", p_auto: float = 0.0) -> DialogBaris:
	var b: DialogBaris = DialogBaris.new()
	b.target_bicara = p_target
	b.teks = p_teks
	b.nama_tampil = p_nama
	b.auto_lanjut = p_auto
	return b
