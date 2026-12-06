extends CanvasLayer

@onready var bar_hp = $MarginContainer/KiriAtas/HPbar
@onready var bar_dash = $MarginContainer/KiriAtas/MarginContainer/Dashbar
@onready var koin_label = $MarginContainer/KananAtas/KoinLabel
@onready var pause_butt = $MarginContainer/KananAtas/PauseButton
@onready var potion_label = $MarginContainer/KiriBawah/LabelPotion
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
@onready var boss_bar_container = get_node_or_null("MarginContainer/BossBarContainer")
@onready var label_nama_boss = get_node_or_null("MarginContainer/BossBarContainer/LabelNamaBoss")
@onready var bar_hp_boss = get_node_or_null("MarginContainer/BossBarContainer/BossHPBar")
@onready var panel_objektif: PanelContainer = get_node_or_null("MarginContainer/KiriAtas/MarginObjektif/PanelObjektif")
@onready var label_objektif: Label = get_node_or_null("MarginContainer/KiriAtas/MarginObjektif/PanelObjektif/HBoxObjektif/LabelObjektif")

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
	
	update_hp(GameManager.hp, GameManager.max_hp)
	update_koin(GameManager.koin)
	update_potion(GameManager.potion)
	update_objektif(GameManager.objektif_aktif)
	
	slot_helm.disabled = not GameManager.armor_dimiliki["helm"]
	slot_chest.disabled = not GameManager.armor_dimiliki["chest"]
	slot_legs.disabled = not GameManager.armor_dimiliki["leg"]
	slot_boots.disabled = not GameManager.armor_dimiliki["boots"]
	
	for slot in [slot_helm, slot_chest, slot_legs, slot_boots]:
		slot.focus_mode = Control.FOCUS_NONE
		
	label_tombol_helm.visible = GameManager.armor_dimiliki["helm"]
	if label_tombol_chest:
		label_tombol_chest.visible = GameManager.armor_dimiliki["chest"]
	if label_tombol_legs:
		label_tombol_legs.visible = GameManager.armor_dimiliki["leg"]
	if label_tombol_boots:
		label_tombol_boots.visible = GameManager.armor_dimiliki["boots"]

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

func update_objektif(teks: String) -> void:
	if panel_objektif == null or label_objektif == null:
		return
	var bersih: String = teks.strip_edges()
	if bersih == "":
		panel_objektif.visible = false
	else:
		label_objektif.text = bersih
		panel_objektif.visible = true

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
