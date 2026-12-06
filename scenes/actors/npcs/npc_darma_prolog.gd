extends NpcDasar

var tahap_latihan: int = 0

func mulai_bicara() -> void:
	var baris: Array[DialogBaris] = []
	match tahap_latihan:
		1:
			baris = [
				DialogBaris.buat("self", "Jangan ragu-ragu! Ayunkan pedangnya ke orang-orangan jerami itu tiga kali.", "Darma")
			]
		2:
			baris = [
				DialogBaris.buat("self", "Jangan kaku! Melesat menghindar dua kali di halaman depan itu, rasakan celahnya.", "Darma")
			]
		3:
			baris = [
				DialogBaris.buat("self", "Jangan sok kuat kalau luka. Langsung teguk ramuan yang tadi Ayah kasih.", "Darma")
			]
		4:
			baris = [
				DialogBaris.buat("self", "Lewat gerbang timur itu langsung tembus ke Rimba Aksa. Helm Kavaca ada di sana.", "Darma"),
				DialogBaris.buat("self", "Jangan cuma mikir menang, Ra. Pulang hidup-hidup.", "Darma")
			]
		_:
			baris = [
				DialogBaris.buat("self", "Akhirnya kamu pulang juga, Ra.", "Darma")
			]
	DialogManager.mulai_dialog(baris, self)
