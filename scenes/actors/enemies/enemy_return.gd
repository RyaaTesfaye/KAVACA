extends State

func masuk():
	aktor.timer_rute.stop()
	aktor.navagent.target_position = aktor.posisi_awal
	
func update_physics(_delta: float):
	if aktor.navagent.is_navigation_finished() or aktor.global_position.distance_to(aktor.posisi_awal) < 10.0:
		pindah_state.emit("enemy_idle")
		return
		
	var titik_belok: Vector2 = aktor.posisi_awal
	if aktor.navagent and not aktor.navagent.is_navigation_finished():
		var titik_nav: Vector2 = aktor.navagent.get_next_path_position()
		if titik_nav.distance_to(aktor.global_position) > 2.0:
			titik_belok = titik_nav
	var arah_pulang = aktor.global_position.direction_to(titik_belok)
	
	aktor.velocity = arah_pulang * (aktor.speed * 0.5)
	aktor.mainkan_anim("move", aktor.velocity)
	aktor.move_and_slide()
