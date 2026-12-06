extends State

@export var gerak_serang: float = 80.0
@export var rem_serang: float = 600.0
@export var sfx_slash: AudioStream = preload("res://assets/audio/sfx/player_slash.wav")
@export var sfx_stab: AudioStream = preload("res://assets/audio/sfx/player_stab.wav")

var step_attack : int = 0
var daftar_aniamasi = ["slash", "slash2", "stab"]
var lanjut_attack: bool

func masuk():
	lanjut_attack = false
	var nama_gerak: String = daftar_aniamasi[step_attack]
	aktor.anim.play(nama_gerak + aktor.last_anim_dir)
	
	if nama_gerak == "stab":
		AudioManager.play_sfx(sfx_stab, 0.08)
	else:
		AudioManager.play_sfx(sfx_slash, 0.12)
	
	var arah_serang = Vector2.ZERO
	if aktor.last_anim_dir == "_atas":
		arah_serang = Vector2.UP
	elif aktor.last_anim_dir == "_bawah":
		arah_serang = Vector2.DOWN
	elif aktor.last_anim_dir == "_horizon":
		arah_serang = Vector2.LEFT if aktor.sprite.flip_h else Vector2.RIGHT
		
	aktor.velocity = arah_serang * gerak_serang

func update_physics(delta: float):
	if aktor.sedang_terjang:
		return
	if Input.is_action_just_pressed("attack") and aktor.boleh_serang():
		lanjut_attack = true
		
	aktor.velocity = aktor.velocity.move_toward(Vector2.ZERO, rem_serang * delta)

func keluar():
	step_attack = 0
	lanjut_attack = false
	aktor.hitbox.get_node("CollisionShape2D").set_deferred("disabled", true)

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
