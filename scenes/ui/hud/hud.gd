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

func _ready() -> void:
	GlobalSignal.hp_berubah.connect(update_hp)
	GlobalSignal.koin_berubah.connect(update_koin)
	GlobalSignal.potion_berubah.connect(update_potion)
	GlobalSignal.armor_dibuka.connect(update_armor)
	GlobalSignal.stamina_berubah.connect(update_stamina)
	
	update_hp(GameManager.hp, GameManager.max_hp)
	update_koin(GameManager.koin)
	update_potion(GameManager.potion)
	
	slot_helm.disabled = not GameManager.armor_dimiliki["helm"]
	slot_chest.disabled = not GameManager.armor_dimiliki["chest"]
	slot_legs.disabled = not GameManager.armor_dimiliki["leg"]
	slot_boots.disabled = not GameManager.armor_dimiliki["boots"]

func update_hp(hp_sekarang: int, hp_maks: int) -> void:
	bar_hp.max_value = hp_maks
	bar_hp.value = hp_sekarang

func update_koin(jumlah: int) -> void:
	koin_label.text = str(jumlah)

func update_potion(jumlah: int) -> void:
	potion_label.text = "x" + str(jumlah)

func update_armor(nama_armor: String) -> void:
	match nama_armor:
		"helm": slot_helm.disabled = false
		"chest": slot_chest.disabled = false
		"leg": slot_legs.disabled = false
		"boots": slot_boots.disabled = false
		
func update_stamina(stamina_sekarang: float, stamina_maks: float) -> void:
	bar_dash.max_value = stamina_maks
	bar_dash.value = stamina_sekarang
