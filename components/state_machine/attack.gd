extends State

@export var gerak_serang: float = 120.0
@export var rem_serang: float = 600.0

var step_attack : int = 0
var daftar_aniamasi = ["slash", "slash2", "stab"]
var lanjut_attack: bool

func masuk():
	lanjut_attack = false
	aktor.anim.play(daftar_aniamasi[step_attack] + aktor.last_anim_dir)
	
	var arah_serang = Vector2.ZERO
	if aktor.last_anim_dir == "_atas":
		arah_serang = Vector2.UP
	elif aktor.last_anim_dir == "_bawah":
		arah_serang = Vector2.DOWN
	elif aktor.last_anim_dir == "_horizon":
		arah_serang = Vector2.LEFT if aktor.sprite.flip_h else Vector2.RIGHT
		
	aktor.velocity = arah_serang * gerak_serang

func update_physics(delta: float):
	if Input.is_action_just_pressed("attack"):
		lanjut_attack = true
		
	aktor.velocity = aktor.velocity.move_toward(Vector2.ZERO, rem_serang * delta)

func _on_animasi_selesai(nama_animasi: String):
	if nama_animasi.begins_with("slash") or nama_animasi.begins_with("stab"):
		if lanjut_attack == true: 
			step_attack += 1
			
			if step_attack >= daftar_aniamasi.size(): 
				step_attack = 0
				pindah_state.emit("idle")
			else:
				masuk() 
		else:
			step_attack = 0
			pindah_state.emit("idle")
