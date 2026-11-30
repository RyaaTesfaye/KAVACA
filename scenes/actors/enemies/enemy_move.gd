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
	var desired_velocity = arah_target * aktor.speed
	
	desired_velocity += hitung_separation()
	
	if desired_velocity.length() > aktor.speed:
		desired_velocity = desired_velocity.normalized() * aktor.speed
	var steering = desired_velocity - aktor.velocity
	aktor.velocity += steering * aktor.akselerasi * delta
	if abs(aktor.velocity.x) > 5.0:
		aktor.sprite.flip_h = (aktor.velocity.x < 0)
		
	aktor.anim.play("move")
	aktor.move_and_slide()
	
func hitung_separation() -> Vector2:
	var dorongan = Vector2.ZERO
	for musuh in get_tree().get_nodes_in_group("enemy"):
		if musuh == aktor or not is_instance_valid(musuh):
			continue
		var jarak = aktor.global_position.distance_to(musuh.global_position)
		if jarak < aktor.radius_pisah and jarak > 0.0:
			var arah_menjauh = musuh.global_position.direction_to(aktor.global_position)
			var bobot = (aktor.radius_pisah - jarak) / aktor.radius_pisah
			dorongan += arah_menjauh * bobot * aktor.kekuatan_pisah
			
	return dorongan
