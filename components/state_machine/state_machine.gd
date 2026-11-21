class_name StateMachine

extends Node

var current_state : State
var states = {}

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.update_physics(delta)

func inisialisasi(aktor: CharacterBody2D):
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.aktor = aktor
			child.pindah_state.connect(ganti_state)
			if child.name.to_lower() == "attack":
				aktor.anim.animation_finished.connect(child._on_animasi_selesai)
	if get_child_count() > 0:
		ganti_state(get_child(0).name.to_lower())
		
func ganti_state(nama_state_baru: String):
	var state_baru = states.get(nama_state_baru.to_lower())
	if !state_baru:
		return
	if current_state:
		current_state.keluar()
		
	current_state = state_baru
	
	current_state.masuk()
		
	
	
