extends NpcDasar

@export var daftar_baris_bicara: Array[String] = []
@export var daftar_balasan_baskara: Array[String] = []

func mulai_bicara() -> void:
	var baris: Array[DialogBaris] = []
	for i in range(daftar_baris_bicara.size()):
		var teks_npc: String = daftar_baris_bicara[i]
		if teks_npc.strip_edges() != "":
			baris.append(DialogBaris.buat("self", teks_npc, nama_npc))
		if i < daftar_balasan_baskara.size():
			var teks_baskara: String = daftar_balasan_baskara[i]
			if teks_baskara.strip_edges() != "":
				baris.append(DialogBaris.buat("player", teks_baskara, "Baskara"))
	if baris.is_empty():
		baris.append(DialogBaris.buat("self", "Semoga harimu tenang, Baskara.", nama_npc))
	DialogManager.mulai_dialog(baris, self)
