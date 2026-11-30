extends StaticBody2D

signal dinyalakan

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_deteksi: Area2D = $AreaDeteksi

var player_dekat: bool = false
var sudah_nyala: bool = false

func _ready() -> void:
	anim.play("mati")

func _unhandled_input(event: InputEvent) -> void:
	if player_dekat and not sudah_nyala and event.is_action_pressed("interact"):
		nyalakan_altar()

func nyalakan_altar() -> void:
	sudah_nyala = true
	anim.play("hidup")
	dinyalakan.emit()



func _on_area_deteksi_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = true


func _on_area_deteksi_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = false
