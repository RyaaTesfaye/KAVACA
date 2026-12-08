extends State

const SCENE_PROYEKTIL_SIHIR: PackedScene = preload("res://scenes/objects/projectiles/proyektil_musuh.tscn")

enum Fase { WINDUP, RECOVERY }

var fase: Fase = Fase.WINDUP
var timer_fase: float = 0.0

func masuk() -> void:
	aktor.velocity = Vector2.ZERO
	aktor.hadap_ke_target()
	if aktor.get("adalah_varkas"):
		aktor.mainkan_anim("attack", Vector2.ZERO, true)
	else:
		aktor.mainkan_anim("idle")
	
	fase = Fase.WINDUP
	timer_fase = 0.35 if aktor.sedang_fase_dua() else 0.45
	
	var tw = create_tween()
	tw.tween_property(aktor.sprite, "scale", Vector2(aktor.skala_sprite_awal.x * 1.15, aktor.skala_sprite_awal.y * 0.85), timer_fase)

func update_physics(delta: float) -> void:
	aktor.hadap_ke_target()
	timer_fase -= delta
	
	if fase == Fase.WINDUP and timer_fase <= 0.0:
		_tembak_orb()
		aktor.sprite.scale = aktor.skala_sprite_awal
		fase = Fase.RECOVERY
		timer_fase = 0.35
	elif fase == Fase.RECOVERY and timer_fase <= 0.0:
		pindah_state.emit("aksa_idle")

func _tembak_orb() -> void:
	if aktor.target == null or not is_instance_valid(aktor.target) or aktor.get_parent() == null:
		return
		
	var arah_utama: Vector2 = (aktor.target.global_position - aktor.global_position).normalized()
	if arah_utama == Vector2.ZERO:
		arah_utama = Vector2.DOWN
		
	var jumlah_orb = 5 if aktor.sedang_fase_dua() else 3
	var sebar_derajat = 56.0 if aktor.sedang_fase_dua() else 34.0
	var kec_orb = 185.0 if aktor.sedang_fase_dua() else 155.0
	
	var pakai_sihir: bool = bool(aktor.get("adalah_varkas"))
	for i in range(jumlah_orb):
		var rasio = 0.0 if jumlah_orb == 1 else (float(i) / float(jumlah_orb - 1)) - 0.5
		var sudut = deg_to_rad(rasio * sebar_derajat)
		var arah_tembak: Vector2 = arah_utama.rotated(sudut)
		if pakai_sihir:
			var proj: Node2D = SCENE_PROYEKTIL_SIHIR.instantiate() as Node2D
			proj.global_position = aktor.global_position + Vector2(0, -12) + arah_tembak * 12.0
			proj.setup("sihir", arah_tembak, aktor.damage_proyektil, kec_orb)
			aktor.get_parent().add_child(proj)
		else:
			var orb = ProyektilAksa.new()
			orb.global_position = aktor.global_position + Vector2(0, -10)
			orb.arah = arah_tembak
			orb.kecepatan = kec_orb
			orb.damage = aktor.damage_proyektil
			aktor.get_parent().add_child(orb)
		
	AudioManager.play_sfx(aktor.sfx_shoot, 0.08)

func keluar() -> void:
	aktor.sprite.scale = aktor.skala_sprite_awal
