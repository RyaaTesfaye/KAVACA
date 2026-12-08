class_name CutsceneTrigger
extends Node2D

signal cutscene_berakhir

@export var id_cutscene: String = ""
@export var auto_mulai: bool = true
@export var bisa_skip: bool = true
@export var sembunyikan_hud: bool = true
@export var pulihkan_kontrol_di_akhir: bool = true
@export var daftar_step: Array[CutsceneStep] = []

var sedang_jalan: bool = false
var minta_skip: bool = false

func _ready() -> void:
	var area = get_node_or_null("AreaTrigger") as Area2D
	if area and not area.body_entered.is_connected(_on_area_trigger_entered):
		area.body_entered.connect(_on_area_trigger_entered)
		
	if auto_mulai:
		await get_tree().physics_frame
		if not is_inside_tree():
			return
		await DialogManager.tunggu_fade_selesai()
		if not is_inside_tree():
			return
		await get_tree().create_timer(0.6).timeout
		if not is_inside_tree():
			return
		if not _apakah_sudah_selesai():
			mulai_cutscene()

func _exit_tree() -> void:
	minta_skip = true
	sedang_jalan = false

func _apakah_sudah_selesai() -> bool:
	return id_cutscene != "" and GameManager.cutscene_selesai.get(id_cutscene, false)

func _on_area_trigger_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not sedang_jalan and not _apakah_sudah_selesai():
		mulai_cutscene()

func _unhandled_input(event: InputEvent) -> void:
	if not sedang_jalan or not bisa_skip or get_tree().paused:
		return
	var tekan_skip: bool = (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB) \
		or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_BACK)
	if tekan_skip:
		get_viewport().set_input_as_handled()
		skip_cutscene()

func mulai_cutscene() -> void:
	if sedang_jalan or daftar_step.is_empty():
		return
		
	sedang_jalan = true
	minta_skip = false
	GameManager.sedang_cutscene = true
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		if player.has_method("mulai_autopilot"):
			player.mulai_autopilot()
		if sembunyikan_hud and player.has_method("set_hud_tampil"):
			player.set_hud_tampil(false)
			
	if bisa_skip:
		DialogManager.set_hint_skip(true)
		
	for step in daftar_step:
		if not is_inside_tree() or minta_skip or step == null:
			break
		await _jalankan_step(step)
		if not is_inside_tree():
			return
		
	if not is_inside_tree():
		return
	_akhiri_cutscene()

func skip_cutscene() -> void:
	if not sedang_jalan or minta_skip:
		return
	minta_skip = true
	DialogManager.paksa_henti_dialog()
	
	for step in daftar_step:
		if step and step.tipe == CutsceneStep.TipeStep.GERAK_KE:
			var aktor = _cari_aktor(step.target_aktor)
			if aktor:
				aktor.global_position = _ambil_posisi_tujuan(step)
				if aktor.has_method("berhenti_autopilot"):
					aktor.berhenti_autopilot(step.arah_akhir)

func _jalankan_step(step: CutsceneStep) -> void:
	match step.tipe:
		CutsceneStep.TipeStep.GERAK_KE:
			await _step_gerak(step)
		CutsceneStep.TipeStep.DIALOG:
			var baris_pakai: Array[DialogBaris] = step.daftar_baris
			if baris_pakai.is_empty() and step.data_dialog:
				baris_pakai = step.data_dialog.daftar_baris
			if not baris_pakai.is_empty() and not minta_skip:
				DialogManager.mulai_dialog(baris_pakai, self)
				await DialogManager.dialog_selesai
				if not is_inside_tree():
					return
		CutsceneStep.TipeStep.TUNGGU:
			var sisa = step.durasi
			while sisa > 0.0 and not minta_skip and is_inside_tree():
				await get_tree().process_frame
				if not is_inside_tree():
					return
				sisa -= get_process_delta_time()
		CutsceneStep.TipeStep.PLAY_ANIM:
			var aktor = _cari_aktor(step.target_aktor)
			if aktor and aktor.get("anim"):
				aktor.anim.play(step.nama_anim)
			if step.durasi > 0.0:
				var sisa_a = step.durasi
				while sisa_a > 0.0 and not minta_skip and is_inside_tree():
					await get_tree().process_frame
					if not is_inside_tree():
						return
					sisa_a -= get_process_delta_time()
		CutsceneStep.TipeStep.GESER_KAMERA:
			await _step_geser_kamera(step)
		CutsceneStep.TipeStep.RESET_KAMERA:
			await _step_reset_kamera(step.durasi)
		CutsceneStep.TipeStep.PINDAH_SCENE:
			if step.scene_tujuan != "":
				if id_cutscene != "":
					GameManager.cutscene_selesai[id_cutscene] = true
				DialogManager.set_hint_skip(false)
				GameManager.sedang_cutscene = false
				await GameManager.pindah_ke_zona(step.scene_tujuan, step.posisi_tujuan, step.teks_fade)

func _step_gerak(step: CutsceneStep) -> void:
	var aktor = _cari_aktor(step.target_aktor)
	if aktor == null:
		return
	var tujuan = _ambil_posisi_tujuan(step)
	var kec = maxf(20.0, step.speed_jalan)
	var mask_lama: int = -1
	if aktor is CollisionObject2D:
		mask_lama = aktor.collision_mask
		aktor.collision_mask = 0
		
	var batas_waktu: float = (aktor.global_position.distance_to(tujuan) / kec) + 1.5
	var berjalan: float = 0.0
	while not minta_skip and is_inside_tree() and is_instance_valid(aktor) and aktor.global_position.distance_to(tujuan) > 4.0 and berjalan < batas_waktu:
		var dt: float = get_physics_process_delta_time()
		berjalan += dt
		var arah = aktor.global_position.direction_to(tujuan)
		if aktor.has_method("gerak_autopilot"):
			aktor.gerak_autopilot(arah, kec)
		else:
			aktor.global_position = aktor.global_position.move_toward(tujuan, kec * dt)
		await get_tree().physics_frame
		if not is_inside_tree():
			return
		
	if is_instance_valid(aktor):
		if mask_lama >= 0 and aktor is CollisionObject2D:
			aktor.collision_mask = mask_lama
		if not minta_skip:
			aktor.global_position = tujuan
		if aktor.has_method("berhenti_autopilot"):
			aktor.berhenti_autopilot(step.arah_akhir)

func _step_geser_kamera(step: CutsceneStep) -> void:
	var cam = _ambil_kamera_player()
	if cam == null:
		return
	var induk_cam = cam.get_parent() as Node2D
	if induk_cam == null:
		return
	var tujuan = _ambil_posisi_tujuan(step)
	var offset_target: Vector2 = (tujuan - induk_cam.global_position).round()
	var dur = maxf(0.15, step.durasi)
	var tw = create_tween()
	tw.tween_property(cam, "position", offset_target, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	while tw.is_running() and not minta_skip and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			if tw.is_running():
				tw.kill()
			return
	if minta_skip and tw.is_running():
		tw.kill()

func _step_reset_kamera(durasi: float) -> void:
	var cam = _ambil_kamera_player()
	if cam == null:
		return
	var dur = maxf(0.15, durasi)
	var tw = create_tween()
	tw.tween_property(cam, "position", Vector2.ZERO, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	while tw.is_running() and not minta_skip and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			if tw.is_running():
				tw.kill()
			return
	if minta_skip and tw.is_running():
		tw.kill()
		if is_instance_valid(cam):
			cam.position = Vector2.ZERO

func _akhiri_cutscene() -> void:
	if not is_inside_tree():
		sedang_jalan = false
		minta_skip = false
		return
	var cam = _ambil_kamera_player()
	if cam:
		cam.position = Vector2.ZERO
		
	if pulihkan_kontrol_di_akhir:
		DialogManager.set_hint_skip(false)
		var player = get_tree().get_first_node_in_group("player")
		if player:
			if player.has_method("selesai_autopilot"):
				player.selesai_autopilot()
			if sembunyikan_hud and player.has_method("set_hud_tampil"):
				player.set_hud_tampil(true)
		GameManager.sedang_cutscene = false
		GameManager.kunci_input_sementara(0.18)
		
	if id_cutscene != "":
		GameManager.cutscene_selesai[id_cutscene] = true
		
	sedang_jalan = false
	minta_skip = false
	cutscene_berakhir.emit()

func _ambil_posisi_tujuan(step: CutsceneStep) -> Vector2:
	if step.nama_marker != "":
		var m = get_node_or_null(step.nama_marker) as Node2D
		if m == null and is_inside_tree() and get_tree().current_scene:
			m = get_tree().current_scene.find_child(step.nama_marker, true, false) as Node2D
		if m:
			return m.global_position
	return step.posisi_tujuan

func _cari_aktor(id_target: String) -> Node2D:
	if not is_inside_tree():
		return null
	if id_target == "" or id_target.to_lower() == "player" or id_target.to_lower() == "baskara":
		return get_tree().get_first_node_in_group("player") as Node2D
	if get_tree().current_scene:
		return get_tree().current_scene.find_child(id_target, true, false) as Node2D
	return null

func _ambil_kamera_player() -> Camera2D:
	if not is_inside_tree():
		return null
	var p = get_tree().get_first_node_in_group("player")
	if p and p.has_node("Camera2D"):
		return p.get_node("Camera2D") as Camera2D
	return null
