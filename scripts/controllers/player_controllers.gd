extends CharacterBody2D

enum ModeKontrol { NORMAL, HANYA_GERAK, TUTORIAL }

const TEX_BASKARA_POLOS: Texture2D = preload("res://assets/sprites/characters/Player.png")
const TEX_BASKARA_HELM: Texture2D = preload("res://assets/sprites/characters/baskara_helm.png")
const TEX_BASKARA_HELM_CHEST: Texture2D = preload("res://assets/sprites/characters/baskara_helmchest.png")
const TEX_BASKARA_HELM_CHEST_LEGS: Texture2D = preload("res://assets/sprites/characters/baskara_helmchestlegs.png")
const TEX_BASKARA_FULL_ARMOR: Texture2D = preload("res://assets/sprites/characters/baskara_fullarmor.png")

@export var speed: float = 100.0
@export var kecepatan_dash: float = 2.0
@export var durasi_dash: float = 0.47
@export var dash_cooldown: float = 0.2
@export var kebal : bool = false
@export var max_stamina: float = 100.0
@export var biaya_dash: float = 38.0
@export var regen_stamina: float = 36.0
@export var stamina_regen_delay: float = 0.9
@export var damage_dasar: int = 10
@export var mode_kontrol: ModeKontrol = ModeKontrol.NORMAL
@export var tampilan_kecil: bool = false
@export var tekstur_kecil_custom: Texture2D
@export var tampilkan_armor_visual: bool = true

var mode_darma_prolog: bool = false
var tekstur_override: Texture2D = null
var warna_sprite_override: Color = Color.WHITE

@export var durasi_resonance: float = 4.0
@export var cooldown_resonance: float = 8.0
@export var radius_resonance: float = 340.0

@export var sfx_hurt: AudioStream = preload("res://assets/audio/sfx/player_hurt.wav")
@export var sfx_heal: AudioStream = preload("res://assets/audio/sfx/drink_potion.wav")
@export var sfx_skill_helm: AudioStream = preload("res://assets/audio/sfx/skill_helm.wav")

var last_dir: Vector2 = Vector2.DOWN  
var stamina: float = 100.0
var sedang_dash: bool = false
var sedang_terjang: bool = false
var sisa_delay_stamina: float = 0.0
var sisa_cd_dash: float = 0.0
var is_dead: bool = false
var mode_autopilot: bool = false

var izin_attack: bool = true
var izin_dash: bool = true
var izin_potion: bool = true
var izin_skill: bool = true
var pengali_serang_aktif: float = 1.0
var tipe_serang_aktif: String = "normal"

var resonance_aktif: bool = false
var sisa_durasi_helm: float = 0.0
var sisa_cd_helm: float = 0.0
var daftar_tanda_resonansi: Array[Node2D] = []

var kekuatan_guncang: float = 0.0
var durasi_guncang: float = 0.0
var sisa_guncang: float = 0.0

@onready var sprite = $Sprite2D
@onready var aura_player: Polygon2D = $AuraResonance
@onready var anim = $AnimationPlayer
@onready var dash_timer = $DashTimer
@onready var state_machine = $StateMachine
@onready var hitbox = $Hitbox
@onready var timer_kebal = $TimerKebal
@onready var hurtbox = $Hurtbox
@onready var kamera: Camera2D = get_node_or_null("Camera2D")
@onready var skill_armor: SkillArmor = get_node_or_null("SkillArmor") as SkillArmor

var last_anim_dir = "_bawah"

func _ready() -> void:
	set_collision_mask_value(6, true)
	if has_node("hud"):
		$hud.visible = true
	if GameManager.pakai_posisi_checkpoint:
		global_position = GameManager.checkpoint_posisi
		GameManager.pakai_posisi_checkpoint = false
	elif GameManager.pakai_posisi_pindah_zona:
		global_position = GameManager.posisi_pindah_zona
		GameManager.pakai_posisi_pindah_zona = false
	elif GameManager.checkpoint_posisi == Vector2.ZERO and get_tree().current_scene:
		if get_tree().current_scene.scene_file_path != "":
			GameManager.checkpoint_scene = get_tree().current_scene.scene_file_path
			
	GlobalSignal.stat_player_berubah.connect(update_stat_player)
	GlobalSignal.kamera_guncang.connect(mulai_guncang_kamera)
	GlobalSignal.pakai_skill_armor.connect(_on_pakai_skill_armor)
	GlobalSignal.armor_dibuka.connect(_on_armor_dibuka)
	update_stat_player()
	
	state_machine.inisialisasi(self)
	if skill_armor:
		skill_armor.inisialisasi(self)
	set_mode_kontrol(mode_kontrol)
	set_tampilan_kecil(tampilan_kecil)
	update_tampilan_armor(false)
	GlobalSignal.stamina_berubah.emit(stamina, max_stamina)
	GlobalSignal.hp_berubah.emit(GameManager.hp, GameManager.max_hp)


func set_mode_kontrol(mode_baru: ModeKontrol) -> void:
	mode_kontrol = mode_baru
	match mode_kontrol:
		ModeKontrol.NORMAL:
			izin_attack = true
			izin_dash = true
			izin_potion = true
			izin_skill = true
			if has_node("hud") and $hud.has_method("set_mode_hud_combat"):
				$hud.set_mode_hud_combat(true)
		ModeKontrol.HANYA_GERAK:
			izin_attack = false
			izin_dash = false
			izin_potion = false
			izin_skill = false
			_matikan_resonance_sight()
			if skill_armor:
				skill_armor.reset_semua_skill()
			if has_node("hud") and $hud.has_method("set_mode_hud_combat"):
				$hud.set_mode_hud_combat(false)
		ModeKontrol.TUTORIAL:
			izin_attack = false
			izin_dash = false
			izin_potion = false
			izin_skill = false
			if has_node("hud") and $hud.has_method("set_mode_hud_combat"):
				$hud.set_mode_hud_combat(true)

func atur_izin_tutorial(p_serang: bool, p_dash: bool, p_potion: bool, p_skill: bool = false) -> void:
	mode_kontrol = ModeKontrol.TUTORIAL
	izin_attack = p_serang
	izin_dash = p_dash
	izin_potion = p_potion
	izin_skill = p_skill

func set_tampilan_kecil(kecil: bool) -> void:
	tampilan_kecil = kecil
	if sprite == null:
		return
	if kecil:
		sprite.scale = Vector2(0.75, 0.75)
	else:
		sprite.scale = Vector2.ONE
	update_tampilan_armor(false)

func _on_armor_dibuka(_nama_armor: String) -> void:
	update_tampilan_armor(true)

func set_mode_darma_prolog(aktif: bool, tex: Texture2D = null, tint: Color = Color.WHITE) -> void:
	mode_darma_prolog = aktif
	tekstur_override = tex if aktif else null
	warna_sprite_override = tint if aktif else Color.WHITE
	if sprite:
		sprite.self_modulate = warna_sprite_override
	if not aktif:
		_matikan_resonance_sight()
		if skill_armor:
			skill_armor.reset_semua_skill()
	update_tampilan_armor(false)
	if has_node("hud") and $hud.has_method("sinkronkan_slot_armor"):
		$hud.sinkronkan_slot_armor()

func set_sorot_skill_4(aktif: bool) -> void:
	if has_node("hud") and $hud.has_method("set_sorot_skill_4"):
		$hud.set_sorot_skill_4(aktif)

func update_tampilan_armor(dengan_kilau: bool = false) -> void:
	if sprite == null:
		return
	var tex_target: Texture2D = TEX_BASKARA_POLOS
	var di_prolog: bool = GameManager.level_aktif_id.begins_with("prolog_")
	
	if tekstur_override != null:
		tex_target = tekstur_override
	elif tampilan_kecil and tekstur_kecil_custom:
		tex_target = tekstur_kecil_custom
	elif tampilkan_armor_visual and not tampilan_kecil and not di_prolog:
		var ada_helm: bool = GameManager.armor_dimiliki.get("helm", false)
		var ada_chest: bool = GameManager.armor_dimiliki.get("chest", false)
		var ada_leg: bool = GameManager.armor_dimiliki.get("leg", false)
		var ada_boots: bool = GameManager.armor_dimiliki.get("boots", false)
		var total_armor: int = int(ada_helm) + int(ada_chest) + int(ada_leg) + int(ada_boots)
		
		if total_armor >= 4:
			tex_target = TEX_BASKARA_FULL_ARMOR
		elif (ada_helm and ada_chest and ada_leg) or total_armor == 3:
			tex_target = TEX_BASKARA_HELM_CHEST_LEGS
		elif (ada_helm and ada_chest) or total_armor == 2:
			tex_target = TEX_BASKARA_HELM_CHEST
		elif ada_helm or total_armor == 1:
			tex_target = TEX_BASKARA_HELM
			
	if tex_target == null:
		return
	var berubah: bool = (sprite.texture != tex_target)
	sprite.texture = tex_target
	sprite.hframes = 8
	var vframes_baru: int = maxi(1, int(round(float(tex_target.get_height()) / 64.0)))
	sprite.vframes = vframes_baru
	var maks_frame: int = maxi(0, sprite.hframes * sprite.vframes - 1)
	if sprite.frame > maks_frame:
		sprite.frame = 0
		
	if dengan_kilau and berubah and not is_dead:
		sprite.modulate = Color(2.4, 2.0, 2.8, 1.0)
		var warna_normal: Color = Color(0.82, 0.96, 1.0, 1.0) if resonance_aktif else Color.WHITE
		var tw = create_tween()
		tw.tween_property(sprite, "modulate", warna_normal, 0.35)


func set_pengali_serang(pengali: float, tipe: String = "normal") -> void:
	pengali_serang_aktif = maxf(0.1, pengali)
	tipe_serang_aktif = tipe
	update_stat_player()

func update_stat_player() -> void:
	if hitbox:
		var dmg_f: float = float(damage_dasar + GameManager.bonus_damage)
		if skill_armor:
			dmg_f += float(skill_armor.ambil_bonus_damage())
		if resonance_aktif:
			dmg_f *= 1.5
		if pengali_serang_aktif != 1.0:
			dmg_f *= pengali_serang_aktif
		hitbox.damage = maxi(1, int(round(dmg_f)))


func _process(delta: float) -> void:
	if kamera and sisa_guncang > 0.0:
		sisa_guncang = maxf(0.0, sisa_guncang - delta)
		if sisa_guncang > 0.0 and durasi_guncang > 0.0:
			var rasio: float = sisa_guncang / durasi_guncang
			var kuat: float = kekuatan_guncang * rasio
			kamera.offset = Vector2(roundf(randf_range(-kuat, kuat)), roundf(randf_range(-kuat, kuat)))
		else:
			kamera.offset = Vector2.ZERO
			
	if aura_player and aura_player.visible:
		aura_player.rotation += delta * 2.5
		
	for tanda in daftar_tanda_resonansi:
		if tanda and is_instance_valid(tanda):
			tanda.rotation += delta * 4.0


func _physics_process(delta: float) -> void:
	move_and_slide()
	if is_dead:
		return
	
	if sisa_cd_dash > 0.0:
		sisa_cd_dash = maxf(0.0, sisa_cd_dash - delta)
	if sisa_delay_stamina > 0.0:
		sisa_delay_stamina = maxf(0.0, sisa_delay_stamina - delta)
	
	if not sedang_dash and sisa_delay_stamina <= 0.0 and stamina < max_stamina:
		stamina = minf(stamina + regen_stamina * delta, max_stamina)
		GlobalSignal.stamina_berubah.emit(stamina, max_stamina)
		
	if resonance_aktif:
		sisa_durasi_helm -= delta
		if sisa_durasi_helm <= 0.0:
			_matikan_resonance_sight()
			
	if sisa_cd_helm > 0.0:
		sisa_cd_helm = maxf(0.0, sisa_cd_helm - delta)
		GlobalSignal.skill_cooldown_berubah.emit("helm", sisa_cd_helm, cooldown_resonance)


func mulai_guncang_kamera(kekuatan: float, durasi: float) -> void:
	if kekuatan >= kekuatan_guncang or sisa_guncang <= 0.0:
		kekuatan_guncang = kekuatan
		durasi_guncang = maxf(0.05, durasi)
		sisa_guncang = durasi_guncang


func update_arah():
	if velocity != Vector2.ZERO:
		last_dir = velocity.normalized()
	if absf(velocity.x) > absf(velocity.y) and velocity.x != 0:
		last_anim_dir = "_horizon"
		sprite.flip_h = (velocity.x < 0)
		hitbox.scale.x = -1 if velocity.x < 0 else 1
	elif velocity.y < 0:
		last_anim_dir = "_atas"
	elif velocity.y > 0:
		last_anim_dir = "_bawah"


func mulai_autopilot() -> void:
	mode_autopilot = true
	velocity = Vector2.ZERO
	state_machine.ganti_state("idle")

func selesai_autopilot() -> void:
	mode_autopilot = false
	velocity = Vector2.ZERO
	state_machine.ganti_state("idle")

func gerak_autopilot(arah: Vector2, kec: float) -> void:
	velocity = arah * kec
	update_arah()
	anim.play("run" + last_anim_dir)

func berhenti_autopilot(arah_hadap: String = "") -> void:
	velocity = Vector2.ZERO
	match arah_hadap.to_lower():
		"atas":
			last_anim_dir = "_atas"
			last_dir = Vector2.UP
		"bawah":
			last_anim_dir = "_bawah"
			last_dir = Vector2.DOWN
		"kiri":
			last_anim_dir = "_horizon"
			sprite.flip_h = true
			hitbox.scale.x = -1
			last_dir = Vector2.LEFT
		"kanan":
			last_anim_dir = "_horizon"
			sprite.flip_h = false
			hitbox.scale.x = 1
			last_dir = Vector2.RIGHT
	anim.play("idle" + last_anim_dir)

func set_hud_tampil(tampil: bool) -> void:
	if has_node("hud/MarginContainer"):
		$hud/MarginContainer.visible = tampil
	if tampil and has_node("hud") and $hud.has_method("set_mode_hud_combat"):
		$hud.set_mode_hud_combat(mode_kontrol != ModeKontrol.HANYA_GERAK)


func _on_hurtbox_kena_hit(damage_masuk: int, _posisi_penyerang: Vector2) -> void:
	if kebal or sedang_dash or sedang_terjang or is_dead or GameManager.sedang_cutscene or DialogManager.sedang_fade:
		return
	if skill_armor and skill_armor.serap_damage_tameng(_posisi_penyerang):
		return
	if mode_darma_prolog:
		var pengurangan: int = mini(damage_masuk, maxi(0, GameManager.hp - 25))
		if pengurangan > 0:
			GameManager.ubah_hp(-pengurangan)
	else:
		GameManager.ubah_hp(-damage_masuk)
	AudioManager.play_sfx(sfx_hurt, 0.08)
	GlobalSignal.kamera_guncang.emit(4.5, 0.18)
	GameManager.efek_hitstop(0.06, 0.06)
	
	if GameManager.hp <= 0:
		_matikan_resonance_sight()
		if skill_armor:
			skill_armor.reset_semua_skill()
		state_machine.ganti_state("dead")
		return
		
	kebal = true
	sprite.modulate = Color(8.0, 8.0, 8.0, 1.0)
	var tw = create_tween()
	tw.tween_property(sprite, "modulate", Color(1.0, 0.3, 0.3, 0.9), 0.07)
	timer_kebal.start()


func _on_timer_kebal_timeout() -> void:
	kebal = false
	if not is_dead:
		sprite.modulate = Color(0.82, 0.96, 1.0, 1.0) if resonance_aktif else Color(1, 1, 1, 1)


func _unhandled_input(event: InputEvent) -> void:
	if is_dead or not GameManager.boleh_kontrol_player():
		return
	if event.is_action_pressed("pakai_potion"):
		if izin_potion and GameManager.pakai_potion():
			AudioManager.play_sfx(sfx_heal, 0.05)
			efek_heal()
			GlobalSignal.player_berhasil_potion.emit()
	elif event.is_action_pressed("skill_helm"):
		if izin_skill:
			aktifkan_resonance_sight()
	elif event.is_action_pressed("skill_chest"):
		if izin_skill and skill_armor:
			skill_armor.coba_aktifkan("chest")
	elif event.is_action_pressed("skill_leg"):
		if izin_skill and skill_armor:
			skill_armor.coba_aktifkan("leg")
	elif event.is_action_pressed("skill_boots"):
		if izin_skill and skill_armor:
			skill_armor.coba_aktifkan("boots")


func _on_pakai_skill_armor(nama_armor: String) -> void:
	if not izin_skill or is_dead or not GameManager.boleh_kontrol_player():
		return
	if nama_armor == "helm":
		aktifkan_resonance_sight()
	elif skill_armor:
		skill_armor.coba_aktifkan(nama_armor)


func aktifkan_resonance_sight() -> void:
	if not GameManager.armor_dimiliki.get("helm", false):
		return
	if sisa_cd_helm > 0.0:
		return
		
	resonance_aktif = true
	sisa_durasi_helm = durasi_resonance
	sisa_cd_helm = cooldown_resonance
	update_stat_player()
	
	GlobalSignal.skill_cooldown_berubah.emit("helm", sisa_cd_helm, cooldown_resonance)
	GlobalSignal.status_skill_aktif.emit("helm", true)
	GlobalSignal.kamera_guncang.emit(2.6, 0.14)
	GlobalSignal.tampilkan_pesan.emit("Resonance Sight Aktif! (1.5x Damage)")
	AudioManager.play_sfx(sfx_skill_helm, 0.05)
	
	if get_parent():
		var pulse = GelombangResonansi.new()
		pulse.global_position = global_position + Vector2(0, -6)
		pulse.radius_maks = radius_resonance
		get_parent().add_child(pulse)
		
	_pasang_aura_player()
	_tandai_musuh_sekitar()


func _pasang_aura_player() -> void:
	if aura_player:
		aura_player.rotation = 0.0
		aura_player.visible = true
	if not kebal:
		sprite.modulate = Color(0.82, 0.96, 1.0, 1.0)


func _tandai_musuh_sekitar() -> void:
	_bersihkan_tanda_resonansi()
	for musuh in get_tree().get_nodes_in_group("enemy"):
		if musuh is Node2D and is_instance_valid(musuh) and not musuh.get("is_dead"):
			if global_position.distance_to(musuh.global_position) <= radius_resonance:
				var tanda = _buat_tanda_weakpoint()
				tanda.position = Vector2(0, -14)
				musuh.add_child(tanda)
				daftar_tanda_resonansi.append(tanda)


func _buat_tanda_weakpoint() -> Node2D:
	var penanda = Node2D.new()
	penanda.z_index = 8
	var garis = Line2D.new()
	garis.width = 1.8
	garis.closed = true
	garis.default_color = Color(0.28, 0.95, 1.0, 0.95)
	garis.points = PackedVector2Array([
		Vector2(0, -11), Vector2(11, 0), Vector2(0, 11), Vector2(-11, 0)
	])
	penanda.add_child(garis)
	
	var inti = Polygon2D.new()
	inti.color = Color(1.0, 0.9, 0.45, 0.8)
	inti.polygon = PackedVector2Array([
		Vector2(0, -4), Vector2(4, 0), Vector2(0, 4), Vector2(-4, 0)
	])
	penanda.add_child(inti)
	return penanda


func _bersihkan_tanda_resonansi() -> void:
	for tanda in daftar_tanda_resonansi:
		if tanda and is_instance_valid(tanda):
			tanda.queue_free()
	daftar_tanda_resonansi.clear()


func _matikan_resonance_sight() -> void:
	if not resonance_aktif:
		return
	resonance_aktif = false
	sisa_durasi_helm = 0.0
	update_stat_player()
	_bersihkan_tanda_resonansi()
	if aura_player:
		aura_player.visible = false
	if not kebal and not is_dead:
		sprite.modulate = Color.WHITE
	GlobalSignal.status_skill_aktif.emit("helm", false)


func catat_dash_dipakai() -> void:
	sisa_delay_stamina = stamina_regen_delay
	sisa_cd_dash = dash_cooldown

func boleh_dash() -> bool:
	if not izin_dash or is_dead or mode_autopilot or sedang_dash or sedang_terjang or sisa_cd_dash > 0.0 or not GameManager.boleh_kontrol_player():
		return false
	return stamina >= biaya_dash

func boleh_serang() -> bool:
	if not izin_attack or is_dead or mode_autopilot or sedang_terjang or not GameManager.boleh_kontrol_player():
		return false
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var kontrol_hover: Control = get_viewport().gui_get_hovered_control()
		if kontrol_hover != null and kontrol_hover is BaseButton:
			return false
	return true

func efek_heal() -> void:
	sprite.modulate = Color(0.4, 1.0, 0.4)
	var warna_balik = Color(0.82, 0.96, 1.0, 1.0) if resonance_aktif else Color.WHITE
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", warna_balik, 0.25)
