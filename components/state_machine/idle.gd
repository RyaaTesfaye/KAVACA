extends State

func masuk():
	player.velocity = Vector2(0,0)
	
	player.anim.play("idle" + player.last_anim_dir)
	
func update_physics(delta: float):
	if Input.is_action_just_pressed("dash"):
		pindah_state.emit("Dash")
		return
	
	var input_dir = Input.get_vector("move_kiri","move_kanan","move_atas","move_bawah")

	if input_dir != Vector2(0,0):
		pindah_state.emit("Move")
