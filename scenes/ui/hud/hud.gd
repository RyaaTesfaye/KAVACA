extends CanvasLayer

@onready var bar_hp = $MarginContainer/KiriAtas/HPbar
@onready var bar_dash = $MarginContainer/KiriAtas/MarginContainer/Dashbar
@onready var label_tombol_dash: Label = get_node_or_null("MarginContainer/KiriAtas/MarginContainer/Dashbar/LabelTombolDash")
@onready var koin_label = $MarginContainer/KananAtas/KoinLabel
@onready var pause_butt = $MarginContainer/KananAtas/PauseButton
@onready var label_tombol_pause: Label = get_node_or_null("MarginContainer/KananAtas/PauseButton/LabelTombolPause")
@onready var potion_label = $MarginContainer/KiriBawah/LabelPotion
@onready var label_tombol_potion: Label = get_node_or_null("MarginContainer/KiriBawah/LabelTombolPotion")
@onready var slot_helm = $MarginContainer/TengahBawah/SlotHelm
@onready var slot_chest = $MarginContainer/TengahBawah/SlotChest
@onready var slot_legs = $MarginContainer/TengahBawah/SlotLegs
@onready var slot_boots = $MarginContainer/TengahBawah/SlotBoots
@onready var overlay_cd_helm: ColorRect = $MarginContainer/TengahBawah/SlotHelm/OverlayCdHelm
@onready var label_cd_helm: Label = $MarginContainer/TengahBawah/SlotHelm/LabelCdHelm
@onready var bingkai_aktif_helm: ReferenceRect = $MarginContainer/TengahBawah/SlotHelm/BingkaiAktifHelm
@onready var label_tombol_helm: Label = $MarginContainer/TengahBawah/SlotHelm/LabelTombolHelm
@onready var overlay_cd_chest: ColorRect = get_node_or_null("MarginContainer/TengahBawah/SlotChest/OverlayCdChest")
@onready var label_cd_chest: Label = get_node_or_null("MarginContainer/TengahBawah/SlotChest/LabelCdChest")
@onready var bingkai_aktif_chest: ReferenceRect = get_node_or_null("MarginContainer/TengahBawah/SlotChest/BingkaiAktifChest")
@onready var label_tombol_chest: Label = get_node_or_null("MarginContainer/TengahBawah/SlotChest/LabelTombolChest")
@onready var overlay_cd_legs: ColorRect = get_node_or_null("MarginContainer/TengahBawah/SlotLegs/OverlayCdLegs")
@onready var label_cd_legs: Label = get_node_or_null("MarginContainer/TengahBawah/SlotLegs/LabelCdLegs")
@onready var bingkai_aktif_legs: ReferenceRect = get_node_or_null("MarginContainer/TengahBawah/SlotLegs/BingkaiAktifLegs")
@onready var label_tombol_legs: Label = get_node_or_null("MarginContainer/TengahBawah/SlotLegs/LabelTombolLegs")
@onready var overlay_cd_boots: ColorRect = get_node_or_null("MarginContainer/TengahBawah/SlotBoots/OverlayCdBoots")
@onready var label_cd_boots: Label = get_node_or_null("MarginContainer/TengahBawah/SlotBoots/LabelCdBoots")
@onready var bingkai_aktif_boots: ReferenceRect = get_node_or_null("MarginContainer/TengahBawah/SlotBoots/BingkaiAktifBoots")
@onready var label_tombol_boots: Label = get_node_or_null("MarginContainer/TengahBawah/SlotBoots/LabelTombolBoots")
@onready var panel_panduan_skill4: PanelContainer = get_node_or_null("MarginContainer/TengahBawah/SlotBoots/PanelPanduanSkill4")
@onready var label_panduan_skill4: Label = get_node_or_null("MarginContainer/TengahBawah/SlotBoots/PanelPanduanSkill4/LabelPanduanSkill4")
@onready var boss_bar_container = get_node_or_null("MarginContainer/BossBarContainer")
@onready var label_nama_boss = get_node_or_null("MarginContainer/BossBarContainer/LabelNamaBoss")
@onready var bar_hp_boss = get_node_or_null("MarginContainer/BossBarContainer/BossHPBar")
@onready var panel_objektif: PanelContainer = get_node_or_null("MarginContainer/KiriAtas/MarginObjektif/PanelObjektif")
@onready var label_objektif: Label = get_node_or_null("MarginContainer/KiriAtas/MarginObjektif/PanelObjektif/HBoxObjektif/LabelObjektif")
@onready var panel_status_sementara: PanelContainer = get_node_or_null("MarginContainer/KiriAtas/MarginStatusSementara/PanelStatusSementara")
@onready var label_status_sementara: Label = get_node_or_null("MarginContainer/KiriAtas/MarginStatusSementara/PanelStatusSementara/HBoxStatus/LabelStatusSementara")

var teks_objektif_mentah: String = ""
var teks_status_mentah: String = ""
var tween_status_sementara: Tween = null
var tween_sorot_skill4: Tween = null

func _ready() -> void:
	GlobalSignal.hp_berubah.connect(update_hp)
	GlobalSignal.koin_berubah.connect(update_koin)
	GlobalSignal.potion_berubah.connect(update_potion)
	GlobalSignal.armor_dibuka.connect(update_armor)
	GlobalSignal.stamina_berubah.connect(update_stamina)
	GlobalSignal.boss_muncul.connect(tampilkan_boss_bar)
	GlobalSignal.boss_hp_berubah.connect(update_hp_boss)
	GlobalSignal.boss_dikalahkan.connect(sembunyikan_boss_bar)
	GlobalSignal.skill_cooldown_berubah.connect(update_cooldown_skill)
	GlobalSignal.status_skill_aktif.connect(update_status_skill)
	GlobalSignal.objektif_berubah.connect(update_objektif)
	GlobalSignal.status_objektif_sementara.connect(tampilkan_status_sementara)
	GameManager.perangkat_input_berubah.connect(_on_perangkat_input_berubah)
	
	update_hp(GameManager.hp, GameManager.max_hp)
	update_koin(GameManager.koin)
	update_potion(GameManager.potion)
	update_objektif(GameManager.objektif_utama)
	_perbarui_label_tombol_hud()
	sinkronkan_slot_armor()
	
	for slot in [slot_helm, slot_chest, slot_legs, slot_boots]:
		slot.focus_mode = Control.FOCUS_NONE

	slot_helm.pressed.connect(func(): GlobalSignal.pakai_skill_armor.emit("helm"))
	slot_chest.pressed.connect(func(): GlobalSignal.pakai_skill_armor.emit("chest"))
	slot_legs.pressed.connect(func(): GlobalSignal.pakai_skill_armor.emit("leg"))
	slot_boots.pressed.connect(func(): GlobalSignal.pakai_skill_armor.emit("boots"))
	
	if boss_bar_container:
		boss_bar_container.visible = false
		
	pause_butt.focus_mode = Control.FOCUS_NONE
	pause_butt.pressed.connect(_on_pause_ditekan)
	_abaikan_mouse_non_tombol($MarginContainer)

func _abaikan_mouse_non_tombol(node: Node) -> void:
	if node is Control and not (node is BaseButton):
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_abaikan_mouse_non_tombol(child)

func _on_pause_ditekan() -> void:
	GlobalSignal.toggle_pause.emit()

func set_mode_hud_combat(tampil: bool) -> void:
	var daftar_combat: Array[NodePath] = [
		NodePath("MarginContainer/KiriAtas/HPbar"),
		NodePath("MarginContainer/KiriAtas/MarginContainer"),
		NodePath("MarginContainer/KiriBawah"),
		NodePath("MarginContainer/TengahBawah"),
		NodePath("MarginContainer/KananAtas/KoinIcon"),
		NodePath("MarginContainer/KananAtas/KoinLabel"),
		NodePath("MarginContainer/KananAtas/Control")
	]
	for jalur in daftar_combat:
		var n = get_node_or_null(jalur) as CanvasItem
		if n:
			n.visible = tampil
	if not tampil and boss_bar_container:
		boss_bar_container.visible = false
	if pause_butt:
		pause_butt.visible = true

func _on_perangkat_input_berubah(_pakai_gamepad: bool) -> void:
	_perbarui_label_tombol_hud()
	_segar_teks_objektif()

func _perbarui_label_tombol_hud() -> void:
	if label_tombol_helm:
		label_tombol_helm.text = GameManager.ambil_label_tombol("skill_helm", false)
	if label_tombol_chest:
		label_tombol_chest.text = GameManager.ambil_label_tombol("skill_chest", false)
	if label_tombol_legs:
		label_tombol_legs.text = GameManager.ambil_label_tombol("skill_leg", false)
	if label_tombol_boots:
		label_tombol_boots.text = GameManager.ambil_label_tombol("skill_boots", false)
	if label_panduan_skill4:
		label_panduan_skill4.text = "Tekan %s!" % GameManager.ambil_label_tombol("skill_boots", true)
	if label_tombol_potion:
		label_tombol_potion.text = GameManager.ambil_label_tombol("pakai_potion", true)
		label_tombol_potion.visible = true
	if label_tombol_dash:
		label_tombol_dash.visible = false
	if label_tombol_pause:
		label_tombol_pause.visible = false

func sinkronkan_slot_armor() -> void:
	slot_helm.disabled = not GameManager.armor_dimiliki["helm"]
	slot_chest.disabled = not GameManager.armor_dimiliki["chest"]
	slot_legs.disabled = not GameManager.armor_dimiliki["leg"]
	slot_boots.disabled = not GameManager.armor_dimiliki["boots"]
	label_tombol_helm.visible = GameManager.armor_dimiliki["helm"]
	if label_tombol_chest:
		label_tombol_chest.visible = GameManager.armor_dimiliki["chest"]
	if label_tombol_legs:
		label_tombol_legs.visible = GameManager.armor_dimiliki["leg"]
	if label_tombol_boots:
		label_tombol_boots.visible = GameManager.armor_dimiliki["boots"]

func set_sorot_skill_4(aktif: bool) -> void:
	if tween_sorot_skill4 and tween_sorot_skill4.is_running():
		tween_sorot_skill4.kill()
		tween_sorot_skill4 = null
	if panel_panduan_skill4:
		panel_panduan_skill4.visible = aktif
		panel_panduan_skill4.modulate = Color.WHITE
	if bingkai_aktif_boots:
		bingkai_aktif_boots.visible = aktif
	if aktif:
		_perbarui_label_tombol_hud()
		if panel_panduan_skill4:
			tween_sorot_skill4 = create_tween().set_loops()
			tween_sorot_skill4.tween_property(panel_panduan_skill4, "modulate", Color(1.0, 1.0, 0.72, 1.0), 0.32)
			tween_sorot_skill4.tween_property(panel_panduan_skill4, "modulate", Color(0.75, 0.75, 0.75, 0.85), 0.32)

func _segar_teks_objektif() -> void:
	if panel_objektif != null and label_objektif != null:
		if teks_objektif_mentah == "":
			panel_objektif.visible = false
		else:
			label_objektif.text = GameManager.format_teks_tombol(teks_objektif_mentah)
			panel_objektif.visible = true
	if panel_status_sementara != null and label_status_sementara != null and panel_status_sementara.visible:
		label_status_sementara.text = GameManager.format_teks_tombol(teks_status_mentah)

func update_objektif(teks: String) -> void:
	teks_objektif_mentah = teks.strip_edges()
	_segar_teks_objektif()

func tampilkan_status_sementara(teks: String, durasi: float = 2.6) -> void:
	if panel_status_sementara == null or label_status_sementara == null:
		return
	var bersih: String = teks.strip_edges()
	if bersih == "":
		return
	teks_status_mentah = bersih
	label_status_sementara.text = GameManager.format_teks_tombol(teks_status_mentah)
	if tween_status_sementara and tween_status_sementara.is_running():
		tween_status_sementara.kill()
	panel_status_sementara.modulate.a = 0.0
	panel_status_sementara.visible = true
	tween_status_sementara = create_tween()
	tween_status_sementara.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_status_sementara.tween_property(panel_status_sementara, "modulate:a", 1.0, 0.18)
	tween_status_sementara.tween_interval(maxf(1.2, durasi))
	tween_status_sementara.tween_property(panel_status_sementara, "modulate:a", 0.0, 0.35)
	tween_status_sementara.tween_callback(func(): panel_status_sementara.visible = false)

func update_hp(hp_sekarang: int, hp_maks: int) -> void:
	bar_hp.max_value = hp_maks
	bar_hp.value = hp_sekarang

func update_koin(jumlah: int) -> void:
	koin_label.text = str(jumlah)

func update_potion(jumlah: int) -> void:
	potion_label.text = "x" + str(jumlah)

func update_armor(nama_armor: String) -> void:
	match nama_armor:
		"helm":
			slot_helm.disabled = false
			label_tombol_helm.visible = true
		"chest":
			slot_chest.disabled = false
			if label_tombol_chest:
				label_tombol_chest.visible = true
		"leg":
			slot_legs.disabled = false
			if label_tombol_legs:
				label_tombol_legs.visible = true
		"boots":
			slot_boots.disabled = false
			if label_tombol_boots:
				label_tombol_boots.visible = true

func update_stamina(stamina_sekarang: float, stamina_maks: float) -> void:
	bar_dash.max_value = stamina_maks
	bar_dash.value = stamina_sekarang

func _ambil_ui_skill(nama_armor: String) -> Dictionary:
	match nama_armor:
		"helm":
			return {"overlay": overlay_cd_helm, "label": label_cd_helm, "bingkai": bingkai_aktif_helm}
		"chest":
			return {"overlay": overlay_cd_chest, "label": label_cd_chest, "bingkai": bingkai_aktif_chest}
		"leg":
			return {"overlay": overlay_cd_legs, "label": label_cd_legs, "bingkai": bingkai_aktif_legs}
		"boots":
			return {"overlay": overlay_cd_boots, "label": label_cd_boots, "bingkai": bingkai_aktif_boots}
	return {}

func update_cooldown_skill(nama_armor: String, sisa_waktu: float, total_waktu: float) -> void:
	var ui: Dictionary = _ambil_ui_skill(nama_armor)
	var overlay: ColorRect = ui.get("overlay", null) as ColorRect
	var lbl: Label = ui.get("label", null) as Label
	if overlay == null or lbl == null:
		return
	if sisa_waktu > 0.0 and total_waktu > 0.0:
		var rasio: float = clampf(sisa_waktu / total_waktu, 0.0, 1.0)
		overlay.visible = true
		overlay.anchor_top = 1.0 - rasio
		overlay.anchor_bottom = 1.0
		overlay.offset_top = 0.0
		overlay.offset_bottom = 0.0
		lbl.visible = true
		lbl.text = str(int(ceilf(sisa_waktu)))
	else:
		overlay.visible = false
		lbl.visible = false

func update_status_skill(nama_armor: String, sedang_aktif: bool) -> void:
	var ui: Dictionary = _ambil_ui_skill(nama_armor)
	var bingkai: ReferenceRect = ui.get("bingkai", null) as ReferenceRect
	if bingkai:
		bingkai.visible = sedang_aktif

func tampilkan_boss_bar(nama_boss: String, hp_sekarang: int, hp_maks: int) -> void:
	if boss_bar_container == null:
		return
	if label_nama_boss:
		label_nama_boss.text = nama_boss
	if bar_hp_boss:
		bar_hp_boss.max_value = hp_maks
		bar_hp_boss.value = hp_sekarang
	boss_bar_container.visible = true

func update_hp_boss(hp_sekarang: int, hp_maks: int) -> void:
	if bar_hp_boss == null:
		return
	bar_hp_boss.max_value = hp_maks
	bar_hp_boss.value = hp_sekarang
	if hp_sekarang <= 0 and boss_bar_container:
		boss_bar_container.visible = false

func sembunyikan_boss_bar() -> void:
	if boss_bar_container:
		boss_bar_container.visible = false
