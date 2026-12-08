class_name NpcDasar
extends CharacterBody2D

@export var nama_npc: String = "Warga"
@export var teks_interaksi: String = "[E] Bicara"
@export var tekstur_custom: Texture2D
@export var hframes_custom: int = 0
@export var vframes_custom: int = 0
@export var arah_awal: String = "bawah"
@export var bisa_interaksi: bool = true

@onready var sprite: Sprite2D = $Sprite2D
@onready var area_interaksi: Area2D = $AreaInteraksi
@onready var label_interaksi: Label = get_node_or_null("LabelInteraksi") as Label

var player_dekat: bool = false
var player_ref: Node2D = null
var arah_sekarang: String = "bawah"
var sedang_jalan_auto: bool = false
var sedang_tumbang: bool = false
var waktu_anim: float = 0.0

func _ready() -> void:
	if tekstur_custom:
		sprite.texture = tekstur_custom
	if hframes_custom > 0:
		sprite.hframes = hframes_custom
	if vframes_custom > 0:
		sprite.vframes = vframes_custom
		
	berhenti_autopilot(arah_awal)
	if label_interaksi:
		_perbarui_label_interaksi()
		label_interaksi.visible = false
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
	
	if not area_interaksi.body_entered.is_connected(_on_area_entered):
		area_interaksi.body_entered.connect(_on_area_entered)
	if not area_interaksi.body_exited.is_connected(_on_area_exited):
		area_interaksi.body_exited.connect(_on_area_exited)
		
	_siapkan_npc()

func _siapkan_npc() -> void:
	pass

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_interaksi()

func _perbarui_label_interaksi() -> void:
	if label_interaksi:
		label_interaksi.text = GameManager.format_teks_tombol(teks_interaksi)

func _physics_process(delta: float) -> void:
	if not sedang_tumbang:
		waktu_anim += delta
		_update_frame_sprite()
	
	if label_interaksi:
		label_interaksi.visible = bisa_interaksi and player_dekat and GameManager.boleh_kontrol_player()
		
	if sedang_jalan_auto:
		move_and_slide()

func _update_frame_sprite() -> void:
	if sprite == null or sprite.hframes < 6 or sprite.vframes < 6:
		return
	var kolom = int(waktu_anim * 6.0) % 6
	var baris = 0
	if sedang_jalan_auto:
		match arah_sekarang:
			"bawah": baris = 3
			"horizon": baris = 4
			"atas": baris = 5
	else:
		match arah_sekarang:
			"bawah": baris = 0
			"horizon": baris = 1
			"atas": baris = 2
	sprite.frame = baris * sprite.hframes + kolom

func _unhandled_input(event: InputEvent) -> void:
	if not bisa_interaksi:
		return
	if player_dekat and GameManager.boleh_kontrol_player() and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if player_ref:
			hadap_ke_posisi(player_ref.global_position)
		mulai_bicara()

func set_tumbang(tumbang: bool) -> void:
	sedang_tumbang = tumbang
	if sprite == null:
		return
	var punya_anim_collapse: bool = (sprite.hframes == 8 and sprite.vframes >= 16)
	if tumbang:
		if punya_anim_collapse:
			sprite.rotation_degrees = 0.0
			sprite.position = Vector2(0, -8)
			var base_frame: int = 15 * sprite.hframes
			sprite.frame = base_frame
			var tw = create_tween()
			tw.tween_callback(_set_frame_tumbang.bind(base_frame + 1)).set_delay(0.1)
			tw.tween_callback(_set_frame_tumbang.bind(base_frame + 2)).set_delay(0.1)
			tw.tween_callback(_set_frame_tumbang.bind(base_frame + 3)).set_delay(0.1)
		else:
			sprite.rotation_degrees = -78.0
			sprite.position = Vector2(0, -3)
	else:
		sprite.rotation_degrees = 0.0
		sprite.position = Vector2(0, -8)

func _set_frame_tumbang(nomor_frame: int) -> void:
	if sprite and sedang_tumbang:
		sprite.frame = nomor_frame

func mulai_bicara() -> void:
	pass

func hadap_ke_posisi(target_pos: Vector2) -> void:
	var selisih = target_pos - global_position
	if absf(selisih.x) > absf(selisih.y):
		arah_sekarang = "horizon"
		if sprite:
			sprite.flip_h = (selisih.x < 0.0)
	elif selisih.y < 0.0:
		arah_sekarang = "atas"
	else:
		arah_sekarang = "bawah"

func gerak_autopilot(arah: Vector2, kec: float) -> void:
	sedang_jalan_auto = true
	velocity = arah * kec
	if absf(arah.x) > absf(arah.y):
		arah_sekarang = "horizon"
		if sprite:
			sprite.flip_h = (arah.x < 0.0)
	elif arah.y < 0.0:
		arah_sekarang = "atas"
	else:
		arah_sekarang = "bawah"

func berhenti_autopilot(arah_hadap: String = "") -> void:
	sedang_jalan_auto = false
	velocity = Vector2.ZERO
	match arah_hadap.to_lower():
		"atas": arah_sekarang = "atas"
		"bawah": arah_sekarang = "bawah"
		"kiri":
			arah_sekarang = "horizon"
			if sprite:
				sprite.flip_h = true
		"kanan":
			arah_sekarang = "horizon"
			if sprite:
				sprite.flip_h = false

func _on_area_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = true
		player_ref = body

func _on_area_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_dekat = false
		if player_ref == body:
			player_ref = null
		if label_interaksi:
			label_interaksi.visible = false
