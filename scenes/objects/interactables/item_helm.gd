extends Area2D

@export var sfx_ambil: AudioStream
@export var tampilkan_monolog: bool = true

@onready var sprite: Sprite2D = $Sprite2D

var siap_diambil: bool = false
var sudah_diambil: bool = false

func _ready() -> void:
	var cahaya = Polygon2D.new()
	var titik = PackedVector2Array()
	for i in range(16):
		var sudut = TAU * float(i) / 16.0
		titik.append(Vector2.RIGHT.rotated(sudut) * 14.0)
	cahaya.polygon = titik
	cahaya.color = Color(1.0, 0.88, 0.35, 0.35)
	cahaya.z_index = -1
	add_child(cahaya)
	
	var label = Label.new()
	label.text = "Helm Kavaca"
	var ls = LabelSettings.new()
	ls.font_size = 9
	ls.font_color = Color(1.0, 0.92, 0.5)
	ls.outline_size = 3
	ls.outline_color = Color(0, 0, 0, 0.95)
	label.label_settings = ls
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(-36, -30)
	label.size = Vector2(72, 16)
	add_child(label)
	
	var tween = create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -10.0, 0.65).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "position:y", -3.0, 0.65).set_trans(Tween.TRANS_SINE)
	
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
		
	await get_tree().create_timer(0.45).timeout
	siap_diambil = true
	for body in get_overlapping_bodies():
		if body.is_in_group("player"):
			_ambil_helm(body)
			break

func _on_body_entered(body: Node2D) -> void:
	if siap_diambil and not sudah_diambil and body.is_in_group("player"):
		_ambil_helm(body)

func _ambil_helm(player: Node2D) -> void:
	sudah_diambil = true
	visible = false
	set_deferred("monitoring", false)
	
	GameManager.buka_armor("helm")
	AudioManager.play_sfx(sfx_ambil)
	if player.has_method("efek_heal"):
		player.efek_heal()
		
	GlobalSignal.tampilkan_pesan.emit("Helm Kavaca milik Ayah berhasil direbut!")
	
	if tampilkan_monolog:
		var baris: Array[DialogBaris] = [
			DialogBaris.buat("player", "Helm milik Ayah... akhirnya satu bagian balik ke tangan kita.", "Baskara"),
			DialogBaris.buat("player", "Masih ada tiga lagi. Tunggu saja, Varkas.", "Baskara")
		]
		DialogManager.mulai_dialog(baris, player)
		await DialogManager.dialog_selesai
		
	GameManager.set_objektif("Masuk Portal Kemenangan")
	queue_free()
