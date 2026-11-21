extends State

func masuk():
	aktor.timer_rute.stop()
	aktor.navagent.target_position = aktor.posisi_awal
	
func update_physics(delta: float):
	if aktor.navagent.is_navigation_finished() or aktor.global_position.distance_to(aktor.posisi_awal) < 10.0:
		pindah_state.emit("enemy_idle")
		return
		
	var titik_belok = aktor.navagent.get_next_path_position()
	var arah_pulang = aktor.global_position.direction_to(titik_belok)
	
	aktor.velocity = arah_pulang * (aktor.speed * 0.5)
	
	if aktor.velocity.x != 0:
		aktor.sprite.flip_h = (aktor.velocity.x < 0)
	aktor.anim.play("move")
	aktor.move_and_slide()
