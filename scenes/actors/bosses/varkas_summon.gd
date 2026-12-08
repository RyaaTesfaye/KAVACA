extends State

const SCENE_TENGKORAK: PackedScene = preload("res://scenes/actors/enemies/skeleton_swordman.tscn")
const MAKS_PRAJURIT_AKTIF: int = 2

enum FaseSummon { CAST, SELESAI }

var fase: FaseSummon = FaseSummon.CAST
var waktu: float = 0.0
var sudah_panggil: bool = false

func masuk() -> void:
	aktor.velocity = Vector2.ZERO
	aktor.hadap_ke_target()
	fase = FaseSummon.CAST
	waktu = 0.42
	sudah_panggil = false
	aktor.mainkan_anim("attack", Vector2.ZERO, true)
	aktor.sprite.modulate = Color(1.5, 0.75, 1.8, 1.0)
	GlobalSignal.tampilkan_pesan.emit("Varkas membangkitkan pasukan tulang!")

func update_physics(delta: float) -> void:
	waktu -= delta
	if fase == FaseSummon.CAST and not sudah_panggil and waktu <= 0.0:
		sudah_panggil = true
		_bangkitkan_pasukan()
		aktor.sprite.modulate = aktor.warna_dasar
		fase = FaseSummon.SELESAI
		waktu = 0.45
	elif fase == FaseSummon.SELESAI and waktu <= 0.0:
		pindah_state.emit("aksa_idle")

func _bangkitkan_pasukan() -> void:
	if aktor.get_parent() == null:
		return
	var hidup_kini: int = aktor.hitung_summon_aktif()
	var jml_panggil: int = clampi(MAKS_PRAJURIT_AKTIF - hidup_kini, 0, 2)
	if jml_panggil <= 0:
		return
	AudioManager.play_sfx(aktor.sfx_slam, 0.06, -4.0)
	GlobalSignal.kamera_guncang.emit(3.5, 0.18)
	
	var offset_list: Array[Vector2] = [Vector2(-46, 18), Vector2(46, 18)]
	for i in range(jml_panggil):
		var pos_spawn: Vector2 = aktor.global_position + offset_list[i % offset_list.size()]
		_spawn_satu_tengkorak(pos_spawn)

func _spawn_satu_tengkorak(pos: Vector2) -> void:
	var induk: Node = aktor.get_parent()
	if induk == null:
		return
	var pulse: GelombangResonansi = GelombangResonansi.new()
	pulse.global_position = pos
	pulse.radius_awal = 6.0
	pulse.radius_maks = 34.0
	pulse.durasi = 0.45
	induk.add_child(pulse)
	if pulse.cincin_luar:
		pulse.cincin_luar.default_color = Color(0.85, 0.35, 1.0, 0.95)
	if pulse.cincin_dalam:
		pulse.cincin_dalam.default_color = Color(1.0, 0.45, 0.65, 0.85)
		
	var prajurit: Node2D = SCENE_TENGKORAK.instantiate() as Node2D
	prajurit.global_position = pos
	prajurit.set("max_hp", 24)
	prajurit.set("koin_drop", 0)
	prajurit.set("damage_serangan", 14)
	prajurit.set("speed", 58.0)
	var hb_kontak = prajurit.get_node_or_null("Hitbox")
	if hb_kontak:
		hb_kontak.set("damage", 12)
	var hb_serang = prajurit.get_node_or_null("HitboxSerang")
	if hb_serang:
		hb_serang.set("damage", 14)
	induk.add_child(prajurit)
	aktor.daftarkan_summon(prajurit)
	_jalankan_animasi_bangkit(prajurit)

func _jalankan_animasi_bangkit(prajurit: Node2D) -> void:
	if prajurit == null or not is_instance_valid(prajurit):
		return
	var fsm_p: Node = prajurit.get_node_or_null("StateMachine")
	var anim_p: AnimationPlayer = prajurit.get_node_or_null("AnimationPlayer") as AnimationPlayer
	var col_hurt: CollisionShape2D = prajurit.get_node_or_null("Hurtbox/CollisionShape2D") as CollisionShape2D
	var col_hit: CollisionShape2D = prajurit.get_node_or_null("Hitbox/CollisionShape2D") as CollisionShape2D
	if fsm_p:
		fsm_p.set_physics_process(false)
	if col_hurt:
		col_hurt.set_deferred("disabled", true)
	if col_hit:
		col_hit.set_deferred("disabled", true)
		
	if anim_p and anim_p.has_animation("collapse"):
		anim_p.play_backwards("collapse")
		await anim_p.animation_finished
	else:
		await aktor.get_tree().create_timer(0.45).timeout
		
	if prajurit == null or not is_instance_valid(prajurit) or bool(prajurit.get("is_dead")) or aktor.is_dead:
		return
	if anim_p and anim_p.has_animation("idle_bawah"):
		anim_p.play("idle_bawah")
	if col_hurt:
		col_hurt.set_deferred("disabled", false)
	if col_hit:
		col_hit.set_deferred("disabled", false)
	if fsm_p:
		fsm_p.set_physics_process(true)
	if aktor.target != null and is_instance_valid(aktor.target):
		prajurit.set("target", aktor.target)

func keluar() -> void:
	if aktor.sprite:
		aktor.sprite.modulate = aktor.warna_dasar
