class_name AksaBoss
extends CharacterBody2D

@export var nama_boss: String = "AKSA, THE WATCHER"
@export var subjudul_boss: String = "Penjaga Rimba Kuno"
@export var max_hp: int = 260
@export var speed: float = 56.0
@export var akselerasi: float = 6.0
@export var damage_kontak: int = 15
@export var damage_proyektil: int = 15
@export var damage_slam: int = 25
@export var tampilkan_helm_placeholder: bool = true
@export var scene_drop_helm: PackedScene = preload("res://scenes/objects/interactables/item_helm.tscn")

@export var sfx_hurt: AudioStream = preload("res://assets/audio/sfx/slime_hurt.wav")
@export var sfx_shoot: AudioStream = preload("res://assets/audio/sfx/player_dash.wav")
@export var sfx_slam: AudioStream = preload("res://assets/audio/sfx/slime_jump_land.wav")
@export var sfx_mati: AudioStream = preload("res://assets/audio/sfx/boss_kalah.wav")
@export var sfx_intro_boss: AudioStream = preload("res://assets/audio/sfx/slime_jump_land.wav")

var hp: int
var is_dead: bool = false
var boss_aktif: bool = false
var sedang_intro: bool = false
var sedang_melayang: bool = false
var sudah_masuk_fase_dua: bool = false
var target: Node2D = null
var arah_hadap: Vector2 = Vector2.DOWN
var giliran_serang: int = 0

var warna_dasar: Color = Color.WHITE
var warna_fase_dua: Color = Color(1.0, 0.72, 0.88, 1.0)
var konfig_boss: Dictionary = {}
var adalah_varkas: bool = false
var daftar_summon: Array[Node2D] = []
var posisi_sprite_awal: Vector2 = Vector2.ZERO
var skala_sprite_awal: Vector2 = Vector2(2.2, 2.2)
var helm_visual: Node2D = null
var tween_flash: Tween

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var fsm: StateMachine = $StateMachine
@onready var sprite: Sprite2D = $Sprite2D
@onready var sprite_helm: Sprite2D = $Sprite2D/HelmVisual
@onready var permata_liontin: Sprite2D = $Sprite2D/PermataLiontin
@onready var visual_cas_nova: Line2D = $VisualCasNova
@onready var col_fisik: CollisionShape2D = $CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var timer_rute: Timer = $TimerRute
@onready var navagent: NavigationAgent2D = $navagent

func _ready() -> void:
	konfig_boss = GameManager.ambil_konfig_boss()
	_terapkan_konfig_boss()
	hp = max_hp
	hitbox.damage = damage_kontak
	posisi_sprite_awal = sprite.position
	skala_sprite_awal = sprite.scale
	
	if tampilkan_helm_placeholder:
		_pasang_visual_helm()
		
	fsm.inisialisasi(self)
	
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	await DialogManager.tunggu_fade_selesai()
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.55).timeout
	if not is_inside_tree():
		return
	if not is_dead and target == null:
		var p = get_tree().get_first_node_in_group("player")
		if p and global_position.distance_to(p.global_position) <= 450.0:
			_mulai_pertarungan(p)

func _terapkan_konfig_boss() -> void:
	if konfig_boss.is_empty():
		warna_dasar = sprite.modulate
		return
	nama_boss = str(konfig_boss.get("nama_boss", nama_boss))
	subjudul_boss = str(konfig_boss.get("subjudul_boss", subjudul_boss))
	max_hp = int(konfig_boss.get("max_hp", max_hp))
	speed = float(konfig_boss.get("speed", speed))
	damage_kontak = int(konfig_boss.get("damage_kontak", damage_kontak))
	damage_proyektil = int(konfig_boss.get("damage_proyektil", damage_proyektil))
	damage_slam = int(konfig_boss.get("damage_slam", damage_slam))
	warna_dasar = konfig_boss.get("warna_dasar", Color.WHITE)
	warna_fase_dua = konfig_boss.get("warna_fase2", Color(1.0, 0.72, 0.88, 1.0))
	var tex_path: String = str(konfig_boss.get("texture_path", ""))
	if tex_path != "" and ResourceLoader.exists(tex_path):
		var tex_boss: Texture2D = load(tex_path) as Texture2D
		if tex_boss:
			sprite.texture = tex_boss
	sprite.self_modulate = konfig_boss.get("self_modulate", sprite.self_modulate)
	sprite.scale = konfig_boss.get("skala", Vector2(2.2, 2.2))
	sprite.modulate = warna_dasar
	adalah_varkas = bool(konfig_boss.get("adalah_varkas", false))
	if adalah_varkas:
		_siapkan_animasi_varkas()
	if get_tree().current_scene:
		var cm: CanvasModulate = get_tree().current_scene.find_child("CanvasModulate", true, false) as CanvasModulate
		if cm and konfig_boss.has("canvas_tint"):
			cm.color = konfig_boss["canvas_tint"]
	call_deferred("_putar_bgm_boss")

func _putar_bgm_boss() -> void:
	var bgm_path: String = str(konfig_boss.get("bgm_path", ""))
	if bgm_path != "" and ResourceLoader.exists(bgm_path):
		var stream: AudioStream = load(bgm_path) as AudioStream
		if stream:
			AudioManager.play_bgm(stream, 0.7)

func _pasang_visual_helm() -> void:
	var reward_id: String = str(konfig_boss.get("reward_id", "helm"))
	if reward_id == "liontin":
		sprite_helm.visible = false
		permata_liontin.visible = true
		helm_visual = permata_liontin
		return
	permata_liontin.visible = false
	if sprite_helm.texture is AtlasTexture:
		var atlas = (sprite_helm.texture as AtlasTexture).duplicate() as AtlasTexture
		atlas.region = konfig_boss.get("reward_region", Rect2(0, 0, 41, 35))
		sprite_helm.texture = atlas
	sprite_helm.visible = true
	helm_visual = sprite_helm

func _mulai_pertarungan(player_node: Node2D) -> void:
	target = player_node
	if not boss_aktif:
		boss_aktif = true
		sedang_intro = true
		await DialogManager.tampilkan_banner_boss(nama_boss, subjudul_boss, self, sfx_intro_boss)
		if not is_inside_tree() or is_dead:
			return
		sedang_intro = false
		timer_rute.start(0.2)
		GameManager.set_objektif("Kalahkan %s" % nama_boss)
		GlobalSignal.boss_muncul.emit(nama_boss, hp, max_hp)

func sedang_fase_dua() -> bool:
	return hp <= int(max_hp * 0.5)

func kecepatan_aktif() -> float:
	return speed * 1.28 if sedang_fase_dua() else speed

func _siapkan_animasi_varkas() -> void:
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, 192, 192)
	sprite.hframes = 6
	sprite.vframes = 6
	sprite.offset = Vector2(0, -10)
	if anim.has_animation_library(&"varkas"):
		var lib_v: AnimationLibrary = anim.get_animation_library(&"varkas")
		anim.remove_animation_library(&"varkas")
		if anim.has_animation_library(&""):
			anim.remove_animation_library(&"")
		anim.add_animation_library(&"", lib_v.duplicate(true) as AnimationLibrary)

func daftarkan_summon(prajurit: Node2D) -> void:
	if prajurit != null and not daftar_summon.has(prajurit):
		daftar_summon.append(prajurit)

func hitung_summon_aktif() -> int:
	var hidup: int = 0
	var bersih: Array[Node2D] = []
	for p in daftar_summon:
		if p != null and is_instance_valid(p) and not bool(p.get("is_dead")):
			bersih.append(p)
			hidup += 1
	daftar_summon = bersih
	return hidup

func _bersihkan_semua_summon() -> void:
	for p in daftar_summon:
		if p != null and is_instance_valid(p) and not bool(p.get("is_dead")):
			if p.has_method("mati"):
				p.set("is_dead", true)
				p.mati()
			else:
				p.queue_free()
	daftar_summon.clear()

func pilih_serangan_berikutnya() -> String:
	giliran_serang += 1
	if adalah_varkas:
		if sedang_fase_dua():
			match giliran_serang % 4:
				1: return "varkas_nova"
				2: return "varkas_blink"
				3: return "aksa_shoot"
				_: return "varkas_summon" if hitung_summon_aktif() < 2 else "varkas_nova"
		else:
			match giliran_serang % 3:
				1: return "aksa_shoot"
				2: return "varkas_blink"
				_: return "varkas_summon" if hitung_summon_aktif() < 2 else "aksa_shoot"
	if giliran_serang % 2 == 1:
		return "aksa_shoot"
	return "aksa_slam"

func hadap_ke_target() -> void:
	if target != null and is_instance_valid(target):
		var delta_pos: Vector2 = target.global_position - global_position
		if delta_pos.length_squared() > 16.0:
			perbarui_arah(delta_pos)

func perbarui_arah(arah: Vector2) -> void:
	if arah.length_squared() < 0.01:
		return
	arah_hadap = arah.normalized()
	if sprite and absf(arah_hadap.x) > 0.12:
		sprite.flip_h = (arah_hadap.x < 0.0)

func mainkan_anim(dasar: String, arah_opsional: Vector2 = Vector2.ZERO, paksa_ulang: bool = false) -> void:
	if anim == null:
		return
	if arah_opsional.length_squared() > 0.01:
		perbarui_arah(arah_opsional)
	var sufiks: String = "_bawah"
	if absf(arah_hadap.x) >= absf(arah_hadap.y):
		sufiks = "_horizon"
	elif arah_hadap.y < 0.0:
		sufiks = "_atas"
	else:
		sufiks = "_bawah"
	var nama_arah: String = dasar + sufiks
	var target_anim: String = nama_arah if anim.has_animation(nama_arah) else dasar
	if not anim.has_animation(target_anim):
		return
	if paksa_ulang or anim.current_animation != target_anim or not anim.is_playing():
		anim.play(target_anim)

func set_mode_udara(aktif: bool) -> void:
	sedang_melayang = aktif
	col_fisik.set_deferred("disabled", aktif)
	hurtbox.get_node("CollisionShape2D").set_deferred("disabled", aktif)
	hitbox.get_node("CollisionShape2D").set_deferred("disabled", aktif)

func _on_hurtbox_kena_hit(damage_masuk: int, _posisi_penyerang: Vector2) -> void:
	if is_dead or sedang_melayang or sedang_intro:
		return
	if not boss_aktif:
		var p = get_tree().get_first_node_in_group("player")
		if p:
			_mulai_pertarungan(p)
			
	hp = max(0, hp - damage_masuk)
	GameManager.munculkan_angka_damage(get_parent(), global_position + Vector2(0.0, -26.0), damage_masuk)
	GlobalSignal.boss_hp_berubah.emit(hp, max_hp)
	AudioManager.play_sfx(sfx_hurt, 0.1)
	GameManager.efek_hitstop(0.08, 0.04)
	GlobalSignal.kamera_guncang.emit(2.6, 0.1)
	
	if not sudah_masuk_fase_dua and hp > 0 and sedang_fase_dua():
		sudah_masuk_fase_dua = true
		warna_dasar = warna_fase_dua
		GlobalSignal.tampilkan_pesan.emit("%s Mengamuk!" % nama_boss)
		
	_efek_hit_flash()
	
	if hp <= 0:
		mati()

func _efek_hit_flash() -> void:
	if tween_flash and tween_flash.is_running():
		tween_flash.kill()
	sprite.modulate = Color(8.0, 8.0, 8.0, 1.0)
	tween_flash = create_tween()
	tween_flash.tween_property(sprite, "modulate", warna_dasar, 0.09)

func mati() -> void:
	is_dead = true
	sedang_melayang = false
	velocity = Vector2.ZERO
	timer_rute.stop()
	_bersihkan_semua_summon()
	
	fsm.set_physics_process(false)
	if fsm.current_state:
		fsm.current_state.keluar()
	fsm.queue_free()
	
	col_fisik.set_deferred("disabled", true)
	hurtbox.get_node("CollisionShape2D").set_deferred("disabled", true)
	hitbox.get_node("CollisionShape2D").set_deferred("disabled", true)
	
	if helm_visual:
		helm_visual.visible = false
		
	sprite.position = posisi_sprite_awal
	sprite.scale = skala_sprite_awal
	sprite.modulate = Color.WHITE
	
	GlobalSignal.boss_dikalahkan.emit()
	GlobalSignal.kamera_guncang.emit(6.5, 0.35)
	AudioManager.play_sfx(sfx_mati, 0.05)
	
	anim.stop()
	if anim.has_animation("collapse"):
		anim.play("collapse")
		await anim.animation_finished
	else:
		await get_tree().create_timer(0.55).timeout
	if not is_inside_tree():
		return
	var tw_hilang = create_tween()
	tw_hilang.tween_property(sprite, "modulate:a", 0.0, 0.35)
	await tw_hilang.finished
	if not is_inside_tree():
		return
	
	var reward_id: String = str(konfig_boss.get("reward_id", "helm"))
	var reward_nama: String = str(konfig_boss.get("reward_nama", "Helm Kavaca"))
	if (not GameManager.sedang_replay) and (not GameManager.sudah_punya_hadiah(reward_id)) and scene_drop_helm and get_parent():
		var drop = scene_drop_helm.instantiate() as Node2D
		if drop.has_method("atur_hadiah"):
			drop.atur_hadiah(konfig_boss)
		drop.global_position = global_position
		get_parent().add_child(drop)
		GameManager.set_objektif("Ambil %s" % reward_nama)
	else:
		GameManager.set_objektif("Masuk Portal Kemenangan")
		GlobalSignal.tampilkan_pesan.emit("%s Ditumbangkan! Portal Menuju Prasasti Kavaca Terbuka!" % nama_boss)
		
	queue_free()

func _on_area_deteksi_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_dead:
		_mulai_pertarungan(body)

func _on_area_deteksi_body_exited(_body: Node2D) -> void:
	pass

func _on_timer_rute_timeout() -> void:
	if target != null and is_instance_valid(target):
		navagent.target_position = target.global_position
