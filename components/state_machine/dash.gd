extends State

func masuk():
	aktor.stamina -= aktor.biaya_dash
	GlobalSignal.stamina_berubah.emit(aktor.stamina, aktor.max_stamina)
	
	var arah_dash = aktor.velocity.normalized()

	if arah_dash == Vector2.ZERO:
		arah_dash = aktor.last_dir
		
	aktor.velocity = arah_dash * (aktor.speed * aktor.kecepatan_dash)

	aktor.update_arah()
		
	aktor.anim.play("dodge" + aktor.last_anim_dir, -1, 2.0)
	aktor.dash_timer.wait_time = aktor.durasi_dash
	aktor.dash_timer.start()
	await aktor.dash_timer.timeout
	pindah_state.emit("Idle")
