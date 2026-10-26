extends State

func masuk():
	player.velocity = player.velocity.normalized() * (player.speed * player.kecepatan_dash)
	player.dash_timer.wait_time = player.durasi_dash
	player.dash_timer.start()
	await player.dash_timer.timeout
	pindah_state.emit("Idle")
