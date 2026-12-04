class_name AksaBoss
extends CharacterBody2D

@export var nama_boss: String = "AKSA, THE WATCHER"
@export var subjudul_boss: String = "Penjaga Rimba Kuno"
@export var max_hp: int = 25
@export var speed: float = 56.0
@export var akselerasi: float = 6.0
@export var damage_kontak: int = 15
@export var damage_proyektil: int = 15
@export var damage_slam: int = 25
@export var tampilkan_helm_placeholder: bool = true
@export var scene_drop_helm: PackedScene = preload("res://scenes/objects/interactables/item_helm.tscn")

@export var sfx_hurt: AudioStream = preload("res://assets/audio/sfx/Slime Hurt.MP3")
@export var sfx_shoot: AudioStream = preload("res://assets/audio/sfx/Player Dash.MP3")
@export var sfx_slam: AudioStream = preload("res://assets/audio/sfx/Slime Jump Land.MP3")
@export var sfx_mati: AudioStream = preload("res://assets/audio/sfx/Slime Hurt.MP3")
@export var sfx_intro_boss: AudioStream = preload("res://assets/audio/sfx/Slime Jump Land.MP3")

var hp: int
var is_dead: bool = false
var boss_aktif: bool = false
var sedang_intro: bool = false
var sedang_melayang: bool = false
var sudah_masuk_fase_dua: bool = false
var target: Node2D = null
var giliran_serang: int = 0

var warna_dasar: Color = Color.WHITE
var posisi_sprite_awal: Vector2 = Vector2.ZERO
var skala_sprite_awal: Vector2 = Vector2(2.2, 2.2)
var helm_visual: Sprite2D = null
var tween_flash: Tween

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var fsm: StateMachine = $StateMachine
@onready var sprite: Sprite2D = $Sprite2D
@onready var col_fisik: CollisionShape2D = $CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var timer_rute: Timer = $TimerRute
@onready var navagent: NavigationAgent2D = $navagent

func _ready() -> void:
	hp = max_hp
	hitbox.damage = damage_kontak
	warna_dasar = sprite.modulate
	posisi_sprite_awal = sprite.position
	skala_sprite_awal = sprite.scale
	
	if tampilkan_helm_placeholder:
		_pasang_visual_helm()
		
	fsm.inisialisasi(self)
	
	await get_tree().physics_frame
	await DialogManager.tunggu_fade_selesai()
	await get_tree().create_timer(0.55).timeout
	if not is_dead and target == null:
		var p = get_tree().get_first_node_in_group("player")
		if p and global_position.distance_to(p.global_position) <= 450.0:
			_mulai_pertarungan(p)

func _pasang_visual_helm() -> void:
	var tex_armor = load("res://assets/sprites/ui/armor enable.png") as Texture2D
	if tex_armor == null:
		return
	var atlas = AtlasTexture.new()
	atlas.atlas = tex_armor
	atlas.region = Rect2(0, 0, 56, 56)
	
	helm_visual = Sprite2D.new()
	helm_visual.name = "HelmVisual"
	helm_visual.texture = atlas
	helm_visual.scale = Vector2(0.22, 0.22)
	helm_visual.position = Vector2(0, -17)
	sprite.add_child(helm_visual)

func _mulai_pertarungan(player_node: Node2D) -> void:
	target = player_node
	if not boss_aktif:
		boss_aktif = true
		sedang_intro = true
		await DialogManager.tampilkan_banner_boss(nama_boss, subjudul_boss, self, sfx_intro_boss)
		if is_dead:
			return
		sedang_intro = false
		timer_rute.start(0.2)
		GameManager.set_objektif("Kalahkan Aksa, The Watcher")
		GlobalSignal.boss_muncul.emit(nama_boss, hp, max_hp)

func sedang_fase_dua() -> bool:
	return hp <= int(max_hp * 0.5)

func kecepatan_aktif() -> float:
	return speed * 1.28 if sedang_fase_dua() else speed

func pilih_serangan_berikutnya() -> String:
	giliran_serang += 1
	if giliran_serang % 2 == 1:
		return "aksa_shoot"
	return "aksa_slam"

func hadap_ke_target() -> void:
	if target != null and is_instance_valid(target):
		var dx = target.global_position.x - global_position.x
		if absf(dx) > 4.0:
			sprite.flip_h = (dx < 0.0)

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
	GlobalSignal.boss_hp_berubah.emit(hp, max_hp)
	AudioManager.play_sfx(sfx_hurt, 0.1)
	GameManager.efek_hitstop(0.08, 0.04)
	GlobalSignal.kamera_guncang.emit(2.6, 0.1)
	
	if not sudah_masuk_fase_dua and hp > 0 and sedang_fase_dua():
		sudah_masuk_fase_dua = true
		warna_dasar = Color(1.0, 0.72, 0.88, 1.0)
		GlobalSignal.tampilkan_pesan.emit("Aksa, The Watcher Mengamuk!")
		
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
	
	anim.play("collapse")
	await anim.animation_finished
	
	if (not GameManager.sedang_replay) and (not GameManager.armor_dimiliki.get("helm", false)) and scene_drop_helm and get_parent():
		var drop = scene_drop_helm.instantiate() as Node2D
		drop.global_position = global_position
		get_parent().add_child(drop)
		GameManager.set_objektif("Ambil Helm Kavaca")
	else:
		GameManager.set_objektif("Masuk Portal Kemenangan")
		GlobalSignal.tampilkan_pesan.emit("Aksa, The Watcher Ditumbangkan! Portal Menuju Prasasti Kavaca Terbuka!")
		
	queue_free()

func _on_area_deteksi_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_dead:
		_mulai_pertarungan(body)

func _on_area_deteksi_body_exited(_body: Node2D) -> void:
	pass

func _on_timer_rute_timeout() -> void:
	if target != null and is_instance_valid(target):
		navagent.target_position = target.global_position
