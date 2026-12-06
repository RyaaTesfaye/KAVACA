extends State


func masuk():
	aktor.timer_rute.start()

func update_physics(delta: float):
	if aktor.target == null or not is_instance_valid(aktor.target):
		aktor.target = null
		pindah_state.emit("enemy_idle")
		return

	if aktor.has_method("bisa_menyerang") and aktor.bisa_menyerang():
		pindah_state.emit("enemy_attack")
		return

	var jarak_dari_markas = aktor.global_position.distance_to(aktor.posisi_awal)
	if jarak_dari_markas > aktor.jarak_maks_kejar:
		pindah_state.emit("enemy_return")
		return

	var jarak_ke_target: float = aktor.global_position.distance_to(aktor.target.global_position)
	var tipe_s: String = aktor.get("tipe_serangan") if aktor.get("tipe_serangan") != null else "none"
	var is_ranged: bool = (tipe_s == "bow" or tipe_s == "mage")

	var desired_velocity: Vector2 = Vector2.ZERO
	if is_ranged and jarak_ke_target <= aktor.jarak_serang * 0.65:
		var arah_mundur: Vector2 = aktor.target.global_position.direction_to(aktor.global_position)
		desired_velocity = arah_mundur * (aktor.speed * 0.45)
	elif is_ranged and jarak_ke_target <= aktor.jarak_serang * 0.92:
		desired_velocity = Vector2.ZERO
	else:
		var titik_belok: Vector2 = aktor.target.global_position
		if aktor.navagent and not aktor.navagent.is_navigation_finished():
			var titik_nav: Vector2 = aktor.navagent.get_next_path_position()
			if titik_nav.distance_to(aktor.global_position) > 2.0:
				titik_belok = titik_nav
		var arah_target = aktor.global_position.direction_to(titik_belok)
		desired_velocity = arah_target * aktor.speed

	desired_velocity += hitung_separation()

	if desired_velocity.length() > aktor.speed:
		desired_velocity = desired_velocity.normalized() * aktor.speed
	var steering = desired_velocity - aktor.velocity
	aktor.velocity += steering * aktor.akselerasi * delta
	if is_ranged and aktor.target != null:
		var arah_hadap_t: Vector2 = aktor.target.global_position - aktor.global_position
		if arah_hadap_t.length() > 2.0:
			aktor.perbarui_arah(arah_hadap_t)
	elif aktor.velocity.length() > 5.0:
		aktor.perbarui_arah(aktor.velocity)

	if aktor.velocity.length() > 6.0:
		aktor.mainkan_anim("move")
	else:
		aktor.mainkan_anim("idle")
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
