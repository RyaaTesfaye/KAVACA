extends State


var waktu_jalan : float = 0.0

func masuk():
	var sudut_acak = randf_range(0, 360)
	var jarak_acak = randf_range(20.0, aktor.radius_patroli)
	var titik_tujuan = aktor.posisi_awal + Vector2.RIGHT.rotated(sudut_acak) * jarak_acak
	
	aktor.navagent.target_position = titik_tujuan
	
	waktu_jalan = randf_range(2.0, 4.0)
	
func update_physics(delta: float):
	if aktor.target != null:
		pindah_state.emit("enemy_move")
		return
		
	waktu_jalan -= delta
	
	if aktor.navagent.is_navigation_finished() or waktu_jalan <= 0:
		pindah_state.emit("enemy_idle")
		return
	
	var titik_belok = aktor.navagent.get_next_path_position()
	var arah_jalan = aktor.global_position.direction_to(titik_belok)
	
	aktor.velocity = arah_jalan * (aktor.speed * 0.5)
	
	if aktor.velocity.x != 0:
		aktor.sprite.flip_h = (aktor.velocity.x < 0)
	aktor.anim.play("move")
	aktor.move_and_slide()
