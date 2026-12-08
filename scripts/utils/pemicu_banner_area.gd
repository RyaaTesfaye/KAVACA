class_name PemicuBannerArea
extends Node

@export var kode_babak: String = "BABAK I"
@export var nama_area: String = "RIMBA AKSA"
@export var durasi_tahan: float = 2.6
@export var tunggu_cutscene_selesai: bool = true

func _ready() -> void:
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	if tunggu_cutscene_selesai:
		while is_inside_tree() and (GameManager.sedang_cutscene or GameManager.sedang_dialog or DialogManager.sedang_fade):
			await get_tree().process_frame
			if not is_inside_tree():
				return
	if not is_inside_tree():
		return
	DialogManager.tampilkan_banner_area(kode_babak, nama_area, durasi_tahan)
