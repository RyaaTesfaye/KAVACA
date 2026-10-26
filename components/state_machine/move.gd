extends State

func update_physics(delta:float):
	if Input.is_action_just_pressed("dash"):
		pindah_state.emit("Dash")
		return
		
	var input_dir = Input.get_vector("move_kiri","move_kanan","move_atas","move_bawah")

	if input_dir != Vector2(0,0):
		player.velocity = input_dir * player.speed 
	
		player.update_arah()
		player.anim.play("run" + player.last_anim_dir)
	else:
		pindah_state.emit("Idle")
	
