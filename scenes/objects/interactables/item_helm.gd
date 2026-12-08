extends Area2D

@export var sfx_ambil: AudioStream = preload("res://assets/audio/sfx/item_pickup.wav")
@export var tampilkan_monolog: bool = true

@onready var sprite: Sprite2D = $Sprite2D
@onready var cahaya: Polygon2D = $Cahaya
@onready var permata: Sprite2D = $PermataLiontin
@onready var label_hadiah: Label = $LabelHadiah

var reward_id: String = "helm"
var reward_nama: String = "Helm Kavaca"
var reward_region: Rect2 = Rect2(0, 0, 41, 35)
var pesan_ambil: String = "Helm Kavaca milik Ayah berhasil direbut!"
var dialog_ambil: Array = [
	"Helm milik Ayah... akhirnya satu bagian balik ke tangan kita.",
	"Masih ada tiga lagi. Tunggu saja, Varkas."
]
var siap_diambil: bool = false
var sudah_diambil: bool = false

func atur_hadiah(cfg: Dictionary) -> void:
	reward_id = str(cfg.get("reward_id", "helm"))
	reward_nama = str(cfg.get("reward_nama", "Helm Kavaca"))
	reward_region = cfg.get("reward_region", Rect2(0, 0, 41, 35))
	pesan_ambil = str(cfg.get("pesan_ambil", pesan_ambil))
	var d_arr = cfg.get("dialog_ambil", [])
	if d_arr is Array and not d_arr.is_empty():
		dialog_ambil = d_arr

func _ready() -> void:
	cahaya.color = Color(0.35, 0.85, 1.0, 0.42) if reward_id == "liontin" else Color(1.0, 0.88, 0.35, 0.35)
	
	if reward_id == "liontin":
		sprite.visible = false
		permata.visible = true
		var tw_p = create_tween().set_loops()
		tw_p.tween_property(permata, "position:y", -10.0, 0.65).set_trans(Tween.TRANS_SINE)
		tw_p.tween_property(permata, "position:y", -3.0, 0.65).set_trans(Tween.TRANS_SINE)
	else:
		sprite.visible = true
		permata.visible = false
		if sprite.texture is AtlasTexture:
			var atlas = (sprite.texture as AtlasTexture).duplicate() as AtlasTexture
			atlas.region = reward_region
			sprite.texture = atlas
		var tween = create_tween().set_loops()
		tween.tween_property(sprite, "position:y", -10.0, 0.65).set_trans(Tween.TRANS_SINE)
		tween.tween_property(sprite, "position:y", -3.0, 0.65).set_trans(Tween.TRANS_SINE)
	
	label_hadiah.text = reward_nama
	if label_hadiah.label_settings:
		var ls = label_hadiah.label_settings.duplicate() as LabelSettings
		ls.font_color = Color(0.65, 0.95, 1.0) if reward_id == "liontin" else Color(1.0, 0.92, 0.5)
		label_hadiah.label_settings = ls
	
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
		
	await get_tree().create_timer(0.45).timeout
	if not is_inside_tree():
		return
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
	
	GameManager.buka_armor(reward_id)
	AudioManager.play_sfx(sfx_ambil)
	if player.has_method("efek_heal"):
		player.efek_heal()
		
	GlobalSignal.tampilkan_pesan.emit(pesan_ambil)
	
	if tampilkan_monolog and not dialog_ambil.is_empty():
		var baris: Array[DialogBaris] = []
		for teks in dialog_ambil:
			baris.append(DialogBaris.buat("player", str(teks), "Baskara"))
		DialogManager.mulai_dialog(baris, player)
		await DialogManager.dialog_selesai
		if not is_inside_tree():
			return
		
	GameManager.set_objektif("Masuk Portal Kemenangan")
	queue_free()
