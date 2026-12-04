extends Area2D

@export_file("*.tscn") var target_scene: String
@export var daftar_altar: Array[StaticBody2D]
@export var daftar_obor: Array[StaticBody2D]
@export var mode_victory: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var jumlah_nyala: int = 0
var portal_aktif: bool = false
var player_di_portal: bool = false
var sedang_pindah: bool = false
var label_info: Label

func _ready() -> void:
	anim.play("mati")
	_buat_label_info()
	
	if mode_victory:
		GlobalSignal.armor_dibuka.connect(_on_armor_dibuka)
		GlobalSignal.boss_dikalahkan.connect(_on_boss_dikalahkan)
		if GameManager.armor_dimiliki.get("helm", false) and not GameManager.sedang_replay:
			var bos_ada: Node = null
			if get_tree().current_scene:
				bos_ada = get_tree().current_scene.find_child("AksaBoss", true, false)
			if bos_ada == null:
				buka_portal()
	else:
		for altar in daftar_altar:
			if altar and altar.has_signal("dinyalakan"):
				altar.dinyalakan.connect(_on_altar_dinyalakan)

func _buat_label_info() -> void:
	label_info = Label.new()
	label_info.text = "[E] Selesaikan Babak" if mode_victory else "[E] Masuk Arena Boss"
	var ls = LabelSettings.new()
	ls.font_size = 9
	ls.font_color = Color(0.98, 0.92, 0.58)
	ls.outline_size = 3
	ls.outline_color = Color(0, 0, 0, 0.95)
	label_info.label_settings = ls
	label_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_info.position = Vector2(-65, -86)
	label_info.size = Vector2(130, 18)
	label_info.z_index = 20
	label_info.z_as_relative = false
	label_info.visible = false
	add_child(label_info)

func _unhandled_input(event: InputEvent) -> void:
	if portal_aktif and player_di_portal and not sedang_pindah and GameManager.boleh_kontrol_player() and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if mode_victory:
			GameManager.selesaikan_level_aktif("babak_1", false)
			GlobalSignal.demo_selesai.emit()
		elif target_scene != "":
			sedang_pindah = true
			await GameManager.pindah_ke_zona(target_scene, Vector2.ZERO, "Memasuki Arena Penjaga...", true)

func _on_armor_dibuka(nama_armor: String) -> void:
	if mode_victory and nama_armor == "helm":
		buka_portal()

func _on_boss_dikalahkan() -> void:
	if mode_victory and (GameManager.sedang_replay or GameManager.armor_dimiliki.get("helm", false)):
		buka_portal()

func _on_altar_dinyalakan() -> void:
	if jumlah_nyala < daftar_obor.size():
		daftar_obor[jumlah_nyala].nyalakan()
	
	jumlah_nyala += 1
	var total_altar: int = maxi(1, daftar_altar.size())
	
	if jumlah_nyala >= daftar_obor.size() and jumlah_nyala >= daftar_altar.size():
		buka_portal()
		GameManager.set_objektif("Masuk Portal menuju Arena Aksa")
		GlobalSignal.tampilkan_pesan.emit("Segel Terbuka: Portal Boss Aktif!")
	else:
		GameManager.set_objektif("Nyalakan Altar Kuno (%d/%d)" % [jumlah_nyala, total_altar])

func buka_portal() -> void:
	portal_aktif = true
	anim.play("hidup")
	if mode_victory:
		GameManager.set_objektif("Masuk Portal Kemenangan")
	if player_di_portal and label_info:
		label_info.visible = true

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_di_portal = true
		if portal_aktif and label_info:
			label_info.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_di_portal = false
		if label_info:
			label_info.visible = false
