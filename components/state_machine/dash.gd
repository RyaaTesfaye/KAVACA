extends State

func masuk():
	aktor.stamina -= aktor.biaya_dash
	GlobalSignal.stamina_berubah.emit(aktor.stamina, aktor.max_stamina)
	aktor.velocity = aktor.velocity.normalized() * (aktor.speed * aktor.kecepatan_dash)

	if aktor.velocity.x < 0:
		aktor.sprite.flip_h = true
	elif aktor.velocity.x < 0:
		aktor.sprite.flip_h = false
		
	aktor.anim.play("dodge" + aktor.last_anim_dir, -1, 2.0)
	aktor.dash_timer.wait_time = aktor.durasi_dash
	aktor.dash_timer.start()
	await aktor.dash_timer.timeout
	pindah_state.emit("Idle")
