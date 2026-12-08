extends NpcDasar

const DIALOG_PER_ZONA: Dictionary = {
	"hutan_aksa": {
		"pertama_kali": [
			{"pembicara": "self", "teks": "Wah, akhirnya ada pelanggan lewat sisi rimba sini! Kenalin, Mas, saya Ki Dagang, pedagang keliling."},
			{"pembicara": "self", "teks": "Kalau mau nyalain dua altar lalu masuk ke balik gerbang kabut itu, mending belanja bekal dulu. Katanya penjaga berhelm di dalam ganas bukan main."}
		],
		"sudah_kenal": [
			{"pembicara": "self", "teks": "Eh, Mas Baskara mampir lagi ke Rimba Aksa? Santai saja, stok ramuan saya selalu segar buat langganan setia."}
		],
		"sapaan_ulang": [
			{"pembicara": "self", "teks": "Mau tambah ramuan atau asah pedang lagi, Mas? Lihat-lihat saja dulu, nggak usah sungkan."}
		]
	},
	"benteng_karang": {
		"pertama_kali": [
			{"pembicara": "self", "teks": "Ho! Ada pendekar nekat masuk ke reruntuhan Benteng Karang? Saya Ki Dagang. Kebetulan nemu sudut yang masih beratap buat gelar lapak."},
			{"pembicara": "self", "teks": "Tembok benteng ini saja remuk, apalagi penjaga tengkorak di dalamnya. Siapin ramuan dulu sebelum melangkah jauh, Mas."}
		],
		"sudah_kenal": [
			{"pembicara": "self", "teks": "Lho?! Mas yang dari Rimba Aksa kemarin masih utuh?! Jujur saja, saya kirain Mas sudah jadi pajangan batu di gerbang depan!"},
			{"pembicara": "player", "teks": "Ki Dagang?! Kok bisa-bisanya Bapak sudah buka lapak di dalam benteng penuh tengkorak begini?"},
			{"pembicara": "self", "teks": "Hahaha, pelanggan nekat itu rezeki paling lancar, Mas! Sudah, cek stok ramuan dulu mumpung lorong depan lagi tenang."}
		],
		"sapaan_ulang": [
			{"pembicara": "self", "teks": "Dinding benteng boleh runtuh, tapi stok ramuan nggak boleh kosong. Mau ambil apa lagi, Mas?"}
		]
	},
	"undakan_sura": {
		"pertama_kali": [
			{"pembicara": "self", "teks": "Selamat datang di Undakan Sura, Mas! Jangan kaget lihat lapak di kaki tebing, Ki Dagang memang suka jualan dekat suara air terjun."},
			{"pembicara": "self", "teks": "Jalur ke atas sempit, terjal, dan penuh jamur meledak. Pastikan kantong ramuanmu penuh sebelum menanjak."}
		],
		"sudah_kenal": [
			{"pembicara": "player", "teks": "Bentar, Ki... perasaan tiap aku masuk tempat berbahaya, lapak Bapak selalu sudah rapi duluan. Lewat jalan mana sih sebenarnya?"},
			{"pembicara": "self", "teks": "Ehem! Jalur tikus pedagang itu rahasia dapur, Mas. Kalau dibocorin, nanti semua tukang sayur ikut gelar tikar di kaki tebing sini!"},
			{"pembicara": "self", "teks": "Sudah, nggak usah dipikirin. Tangga batu di depan makin berat, mau tambah bekal dulu nggak?"}
		],
		"sapaan_ulang": [
			{"pembicara": "self", "teks": "Udaranya dingin ya dekat air terjun begini. Perlu tambah ramuan sebelum lanjut mendaki, Mas?"}
		]
	},
	"lintasan_maruta": {
		"pertama_kali": [
			{"pembicara": "self", "teks": "Waduh, angin tebing di sini kenceng bener sampai atap tenda hampir terbang! Ki Dagang siap melayani, Mas."},
			{"pembicara": "self", "teks": "Dengar-dengar jembatan kayu di timur sana putus dihantam badai. Kalau nggak melesat cepat pakai dorongan penuh, jangan nekat nyebrang."}
		],
		"sudah_kenal": [
			{"pembicara": "self", "teks": "Akhirnya Mas sampai juga di perkemahan ini. Jujur, Mas... di sini saya nggak lagi bercanda. Anginnya makin liar dan jembatan timur itu benar-benar putus."},
			{"pembicara": "player", "teks": "Berarti setelah melewati gua di ujung sana, tinggal Markas Varkas?"},
			{"pembicara": "self", "teks": "Betul. Saya sengaja pasang lapak dekat tenda ini supaya kamu sempat tarik napas dan melengkapi bekal sebelum melesat menyeberang."}
		],
		"sapaan_ulang": [
			{"pembicara": "self", "teks": "Ingat, kencangkan pijakan sebelum melesat di jembatan timur. Masih ada yang kurang buat bekalmu, Mas?"}
		]
	},
	"markas_varkas": {
		"pertama_kali": [
			{"pembicara": "self", "teks": "Jarang ada orang bernyali melangkah sampai gerbang Markas Varkas. Saya Ki Dagang... dan ini lapak terakhir sebelum ruang tahta."},
			{"pembicara": "self", "teks": "Cek tajamnya pedangmu dan penuhi ramuanmu sebelum maju. Nggak ada ruang buat salah langkah di dalam sana."}
		],
		"sudah_kenal": [
			{"pembicara": "self", "teks": "Kamu benar-benar sampai di sini, Baskara. Dari rimba berkabut sampai markas musuh terberatmu... saya ikut bangga melihatmu berdiri sejauh ini."},
			{"pembicara": "player", "teks": "Terima kasih sudah selalu menunggu di setiap persinggahan, Ki Dagang."},
			{"pembicara": "self", "teks": "Kali ini nggak ada guyonan. Di ujung lorong itu Varkas sudah menunggu. Ambil semua bekal yang kamu butuhkan, lalu pulanglah hidup-hidup ke rumah ayahmu."}
		],
		"sapaan_ulang": [
			{"pembicara": "self", "teks": "Pastikan pedang dan ramuanmu benar-benar siap sebelum masuk ruang tahta. Saya tunggu kabar baikmu di sini, Baskara."}
		]
	}
}

@export var zone_id: String = "hutan_aksa"
@export var tekstur_lapak_custom: Texture2D
@export var dialog_sapaan: Array[DialogBaris] = []

@onready var sprite_lapak: Sprite2D = get_node_or_null("SpriteLapak")
@onready var toko_ui = $TokoUI

var sudah_pernah_sapa_di_zona: bool = false

func _siapkan_npc() -> void:
	if nama_npc == "Warga":
		nama_npc = "Ki Dagang"
	zone_id = _tentukan_zone_id()
	if tekstur_lapak_custom and sprite_lapak:
		sprite_lapak.texture = tekstur_lapak_custom

func _tentukan_zone_id() -> String:
	var kunci: String = zone_id.strip_edges().to_lower()
	if get_tree().current_scene and get_tree().current_scene.scene_file_path != "":
		var nama_scene: String = get_tree().current_scene.scene_file_path.get_file().get_basename().to_lower()
		if DIALOG_PER_ZONA.has(nama_scene):
			return nama_scene
	if DIALOG_PER_ZONA.has(kunci):
		return kunci
	return "hutan_aksa"

func _ambil_dialog_dinamis(id_aktif: String, sudah_kenal_dulu: bool) -> Array[DialogBaris]:
	var data_zona: Dictionary = DIALOG_PER_ZONA.get(id_aktif, DIALOG_PER_ZONA["hutan_aksa"])
	var kunci_cabang: String = "pertama_kali"
	if sudah_pernah_sapa_di_zona:
		kunci_cabang = "sapaan_ulang"
	elif sudah_kenal_dulu:
		kunci_cabang = "sudah_kenal"
		
	var daftar_mentah: Array = data_zona.get(kunci_cabang, [])
	var hasil: Array[DialogBaris] = []
	for item in daftar_mentah:
		var pembicara: String = str(item.get("pembicara", "self"))
		var teks: String = str(item.get("teks", ""))
		var nama_tampil: String = "Baskara" if pembicara == "player" else nama_npc
		hasil.append(DialogBaris.buat(pembicara, teks, nama_tampil))
	return hasil

func mulai_bicara() -> void:
	var id_aktif: String = _tentukan_zone_id()
	zone_id = id_aktif
	# Evaluasi memori SEBELUM mencatat kunjungan zona saat ini
	var sudah_kenal_dulu: bool = GameManager.sudah_bertemu_pedagang_sebelumnya(id_aktif)
	var baris: Array[DialogBaris] = dialog_sapaan
	if baris.is_empty():
		baris = _ambil_dialog_dinamis(id_aktif, sudah_kenal_dulu)
		
	sudah_pernah_sapa_di_zona = true
	GameManager.catat_kunjungan_pedagang(id_aktif)
	
	DialogManager.mulai_dialog(baris, self)
	await DialogManager.dialog_selesai
	if not is_inside_tree():
		return
	
	if toko_ui and toko_ui.has_method("buka_toko"):
		toko_ui.buka_toko()
