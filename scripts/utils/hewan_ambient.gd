class_name HewanAmbient
extends Sprite2D

enum TipeHewan {
	AYAM,
	DOMBA,
	KATAK,
	BEBEK_AIR,
	KUPU_KUPU,
	LEBAH
}

@export var tipe: TipeHewan = TipeHewan.AYAM
@export var varian_warna: int = 0
@export var radius_gerak: float = 20.0
@export var fase_awal: float = 0.0

var posisi_asal: Vector2 = Vector2.ZERO
var target_posisi: Vector2 = Vector2.ZERO
var waktu: float = 0.0
var sisa_state: float = 1.5
var state_hewan: int = 0 # 0=idle, 1=jalan/terbang, 2=aksi khusus (patuk/makan/lidah)

func _ready() -> void:
	posisi_asal = position
	target_posisi = posisi_asal
	waktu = fase_awal
	_atur_grid_awal()
	_pilih_state_berikutnya()

func _atur_grid_awal() -> void:
	match tipe:
		TipeHewan.AYAM:
			hframes = 8
			vframes = 16
			frame = 0
		TipeHewan.DOMBA:
			hframes = 8
			vframes = 15
			frame = 0
		TipeHewan.KATAK:
			hframes = 10
			vframes = 4
			frame = 0
		TipeHewan.BEBEK_AIR:
			hframes = 8
			vframes = 20
			frame = 56
		TipeHewan.KUPU_KUPU:
			hframes = 2
			vframes = 8
			frame = clampi(varian_warna, 0, 7) * 2
			z_index = 4
		TipeHewan.LEBAH:
			hframes = 4
			vframes = 2
			frame = 0
			z_index = 4

func _process(delta: float) -> void:
	waktu += delta
	match tipe:
		TipeHewan.KUPU_KUPU:
			_proses_kupu(delta)
		TipeHewan.LEBAH:
			_proses_lebah(delta)
		TipeHewan.KATAK:
			_proses_katak(delta)
		TipeHewan.AYAM:
			_proses_jalan_santai(delta, 18.0, 0, 2, 8, 6, 16, 8)
		TipeHewan.DOMBA:
			_proses_jalan_santai(delta, 14.0, 0, 2, 24, 8, 48, 8)
		TipeHewan.BEBEK_AIR:
			_proses_jalan_santai(delta, 11.0, 56, 2, 64, 4, 56, 2)

func _proses_kupu(_delta: float) -> void:
	var r: float = maxf(10.0, radius_gerak)
	var ox: float = sin(waktu * 1.15) * r
	var oy: float = sin(waktu * 2.3) * (r * 0.45) - 6.0
	var x_lama: float = position.x
	position = posisi_asal + Vector2(ox, oy)
	flip_h = (position.x < x_lama)
	var baris: int = clampi(varian_warna, 0, 7)
	frame = baris * 2 + (int(waktu * 10.0) % 2)

func _proses_lebah(_delta: float) -> void:
	var r: float = maxf(8.0, radius_gerak)
	var ox: float = cos(waktu * 2.1) * r
	var oy: float = sin(waktu * 3.4) * (r * 0.5) - 8.0
	var x_lama: float = position.x
	position = posisi_asal + Vector2(ox, oy)
	flip_h = (position.x < x_lama)
	frame = int(waktu * 14.0) % 4

func _proses_katak(delta: float) -> void:
	sisa_state -= delta
	if sisa_state <= 0.0:
		var r: float = fmod(absf(sin(waktu * 12.9898 + posisi_asal.x)), 1.0)
		if r < 0.52:
			state_hewan = 0
			sisa_state = 2.0 + r * 2.0
		elif r < 0.8:
			state_hewan = 1
			sisa_state = 1.4
		else:
			state_hewan = 2
			sisa_state = 1.25
			
	if state_hewan == 0:
		frame = int(waktu * 2.5) % 2
	elif state_hewan == 1:
		frame = 10 + (int(waktu * 6.0) % 8)
	else:
		frame = 20 + (int(waktu * 8.0) % 10)

func _proses_jalan_santai(
	delta: float, kec: float,
	idle_start: int, idle_len: int,
	walk_start: int, walk_len: int,
	aksi_start: int, aksi_len: int
) -> void:
	sisa_state -= delta
	if state_hewan == 1:
		var selisih: Vector2 = target_posisi - position
		var jarak: float = selisih.length()
		if jarak <= 1.5 or sisa_state <= 0.0:
			_pilih_state_berikutnya()
		else:
			var langkah: Vector2 = selisih.normalized() * kec * delta
			position += langkah
			if absf(langkah.x) > 0.01:
				if tipe == TipeHewan.DOMBA:
					flip_h = (langkah.x > 0.0)
				else:
					flip_h = (langkah.x < 0.0)
			frame = walk_start + (int(waktu * 7.5) % walk_len)
	elif state_hewan == 2:
		frame = aksi_start + (int(waktu * 6.5) % aksi_len)
		if sisa_state <= 0.0:
			_pilih_state_berikutnya()
	else:
		frame = idle_start + (int(waktu * 3.0) % idle_len)
		if sisa_state <= 0.0:
			_pilih_state_berikutnya()

func _pilih_state_berikutnya() -> void:
	var h: float = fmod(absf(sin(waktu * 7.31 + posisi_asal.x * 0.13 + posisi_asal.y * 0.07)) * 43758.5453, 1.0)
	if h < 0.42 and radius_gerak > 2.0:
		state_hewan = 1
		var sudut: float = fmod(h * 19.7, 1.0) * TAU
		var r: float = radius_gerak * (0.35 + 0.65 * fmod(h * 7.1, 1.0))
		target_posisi = posisi_asal + Vector2(cos(sudut) * r, sin(sudut) * r * 0.55)
		sisa_state = 2.2
	elif h < 0.78:
		state_hewan = 2
		sisa_state = 1.6 + fmod(h * 5.3, 1.0) * 1.4
	else:
		state_hewan = 0
		sisa_state = 1.4 + fmod(h * 3.7, 1.0) * 1.8
