extends State


func masuk():
	aktor.velocity = Vector2.ZERO
	aktor.anim.play("take_damage")

func update_physics(delta: float):
	aktor.move_and_slide()
	
	if not aktor.anim.is_playing():
		pindah_state.emit("enemy_move") 
