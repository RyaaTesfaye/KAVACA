extends State

func masuk():
	aktor.velocity = Vector2(0,0)
	
	aktor.anim.play("idle" + aktor.last_anim_dir)
	
func update_physics(delta: float):
	if Input.is_action_just_pressed("dash") and aktor.stamina >= aktor.biaya_dash:
		pindah_state.emit("Dash")
		return
	if Input.is_action_just_pressed("attack"):
		pindah_state.emit("Attack")
		return
	
	var input_dir = Input.get_vector("move_kiri","move_kanan","move_atas","move_bawah")

	if input_dir != Vector2(0,0):
		pindah_state.emit("Move")
