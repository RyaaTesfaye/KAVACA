extends CanvasLayer

var panel: PanelContainer
var btn_toggle: Button
var btn_kebal: Button
var mode_kebal: bool = false

func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.is_debug_build():
		visible = false
		return
	_bangun_ui()

func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		_toggle_panel()

func _bangun_ui() -> void:
	var root_ctrl: Control = Control.new()
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_ctrl)

	btn_toggle = Button.new()
	btn_toggle.text = "DBG"
	btn_toggle.visible = false
	btn_toggle.focus_mode = Control.FOCUS_NONE
	btn_toggle.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn_toggle.offset_left = -68
	btn_toggle.offset_top = -38
	btn_toggle.offset_right = -10
	btn_toggle.offset_bottom = -10
	btn_toggle.pressed.connect(_toggle_panel)
	root_ctrl.add_child(btn_toggle)

	panel = PanelContainer.new()
	panel.visible = false
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.offset_left = -330
	panel.offset_top = -470
	panel.offset_right = -10
	panel.offset_bottom = -44
	root_ctrl.add_child(panel)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(310, 416)
	panel.add_child(scroll)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox)

	_tambah_judul(vbox, "ARMOR & SKILL")
	var grid_armor: GridContainer = _buat_grid(vbox, 2)
	_tambah_tombol(grid_armor, "Buka Helm [1]", func(): GameManager.buka_armor("helm"))
	_tambah_tombol(grid_armor, "Buka Dada [2]", func(): GameManager.buka_armor("chest"))
	_tambah_tombol(grid_armor, "Buka Kaki [3]", func(): GameManager.buka_armor("leg"))
	_tambah_tombol(grid_armor, "Buka Full [4]", _buka_full_armor)
	_tambah_tombol(grid_armor, "Reset Armor", _reset_armor)
	_tambah_tombol(grid_armor, "Reset CD Skill", _reset_cd_skill)

	_tambah_judul(vbox, "PLAYER & ARENA")
	var grid_arena: GridContainer = _buat_grid(vbox, 2)
	_tambah_tombol(grid_arena, "HP/Potion Full", func(): GameManager.pulihkan_penuh())
	_tambah_tombol(grid_arena, "+200 Koin", func(): GameManager.tambah_koin(200))
	btn_kebal = _tambah_tombol(grid_arena, "Kebal: OFF", _toggle_kebal)
	_tambah_tombol(grid_arena, "Nyalakan Altar", _nyalakan_semua_altar)
	_tambah_tombol(grid_arena, "Bunuh Musuh/Bos", _bunuh_semua_musuh)
	_tambah_tombol(grid_arena, "Prasasti (Buka All)", _buka_prasasti_all)

	_tambah_judul(vbox, "PINDAH MAP")
	var grid_map: GridContainer = _buat_grid(vbox, 2)
	_tambah_tombol(grid_map, "Prolog 1", func(): _warp_map("res://scenes/levels/prolog/prolog_1_penyerangan.tscn", "prolog_1"))
	_tambah_tombol(grid_map, "Prolog 2", func(): _warp_map("res://scenes/levels/prolog/prolog_2_pelarian.tscn", "prolog_2"))
	_tambah_tombol(grid_map, "Prolog 3", func(): _warp_map("res://scenes/levels/prolog/prolog_3_desa_asal.tscn", "prolog_3"))
	_tambah_tombol(grid_map, "Rimba Aksa", func(): _warp_map("res://scenes/levels/zones/hutan_aksa.tscn", "babak_1"))
	_tambah_tombol(grid_map, "Karang Bisu", func(): _warp_map("res://scenes/levels/zones/benteng_karang.tscn", "babak_2"))
	_tambah_tombol(grid_map, "Undakan Sunyi", func(): _warp_map("res://scenes/levels/zones/undakan_sura.tscn", "babak_3"))
	_tambah_tombol(grid_map, "Tepian Angin", func(): _warp_map("res://scenes/levels/zones/lintasan_maruta.tscn", "babak_4"))
	_tambah_tombol(grid_map, "Tahta Retak", func(): _warp_map("res://scenes/levels/zones/markas_varkas.tscn", "babak_akhir"))

	_tambah_judul(vbox, "TES BOS LANGSUNG")
	var grid_bos: GridContainer = _buat_grid(vbox, 2)
	_tambah_tombol(grid_bos, "Bos Aksa", func(): _warp_bos("aksa"))
	_tambah_tombol(grid_bos, "Bos Karang", func(): _warp_bos("karang"))
	_tambah_tombol(grid_bos, "Bos Sura", func(): _warp_bos("sura"))
	_tambah_tombol(grid_bos, "Bos Maruta", func(): _warp_bos("maruta"))
	_tambah_tombol(grid_bos, "Bos Varkas", func(): _warp_bos("varkas"))

func _tambah_judul(induk: Control, teks: String) -> void:
	var lbl: Label = Label.new()
	lbl.text = teks
	lbl.add_theme_font_size_override("font_size", 12)
	induk.add_child(lbl)

func _buat_grid(induk: Control, kolom: int) -> GridContainer:
	var g: GridContainer = GridContainer.new()
	g.columns = kolom
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 4)
	induk.add_child(g)
	return g

func _tambah_tombol(induk: Control, teks: String, aksi: Callable) -> Button:
	var b: Button = Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, 26)
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(aksi)
	induk.add_child(b)
	return b

func _toggle_panel() -> void:
	panel.visible = not panel.visible
	btn_toggle.text = "X DBG" if panel.visible else "DBG"

func _ambil_player() -> Node:
	return get_tree().get_first_node_in_group("player")

func _buka_full_armor() -> void:
	for k in ["helm", "chest", "leg", "boots"]:
		GameManager.buka_armor(k)

func _reset_armor() -> void:
	for k in GameManager.armor_dimiliki.keys():
		GameManager.armor_dimiliki[k] = false
	GameManager.liontin_diambil = false
	var p: Node = _ambil_player()
	if p:
		if p.has_method("update_tampilan_armor"):
			p.update_tampilan_armor(false)
		if p.has_node("hud"):
			var h: Node = p.get_node("hud")
			for slot_name in ["slot_helm", "slot_chest", "slot_legs", "slot_boots"]:
				var sl = h.get(slot_name)
				if sl:
					sl.disabled = true
			for lbl_name in ["label_tombol_helm", "label_tombol_chest", "label_tombol_legs", "label_tombol_boots"]:
				var lb = h.get(lbl_name)
				if lb:
					lb.visible = false
	GlobalSignal.tampilkan_pesan.emit("[DBG] Armor direset.")

func _reset_cd_skill() -> void:
	var p: Node = _ambil_player()
	if p:
		if p.get("sisa_cd_helm") != null:
			p.sisa_cd_helm = 0.0
		GlobalSignal.skill_cooldown_berubah.emit("helm", 0.0, 1.0)
		var sa = p.get("skill_armor")
		if sa:
			sa.sisa_cd_tameng = 0.0
			sa.sisa_cd_terjang = 0.0
			sa.sisa_cd_full = 0.0
			GlobalSignal.skill_cooldown_berubah.emit("chest", 0.0, 1.0)
			GlobalSignal.skill_cooldown_berubah.emit("leg", 0.0, 1.0)
			GlobalSignal.skill_cooldown_berubah.emit("boots", 0.0, 1.0)
	GlobalSignal.tampilkan_pesan.emit("[DBG] Cooldown semua skill direset.")

func _toggle_kebal() -> void:
	mode_kebal = not mode_kebal
	btn_kebal.text = "Kebal: ON" if mode_kebal else "Kebal: OFF"
	var p: Node = _ambil_player()
	if p and p.get("kebal") != null:
		p.kebal = mode_kebal
	GlobalSignal.tampilkan_pesan.emit("[DBG] Mode Kebal: %s" % ("ON" if mode_kebal else "OFF"))

func _nyalakan_semua_altar() -> void:
	var root_scene: Node = get_tree().current_scene
	if root_scene == null:
		return
	var hitung: int = 0
	for n in _kumpulkan_semua_node(root_scene):
		if n.has_method("nyalakan_altar") and not n.get("sudah_nyala"):
			n.nyalakan_altar()
			hitung += 1
	GlobalSignal.tampilkan_pesan.emit("[DBG] %d Altar dinyalakan." % hitung)

func _kumpulkan_semua_node(induk: Node) -> Array[Node]:
	var hasil: Array[Node] = []
	for anak in induk.get_children():
		hasil.append(anak)
		hasil.append_array(_kumpulkan_semua_node(anak))
	return hasil

func _bunuh_semua_musuh() -> void:
	var hitung: int = 0
	for m in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(m) and not m.get("is_dead"):
			if m.get("sedang_melayang") != null:
				m.sedang_melayang = false
			if m.get("sedang_intro") != null:
				m.sedang_intro = false
			if m.has_method("_on_hurtbox_kena_hit"):
				m._on_hurtbox_kena_hit(9999, Vector2.ZERO)
				hitung += 1
	GlobalSignal.tampilkan_pesan.emit("[DBG] %d musuh/bos ditumbangkan." % hitung)

func _buka_prasasti_all() -> void:
	GameManager.debug_buka_semua_level = true
	GameManager.buka_menu_prasasti()

func _warp_map(scene_path: String, lvl_id: String) -> void:
	if not ResourceLoader.exists(scene_path):
		return
	GameManager.bersihkan_state_transisi()
	GameManager.level_aktif_id = lvl_id
	GameManager.sedang_replay = false
	GameManager.pulihkan_penuh()
	GameManager.pakai_posisi_checkpoint = false
	GameManager.pakai_posisi_pindah_zona = false
	get_tree().paused = false
	get_tree().change_scene_to_file(scene_path)

func _warp_bos(id_boss: String) -> void:
	GameManager.bersihkan_state_transisi()
	GameManager.boss_aktif_id = id_boss
	var cfg: Dictionary = GameManager.ambil_konfig_boss(id_boss)
	GameManager.level_aktif_id = str(cfg.get("level_id", "babak_1"))
	GameManager.sedang_replay = false
	GameManager.pulihkan_penuh()
	GameManager.pakai_posisi_checkpoint = false
	GameManager.pakai_posisi_pindah_zona = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/levels/boss_arenas/area_bos.tscn")
