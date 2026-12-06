extends Node

@export var limit_kiri: int = -10000000
@export var limit_atas: int = -10000000
@export var limit_kanan: int = 10000000
@export var limit_bawah: int = 10000000
@export var halus: bool = false

func _ready() -> void:
	_terapkan_batas()
	call_deferred("_terapkan_batas")

func _terapkan_batas() -> void:
	if not is_inside_tree():
		return
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam == null:
		var root_node: Node = get_tree().current_scene
		if root_node:
			cam = root_node.find_child("Camera2D", true, false) as Camera2D
	if cam == null:
		return
	cam.limit_left = limit_kiri
	cam.limit_top = limit_atas
	cam.limit_right = limit_kanan
	cam.limit_bottom = limit_bawah
	cam.limit_smoothed = halus
	cam.reset_smoothing()
