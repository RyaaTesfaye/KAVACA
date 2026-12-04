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
	slot_helm.pressed.connect(func(): GlobalSignal.pakai_skill_armor.emit("helm"))
	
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
		"chest": slot_chest.disabled = false
		"leg": slot_legs.disabled = false
		"boots": slot_boots.disabled = false

func update_stamina(stamina_sekarang: float, stamina_maks: float) -> void:
	bar_dash.max_value = stamina_maks
	bar_dash.value = stamina_sekarang

func update_cooldown_skill(nama_armor: String, sisa_waktu: float, total_waktu: float) -> void:
	if nama_armor != "helm" or overlay_cd_helm == null:
		return
	if sisa_waktu > 0.0 and total_waktu > 0.0:
		var rasio: float = clampf(sisa_waktu / total_waktu, 0.0, 1.0)
		overlay_cd_helm.visible = true
		overlay_cd_helm.anchor_top = 1.0 - rasio
		overlay_cd_helm.anchor_bottom = 1.0
		overlay_cd_helm.offset_top = 0.0
		overlay_cd_helm.offset_bottom = 0.0
		label_cd_helm.visible = true
		label_cd_helm.text = str(int(ceilf(sisa_waktu)))
	else:
		overlay_cd_helm.visible = false
		label_cd_helm.visible = false

func update_status_skill(nama_armor: String, sedang_aktif: bool) -> void:
	if nama_armor == "helm" and bingkai_aktif_helm:
		bingkai_aktif_helm.visible = sedang_aktif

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
