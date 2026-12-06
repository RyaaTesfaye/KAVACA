extends State

func masuk():
	if not aktor.mode_autopilot:
		aktor.velocity = Vector2(0,0)
		aktor.anim.play("idle" + aktor.last_anim_dir)
	
func update_physics(_delta: float):
	if aktor.mode_autopilot or aktor.sedang_terjang:
		return
	if not GameManager.boleh_kontrol_player():
		aktor.velocity = Vector2.ZERO
		return
	if Input.is_action_just_pressed("dash") and aktor.boleh_dash():
		pindah_state.emit("Dash")
		return
	if Input.is_action_just_pressed("attack") and aktor.boleh_serang():
		pindah_state.emit("Attack")
		return
	
	var input_dir = Input.get_vector("move_kiri","move_kanan","move_atas","move_bawah")

	if input_dir != Vector2(0,0):
		pindah_state.emit("Move")
