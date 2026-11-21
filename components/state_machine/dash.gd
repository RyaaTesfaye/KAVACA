extends State

func masuk():
	aktor.velocity = aktor.velocity.normalized() * (aktor.speed * aktor.kecepatan_dash)
	aktor.dash_timer.wait_time = aktor.durasi_dash
	aktor.dash_timer.start()
	await aktor.dash_timer.timeout
	pindah_state.emit("Idle")
