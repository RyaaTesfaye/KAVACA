extends State

@export var sfx_mati: AudioStream = preload("res://assets/audio/sfx/player_death.wav")

func masuk():
	aktor.is_dead = true
	aktor.kebal = true
	aktor.sedang_dash = false
	aktor.velocity = Vector2.ZERO
	aktor.timer_kebal.stop()
	aktor.dash_timer.stop()
	aktor.sprite.modulate = Color.WHITE
	AudioManager.play_sfx(sfx_mati, 0.02)
	
	aktor.get_node("CollisionShape2D").set_deferred("disabled", true)
	aktor.hurtbox.get_node("CollisionShape2D").set_deferred("disabled", true)
	aktor.hitbox.get_node("CollisionShape2D").set_deferred("disabled", true)
	
	aktor.anim.play("collapse")
	await aktor.anim.animation_finished
	GlobalSignal.player_mati.emit()

func update_physics(_delta: float):
	aktor.velocity = Vector2.ZERO
