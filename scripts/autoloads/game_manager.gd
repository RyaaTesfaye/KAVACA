extends Node

var max_hp: int = 100
var hp: int = 100
var koin: int = 0
var potion: int = 3
var heal_potion: int = 35

var armor_dimiliki: Dictionary = {
	"helm": false,
	"chest": false,
	"leg": false,
	"boots": false
}

func ubah_hp(jumlah: int) -> void:
	hp = clamp(hp + jumlah, 0, 100)
	GlobalSignal.hp_berubah.emit(hp, max_hp)

func tambah_koin(jumlah: int) -> void:
	koin += jumlah
	GlobalSignal.koin_berubah.emit(koin)

func buka_armor(nama_armor: String) -> void:
	if armor_dimiliki.has(nama_armor):
		armor_dimiliki[nama_armor] = true
		GlobalSignal.armor_dibuka.emit(nama_armor)
		
func pakai_potion() -> bool:
	if potion > 0 and hp < max_hp and hp > 0:
		potion -= 1
		ubah_hp(heal_potion)
		GlobalSignal.potion_berubah.emit(potion)
		return true
	return false
