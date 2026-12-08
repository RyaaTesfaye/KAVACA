extends State

@export var gerak_serang: float = 80.0
@export var rem_serang: float = 600.0
@export var sfx_slash: AudioStream = preload("res://assets/audio/sfx/player_slash.wav")
@export var sfx_stab: AudioStream = preload("res://assets/audio/sfx/player_stab.wav")

var step_attack : int = 0
var daftar_aniamasi = ["slash", "slash2", "stab"]
var lanjut_attack: bool = false
var arah_buffer: Vector2 = Vector2.ZERO

func _terapkan_arah_input(arah_pilihan: Vector2) -> void:
	var input_aktif: Vector2 = Input.get_vector("move_kiri", "move_kanan", "move_atas", "move_bawah")
	var arah_baru: Vector2 = input_aktif if input_aktif != Vector2.ZERO else arah_pilihan
	if arah_baru == Vector2.ZERO:
		return
	aktor.last_dir = arah_baru.normalized()
	if absf(arah_baru.x) >= absf(arah_baru.y) and arah_baru.x != 0.0:
		aktor.last_anim_dir = "_horizon"
		aktor.sprite.flip_h = (arah_baru.x < 0.0)
		aktor.hitbox.scale.x = -1 if arah_baru.x < 0.0 else 1
	elif arah_baru.y < 0.0:
		aktor.last_anim_dir = "_atas"
	elif arah_baru.y > 0.0:
		aktor.last_anim_dir = "_bawah"

func masuk():
	lanjut_attack = false
	_terapkan_arah_input(arah_buffer)
	arah_buffer = Vector2.ZERO
	
	var nama_gerak: String = daftar_aniamasi[step_attack]
	if nama_gerak == "stab":
		aktor.set_pengali_serang(1.1, "stab")
		AudioManager.play_sfx(sfx_stab, 0.08)
	else:
		aktor.set_pengali_serang(1.0, "normal")
		AudioManager.play_sfx(sfx_slash, 0.12)
	aktor.anim.play(nama_gerak + aktor.last_anim_dir)
	
	var arah_serang = Vector2.ZERO
	if aktor.last_anim_dir == "_atas":
		arah_serang = Vector2.UP
	elif aktor.last_anim_dir == "_bawah":
		arah_serang = Vector2.DOWN
	elif aktor.last_anim_dir == "_horizon":
		arah_serang = Vector2.LEFT if aktor.sprite.flip_h else Vector2.RIGHT
		
	aktor.velocity = arah_serang * gerak_serang

func update_physics(delta: float):
	if aktor.sedang_terjang:
		return
	if Input.is_action_just_pressed("dash") and aktor.boleh_dash():
		pindah_state.emit("Dash")
		return
	if Input.is_action_just_pressed("attack") and aktor.boleh_serang():
		lanjut_attack = true
		var input_buf: Vector2 = Input.get_vector("move_kiri", "move_kanan", "move_atas", "move_bawah")
		if input_buf != Vector2.ZERO:
			arah_buffer = input_buf
	elif lanjut_attack:
		var input_lanjut: Vector2 = Input.get_vector("move_kiri", "move_kanan", "move_atas", "move_bawah")
		if input_lanjut != Vector2.ZERO:
			arah_buffer = input_lanjut
		
	aktor.velocity = aktor.velocity.move_toward(Vector2.ZERO, rem_serang * delta)

func keluar():
	step_attack = 0
	lanjut_attack = false
	arah_buffer = Vector2.ZERO
	if aktor and aktor.has_method("set_pengali_serang"):
		aktor.set_pengali_serang(1.0, "normal")
	aktor.hitbox.get_node("CollisionShape2D").set_deferred("disabled", true)

func _on_animasi_selesai(nama_animasi: String):
	if aktor == null or aktor.state_machine == null or aktor.state_machine.current_state != self:
		return
	if nama_animasi.begins_with("slash") or nama_animasi.begins_with("stab"):
		if lanjut_attack == true: 
			step_attack += 1
			
			if step_attack >= daftar_aniamasi.size(): 
				step_attack = 0
				pindah_state.emit("idle")
			else:
				masuk() 
		else:
			step_attack = 0
			pindah_state.emit("idle")
