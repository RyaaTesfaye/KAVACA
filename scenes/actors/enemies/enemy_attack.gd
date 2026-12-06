extends State

const SCENE_AWAN_GAS: PackedScene = preload("res://scenes/objects/hazards/gas_racun.tscn")
const SCENE_PROYEKTIL: PackedScene = preload("res://scenes/objects/projectiles/proyektil_musuh.tscn")

var waktu_serang: float = 0.0
var durasi_serang: float = 0.68
var waktu_eksekusi: float = 0.34
var sudah_eksekusi: bool = false
var arah_serang: Vector2 = Vector2.RIGHT

func masuk() -> void:
	waktu_serang = 0.0
	sudah_eksekusi = false
	aktor.velocity = Vector2.ZERO
	aktor.sisa_cd_serang = aktor.cooldown_serang

	if aktor.target != null and is_instance_valid(aktor.target):
		var selisih: Vector2 = aktor.target.global_position - aktor.global_position
		arah_serang = selisih.normalized() if selisih.length() > 0.01 else Vector2.DOWN
	else:
		arah_serang = aktor.arah_hadap if aktor.arah_hadap.length() > 0.01 else Vector2.DOWN

	var tipe: String = aktor.tipe_serangan
	if tipe == "gas":
		durasi_serang = 0.68
		waktu_eksekusi = 0.33
		if aktor.sprite:
			aktor.sprite.modulate = Color(0.9, 1.25, 0.72, 1.0)
	elif tipe == "melee":
		durasi_serang = 0.56
		waktu_eksekusi = 0.14
	elif tipe == "bow":
		durasi_serang = 0.68
		waktu_eksekusi = 0.36
	elif tipe == "mage":
		durasi_serang = 0.82
		waktu_eksekusi = 0.42
		if aktor.sprite:
			aktor.sprite.modulate = Color(1.15, 0.88, 1.35, 1.0)
	else:
		durasi_serang = 0.4
		waktu_eksekusi = 0.2

	aktor.mainkan_anim("attack", arah_serang, true)

func update_physics(delta: float) -> void:
	if aktor.is_dead:
		return
	waktu_serang += delta

	var tipe: String = aktor.tipe_serangan
	if tipe == "melee":
		var aktif: bool = (waktu_serang >= 0.14 and waktu_serang <= 0.38)
		_atur_hitbox_melee(aktif)
		if aktif:
			aktor.velocity = arah_serang * 28.0
		else:
			aktor.velocity = aktor.velocity.move_toward(Vector2.ZERO, 240.0 * delta)
		aktor.move_and_slide()
	elif tipe == "bow":
		if not sudah_eksekusi and waktu_serang >= waktu_eksekusi:
			sudah_eksekusi = true
			if aktor.target != null and is_instance_valid(aktor.target):
				var selisih_b: Vector2 = aktor.target.global_position - aktor.global_position
				if selisih_b.length() > 0.01:
					arah_serang = selisih_b.normalized()
					aktor.perbarui_arah(arah_serang)
			_luncurkan_proyektil("panah", 185.0)
	elif tipe == "mage":
		if not sudah_eksekusi and waktu_serang >= waktu_eksekusi:
			sudah_eksekusi = true
			if aktor.target != null and is_instance_valid(aktor.target):
				var selisih_m: Vector2 = aktor.target.global_position - aktor.global_position
				if selisih_m.length() > 0.01:
					arah_serang = selisih_m.normalized()
					aktor.perbarui_arah(arah_serang)
			_luncurkan_proyektil("sihir", 150.0)
	elif tipe == "gas":
		if not sudah_eksekusi and waktu_serang >= waktu_eksekusi:
			sudah_eksekusi = true
			_lepaskan_gas_beracun()

	if waktu_serang >= durasi_serang:
		if aktor.target != null and is_instance_valid(aktor.target):
			pindah_state.emit("enemy_move")
		else:
			pindah_state.emit("enemy_idle")

func keluar() -> void:
	_atur_hitbox_melee(false)
	if aktor.sprite:
		aktor.sprite.modulate = aktor.warna_dasar
	aktor.velocity = Vector2.ZERO

func _atur_hitbox_melee(aktif: bool) -> void:
	if not aktor.has_node("HitboxSerang"):
		return
	var hb: Area2D = aktor.get_node("HitboxSerang")
	hb.damage = aktor.damage_serangan
	hb.position = Vector2(0.0, -6.0) + arah_serang * 14.0
	if hb.has_node("CollisionShape2D"):
		var col: CollisionShape2D = hb.get_node("CollisionShape2D")
		col.disabled = not aktif

func _lepaskan_gas_beracun() -> void:
	if aktor.get_parent() == null:
		return
	var gas: Node2D = SCENE_AWAN_GAS.instantiate()
	gas.global_position = aktor.global_position + Vector2(0.0, -4.0)
	gas.damage = aktor.damage_serangan
	aktor.get_parent().add_child(gas)

func _luncurkan_proyektil(tipe_proj: String, laju: float) -> void:
	if aktor.get_parent() == null:
		return
	var proj: Node2D = SCENE_PROYEKTIL.instantiate()
	proj.global_position = aktor.global_position + Vector2(0.0, -8.0) + arah_serang * 10.0
	proj.setup(tipe_proj, arah_serang, aktor.damage_serangan, laju)
	aktor.get_parent().add_child(proj)
