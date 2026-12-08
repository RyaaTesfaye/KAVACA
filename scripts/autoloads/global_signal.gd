extends Node


signal hp_berubah(hp_sekarang: int, hp_maks: int)
signal koin_berubah(jumlah: int)
signal potion_berubah(jumlah: int)
signal armor_dibuka(nama_armor: String)
signal stamina_berubah(stamina_sekarang: float, stamina_maks: float)

signal player_mati
signal boss_muncul(nama_boss: String, hp_sekarang: int, hp_maks: int)
signal boss_hp_berubah(hp_sekarang: int, hp_maks: int)
signal boss_dikalahkan
signal demo_selesai
signal skill_cooldown_berubah(nama_armor: String, sisa_waktu: float, total_waktu: float)
signal status_skill_aktif(nama_armor: String, sedang_aktif: bool)
signal pakai_skill_armor(nama_armor: String)
signal kamera_guncang(kekuatan: float, durasi: float)
signal tampilkan_pesan(teks: String)
signal objektif_berubah(teks: String)
signal status_objektif_sementara(teks: String, durasi: float)
signal toggle_pause
signal stat_player_berubah
signal player_berhasil_dash
signal player_berhasil_potion
