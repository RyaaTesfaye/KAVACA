class_name LevelData
extends Resource

@export var level_id: String = ""
@export var kode_babak: String = ""
@export var judul_level: String = ""
@export var subjudul: String = ""
@export_multiline var deskripsi: String = ""
@export_file("*.tscn") var scene_path: String = ""
@export var gambar_prasasti_terbuka: Texture2D
@export var gambar_prasasti_terkunci: Texture2D
@export var prasyarat_level_id: String = ""
@export var adalah_coming_soon: bool = false
@export var lanjut_otomatis_ke_level_id: String = ""
@export var teks_transisi_lanjut: String = ""
