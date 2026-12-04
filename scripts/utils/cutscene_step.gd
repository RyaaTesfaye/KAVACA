class_name CutsceneStep
extends Resource

enum TipeStep { GERAK_KE, DIALOG, TUNGGU, PLAY_ANIM, GESER_KAMERA, RESET_KAMERA, PINDAH_SCENE }

@export var tipe: TipeStep = TipeStep.DIALOG
@export var target_aktor: String = "player"
@export var nama_marker: String = ""
@export var posisi_tujuan: Vector2 = Vector2.ZERO
@export var speed_jalan: float = 78.0
@export var arah_akhir: String = ""
@export var daftar_baris: Array[DialogBaris] = []
@export var data_dialog: DialogData
@export var nama_anim: String = ""
@export var durasi: float = 0.8
@export_file("*.tscn") var scene_tujuan: String = ""
@export var teks_fade: String = ""
