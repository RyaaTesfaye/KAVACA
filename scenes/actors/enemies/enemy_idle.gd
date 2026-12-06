extends State

var waktu_diam : float = 0.0

func masuk():
	aktor.velocity = Vector2(0,0)
	aktor.mainkan_anim("idle")
	waktu_diam = randf_range(1.0, 3.0)


func update_physics(delta: float):
	if aktor.target != null:
		pindah_state.emit("enemy_move")
		return
		
	waktu_diam -= delta
	
	if waktu_diam <= 0:
		pindah_state.emit("enemy_wander")
