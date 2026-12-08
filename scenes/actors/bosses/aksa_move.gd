extends State

var durasi_kejar: float = 0.0

func masuk() -> void:
	durasi_kejar = randf_range(1.1, 1.5) if aktor.sedang_fase_dua() else randf_range(1.4, 1.9)
	aktor.timer_rute.start(0.2)

func update_physics(delta: float) -> void:
	if aktor.target == null or not is_instance_valid(aktor.target) or aktor.target.get("is_dead"):
		pindah_state.emit("aksa_idle")
		return
		
	durasi_kejar -= delta
	if durasi_kejar <= 0.0:
		pindah_state.emit(aktor.pilih_serangan_berikutnya())
		return
		
	var tujuan: Vector2 = aktor.target.global_position
	if not aktor.navagent.is_navigation_finished():
		var titik_nav: Vector2 = aktor.navagent.get_next_path_position()
		if titik_nav.distance_to(aktor.global_position) > 2.0:
			tujuan = titik_nav
			
	var arah = aktor.global_position.direction_to(tujuan)
	var kec_target: Vector2 = arah * aktor.kecepatan_aktif()
	var kemudi: Vector2 = kec_target - aktor.velocity
	aktor.velocity += kemudi * aktor.akselerasi * delta
	
	aktor.perbarui_arah(arah)
	aktor.mainkan_anim("move", arah)
	aktor.move_and_slide()
