# Kavaca: Baskara's Legacy

Game 2D top-down pixel art action RPG yang dikembangkan menggunakan **Godot Engine 4.4** (renderer `GL Compatibility`, GDScript 2.0) untuk proyek akhir mata kuliah **Game Intelligence dan Game Design and Development**.

Pemain mengendalikan Baskara yang menelusuri lima wilayah untuk merebut kembali empat kepingan Zirah Kavaca (Helm, Zirah Dada, Zirah Kaki, dan Sepatu Kavaca) serta Liontin Mira dari pasukan Varkas. Progresi permainan terdiri dari tiga prolog (cerita dan latihan dasar), lima babak eksplorasi (*Rimba Aksa*, *Karang Bisu*, *Undakan Sunyi*, *Tepian Angin*, dan *Tahta Retak*), serta lima pertarungan boss.

## Tim Pengembang (Kelompok 2)

Program Studi Informatika, Fakultas Ilmu Komputer, Universitas Jember

| Nama | NIM |
| :--- | :--- |
| Agung Kurniawan | 242410103070 |
| Kaysa Rafa Aditya Putra | 242410103022 |
| Adjastya Budi Adjie Syahputra | 242410103088 |
| Aditiya Rifky Arya P | 242410103046 |

## Ringkasan Sistem AI

Seluruh perilaku agen di dalam permainan dikendalikan oleh empat subsistem utama:

1. **Finite State Machine (FSM) Musuh Reguler** (`components/state_machine/`, `scenes/actors/enemies/`)
   Kerangka `StateMachine` modular berbasis komposisi node mengelola hingga 6 state (`enemy_idle`, `enemy_wander`, `enemy_move`, `enemy_attack`, `enemy_hurt`, `enemy_return`) untuk 7 varian musuh (*Slime Kecil*, *Slime Sedang*, *Slime Besar*, *Skeleton Swordman*, *Skeleton Bowman*, *Skeleton Mage*, dan *Bombschroom*). Varian jarak jauh (`bow` dan `mage`) menerapkan *tactical kiting* (mundur saat jarak <= 65% jangkauan serang dan menahan posisi saat <= 92%), sedangkan seluruh musuh memakai *leashing* kembali ke titik asal bila melampaui `jarak_maks_kejar`.
2. **FSM Boss Multi-Fase** (`scenes/actors/bosses/`)
   Kelima boss (*Aksa*, *Karang*, *Sura*, *Maruta*, dan *Varkas*) menggunakan 4 state utama (`aksa_idle`, `aksa_move`, `aksa_shoot`, `aksa_slam`) dengan sub-state serangan. Saat HP boss turun menjadi <= 50%, Fase 2 aktif: kecepatan naik 1,28x, jeda antar-serangan memendek, tembakan orb meningkat dari 3 orb (34 derajat) menjadi 5 orb (56 derajat), dan kecepatan kejar udara *slam* meningkat.
3. **Navigasi, Pathfinding, Steering, dan Separation** (`scripts/utils/nav_map.gd`, `scenes/actors/enemies/enemy_move.gd`)
   Seluruh zona eksplorasi dan arena boss melakukan *runtime baking* `NavigationRegion2D` terhadap collider statis Layer 1 (`agent_radius = 6.0 px`). Rute `NavigationAgent2D` diperbarui secara periodik melalui `TimerRute` tiap 0,2 detik, lalu digabungkan dengan *steering* dan gaya tolak *flocking separation* (`radius_pisah = 32 px`) agar gerombolan musuh tidak saling menumpuk.
4. **Rule-Based NPC dan Fauna Ambient** (`scenes/actors/npcs/`, `scripts/utils/hewan_ambient.gd`)
   - **Ki Dagang** (`npc_pedagang.gd`): memilih dialog dari 15 variasi (5 zona x 3 status perkenalan) berdasarkan memori lintas-zona persisten (`user://kavaca_merchant_mem.cfg`) dan menjalankan sistem toko bertingkat hingga Level 5.
   - **Pak Jati** (`npc_penebang.gd`): mengevaluasi status misi dan sisa musuh secara langsung (`hitung_sisa_slime()`), termasuk penyelesaian langsung jika musuh sudah dibersihkan sebelum dialog dimulai.
   - **Darma** (`npc_darma_prolog.gd`): menyesuaikan dialog panduan sesuai tahap latihan di Prolog III.
   - **Hewan Ambient** (`hewan_ambient.gd`): 6 tipe fauna dengan pergerakan harmonik dan FSM 3-state ringan.

## Kontrol Permainan

Pemetaan input sesuai konfigurasi `project.godot`:

| Aksi | Keyboard / Mouse | Gamepad (X-Input) |
| :--- | :--- | :--- |
| Gerak (Atas / Bawah / Kiri / Kanan) | `W` `S` `A` `D` atau Tombol Panah | Left Stick / D-Pad |
| Serang (Kombo 3 Tahap) | Klik Kiri Mouse | Tombol X (Index 2) |
| Dash / Menghindar | `Shift` | Tombol A (Index 0) |
| Interaksi / Lanjut Dialog | `E` | Tombol Y (Index 3) |
| Minum Ramuan Penyembuh | `Q` | Tombol B (Index 1) |
| Skill Helm (`Resonance Sight`) | `1` | Right Bumper (Index 10) |
| Skill Zirah Dada (`Tameng Karang`) | `2` | Left Bumper (Index 9) |
| Skill Zirah Kaki (`Terjang Maruta`) | `3` | Right Trigger (Axis 5) |
| Skill Full Armor (`Resonansi Kavaca`) | `4` | Left Trigger (Axis 4) |
| Jeda / Tutup Toko | `Esc` | Menu |
| Panel Debug (Khusus Debug Build) | `F9` | - |

## Cara Menjalankan Proyek

1. Pasang **Godot Engine 4.4** (Standard Edition, bukan .NET).
2. Clone atau unduh repositori ini ke komputer lokal.
3. Buka Godot Project Manager, pilih **Import**, lalu arahkan ke file `project.godot` di root repositori.
4. Tunggu proses import aset selesai, lalu tekan **F5** (atau klik tombol Play) untuk menjalankan game dari `scenes/ui/menus/main_menu.tscn`.

## Struktur Folder

```text
kavaca/
├── assets/
│   ├── audio/          # 7 trek BGM (.mp3) dan 23 efek suara (.wav)
│   ├── fonts/          # Alagard dan Pixeloid Sans
│   ├── markas_varkas/  # Aset lingkungan khusus Babak Akhir
│   ├── sprites/        # Karakter, musuh, NPC, hewan, ikon, UI, VFX/Prasasti
│   └── tilesets/       # Tileset lingkungan dan dungeon
├── components/
│   ├── combat/         # Hitbox dan Hurtbox reusable
│   └── state_machine/  # Kelas dasar State, StateMachine, dan state player
├── resources/
│   ├── dialogs/        # Resource DialogBaris dan DialogData
│   ├── levels/         # KatalogLevel (katalog_level.tres) dan LevelData
│   └── ui/             # Tema UI proyek
├── scenes/
│   ├── actors/         # Player, 7 varian musuh, 5 boss, dan NPC
│   ├── levels/         # Prolog (1-3), 5 zona eksplorasi, dan arena boss
│   ├── objects/        # Altar, obor, portal, shrine, proyektil, hazard, props
│   └── ui/             # HUD, Main Menu, Prasasti Kavaca, popup toko & jeda
├── scripts/
│   ├── autoloads/      # GlobalSignal, GameManager, AudioManager, DialogManager
│   ├── controllers/    # Kontrol player dan 4 skill Zirah Kavaca
│   └── utils/          # NavMesh baker, cutscene, kamera, cuaca, panel debug
└── project.godot
```

## Atribusi Aset Eksternal

| Kategori | Path di Proyek | Sumber / Pembuat | Lisensi |
| :--- | :--- | :--- | :--- |
| Game Engine | - | Godot Engine 4.4 (https://godotengine.org) | MIT License |
| Tileset Dungeon 1 | `assets/tilesets/Pixel_Dungeon_Tileset_v1.0/` | reodesuxz (*Pixel Dungeon Top-down Tileset 16x16*, 2026) | Personal & Commercial Use Permitted |
| Tileset Dungeon 2 | `assets/tilesets/pixemith-free-dungeon-tileset/` | Arslan Eren / Pixemith (https://pixemith.com) | CC0 1.0 Universal |
| Font Alagard | `assets/fonts/alagard.ttf` | Hewett Tsoi | Free for personal & commercial use |
| Font Pixeloid Sans | `assets/fonts/PixeloidSans.ttf`, `PixeloidSans-Bold.ttf` | GGBotNet | SIL Open Font License (OFL) 1.1 |
| Aset Kustom & UI KAVACA | `assets/sprites/ui/`, `assets/sprites/vfx/`, `assets/markas_varkas/`, `assets/sprites/environment/Ruins/` | Kelompok 2 KAVACA | Aset kustom proyek |
| Pack Tileset & Sprite Umum | `assets/tilesets/Tiles/`, `Trees/`, `Outdoor decoration/`, `assets/sprites/characters/`, `enemies/`, `NPCs/`, `Animals/`, `Icons/`, `Other/`, `Weather effects/`, `environment/` | [Lengkapi sumber] | [Lengkapi sumber] |
| Audio BGM (7 Trek) | `assets/audio/bgm/` | [Lengkapi sumber] | [Lengkapi sumber] |
| Audio SFX (23 Efek) | `assets/audio/sfx/` | [Lengkapi sumber] | [Lengkapi sumber] |
