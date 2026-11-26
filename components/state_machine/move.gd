extends State

func update_physics(delta:float):
	if Input.is_action_just_pressed("dash") and aktor.stamina >= aktor.biaya_dash:
		pindah_state.emit("Dash")
		return
	if Input.is_action_just_pressed("attack"):
		pindah_state.emit("attack")
		return
		
	var input_dir = Input.get_vector("move_kiri","move_kanan","move_atas","move_bawah")

	if input_dir != Vector2(0,0):
		aktor.velocity = input_dir * aktor.speed 
	
		aktor.update_arah()
		aktor.anim.play("run" + aktor.last_anim_dir)
	else:
		pindah_state.emit("Idle")
	
