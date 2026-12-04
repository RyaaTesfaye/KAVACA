class_name PemicuBannerArea
extends Node

@export var kode_babak: String = "BABAK I"
@export var nama_area: String = "RIMBA AKSA"
@export var durasi_tahan: float = 2.6
@export var tunggu_cutscene_selesai: bool = true

func _ready() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if tunggu_cutscene_selesai:
		while GameManager.sedang_cutscene or GameManager.sedang_dialog:
			await get_tree().process_frame
	DialogManager.tampilkan_banner_area(kode_babak, nama_area, durasi_tahan)
