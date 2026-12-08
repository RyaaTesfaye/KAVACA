extends State

var waktu_tunggu: float = 0.0

func masuk() -> void:
	aktor.velocity = Vector2.ZERO
	aktor.hadap_ke_target()
	aktor.mainkan_anim("idle")
	waktu_tunggu = 0.55 if aktor.sedang_fase_dua() else 0.9

func update_physics(delta: float) -> void:
	if aktor.sedang_intro:
		aktor.velocity = Vector2.ZERO
		return
	if aktor.target == null or not is_instance_valid(aktor.target):
		return
	if aktor.target.get("is_dead"):
		aktor.velocity = Vector2.ZERO
		return
		
	aktor.hadap_ke_target()
	aktor.mainkan_anim("idle")
	waktu_tunggu -= delta
	if waktu_tunggu <= 0.0:
		pindah_state.emit("aksa_move")
