extends State

func masuk():
	aktor.timer_rute.start()

func update_physics(delta: float):
	if aktor.target == null:
		pindah_state.emit("enemy_idle")
		return
		
	var jarak_dari_markas = aktor.global_position.distance_to(aktor.posisi_awal)
	if jarak_dari_markas > aktor.jarak_maks_kejar:
		pindah_state.emit("enemy_return")
		return
		
	var titik_belok = aktor.navagent.get_next_path_position()
	var arah_target = aktor.global_position.direction_to(titik_belok)
	
	aktor.velocity = arah_target * aktor.speed
	
	if aktor.velocity.x !=0:
		aktor.sprite.flip_h = (aktor.velocity.x < 0)
	aktor.anim.play("move")
	aktor.move_and_slide()
