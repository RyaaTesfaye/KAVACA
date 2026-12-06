extends State

@export var sfx_dash: AudioStream = preload("res://assets/audio/sfx/player_dash.wav")

func masuk():
	aktor.stamina = maxf(0.0, aktor.stamina - aktor.biaya_dash)
	aktor.sisa_delay_stamina = aktor.stamina_regen_delay
	GlobalSignal.stamina_berubah.emit(aktor.stamina, aktor.max_stamina)
	
	var input_dir = Input.get_vector("move_kiri", "move_kanan", "move_atas", "move_bawah")
	var arah_dash = input_dir if input_dir != Vector2.ZERO else aktor.velocity.normalized()
	if arah_dash == Vector2.ZERO:
		arah_dash = aktor.last_dir
		
	aktor.velocity = arah_dash * (aktor.speed * aktor.kecepatan_dash)
	aktor.update_arah()
	
	aktor.sedang_dash = true
	aktor.set_collision_mask_value(6, false)
	AudioManager.play_sfx(sfx_dash, 0.1)
	GlobalSignal.player_berhasil_dash.emit()
	var skala_anim: float = clampf(0.8 / maxf(0.05, aktor.durasi_dash), 2.5, 6.0)
	aktor.anim.play("dodge" + aktor.last_anim_dir, -1, skala_anim)
	aktor.dash_timer.wait_time = aktor.durasi_dash
	aktor.dash_timer.start()

func update_physics(_delta: float):
	if aktor.dash_timer.is_stopped():
		pindah_state.emit("Idle")

func keluar():
	aktor.sedang_dash = false
	aktor.set_collision_mask_value(6, true)
	aktor.velocity = Vector2.ZERO
	aktor.catat_dash_dipakai()
	if not aktor.dash_timer.is_stopped():
		aktor.dash_timer.stop()
