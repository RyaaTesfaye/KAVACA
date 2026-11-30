extends Area2D

@export_file("*.tscn") var target_scene: String
@export var daftar_altar: Array[StaticBody2D]
@export var daftar_obor: Array[StaticBody2D]

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var jumlah_nyala: int = 0
var portal_aktif: bool = false
var player_di_portal: bool = false

func _ready() -> void:
	anim.play("mati")
	
	for altar in daftar_altar:
		if altar.has_signal("dinyalakan"):
			altar.dinyalakan.connect(_on_altar_dinyalakan)
			
func _unhandled_input(event: InputEvent) -> void:
	if portal_aktif and player_di_portal and event.is_action_pressed("interact"):
		if target_scene != "":
			get_tree().call_deferred("change_scene_to_file", target_scene)
		else:
			print("woi isi scenenya")

func _on_altar_dinyalakan() -> void:
	if jumlah_nyala < daftar_obor.size():
		daftar_obor[jumlah_nyala].nyalakan()
	
	jumlah_nyala += 1
	
	if jumlah_nyala >= daftar_obor.size() and jumlah_nyala >= daftar_altar.size():
		buka_portal()

func buka_portal() -> void:
	portal_aktif = true
	anim.play("hidup")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
			player_di_portal = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_di_portal = false
