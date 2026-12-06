extends State


func masuk():
	aktor.velocity = Vector2.ZERO
	aktor.mainkan_anim("take_damage", -aktor.arah_knockback, true)
	aktor.velocity = aktor.arah_knockback * aktor.kuat_knockback

func update_physics(delta: float):
	aktor.velocity = aktor.velocity.move_toward(Vector2.ZERO, aktor.rem_knockback * delta)
	
	aktor.move_and_slide()
	
	
	if not aktor.anim.is_playing():
		pindah_state.emit("enemy_move") 
