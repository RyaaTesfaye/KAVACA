extends State

func update_physics(_delta: float):
	if aktor.mode_autopilot or aktor.sedang_terjang:
		return
	if not GameManager.boleh_kontrol_player():
		pindah_state.emit("Idle")
		return
	if Input.is_action_just_pressed("dash") and aktor.boleh_dash():
		pindah_state.emit("Dash")
		return
	if Input.is_action_just_pressed("attack") and aktor.boleh_serang():
		pindah_state.emit("attack")
		return
		
	var input_dir = Input.get_vector("move_kiri","move_kanan","move_atas","move_bawah")

	if input_dir != Vector2(0,0):
		aktor.velocity = input_dir * aktor.speed 
		aktor.update_arah()
		aktor.anim.play("run" + aktor.last_anim_dir)
	else:
		pindah_state.emit("Idle")
