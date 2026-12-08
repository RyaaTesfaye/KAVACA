class_name UiStyle

const WARNA_PANEL = Color(0.14, 0.11, 0.09, 0.96)
const WARNA_PANEL_GELAP = Color(0.1, 0.08, 0.07, 0.94)
const WARNA_BORDER = Color(0.84, 0.68, 0.34, 1.0)
const WARNA_BORDER_FOKUS = Color(1.0, 0.92, 0.56, 1.0)
const WARNA_BORDER_MATI = Color(0.38, 0.35, 0.32, 0.85)
const WARNA_TOMBOL = Color(0.2, 0.15, 0.11, 0.96)
const WARNA_TOMBOL_HOVER = Color(0.32, 0.24, 0.16, 1.0)
const WARNA_TOMBOL_MATI = Color(0.12, 0.11, 0.1, 0.8)
const WARNA_TEKS_UTAMA = Color(0.96, 0.94, 0.9, 1.0)
const WARNA_TEKS_EMAS = Color(0.96, 0.82, 0.42, 1.0)
const WARNA_TEKS_REDUP = Color(0.62, 0.6, 0.56, 1.0)
const WARNA_SELESAI = Color(0.42, 0.88, 0.62, 1.0)

static func buat_panel(border_width: int = 3, radius: int = 6, margin_x: int = 18, margin_y: int = 16) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = WARNA_PANEL
	sb.border_color = WARNA_BORDER
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = margin_x
	sb.content_margin_right = margin_x
	sb.content_margin_top = margin_y
	sb.content_margin_bottom = margin_y
	return sb

static func pasang_tombol(tombol: Button, tekstur_normal: Texture2D = null, tekstur_hover: Texture2D = null) -> void:
	if tombol == null:
		return
	tombol.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	if tekstur_normal != null:
		var sn = StyleBoxTexture.new()
		sn.texture = tekstur_normal
		var sh = StyleBoxTexture.new()
		sh.texture = tekstur_hover if tekstur_hover != null else tekstur_normal
		tombol.add_theme_stylebox_override("normal", sn)
		tombol.add_theme_stylebox_override("hover", sh)
		tombol.add_theme_stylebox_override("pressed", sh)
		tombol.add_theme_stylebox_override("focus", sh)
		return
		
	var normal = StyleBoxFlat.new()
	normal.bg_color = WARNA_TOMBOL
	normal.border_color = WARNA_BORDER
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 6
	normal.content_margin_bottom = 6
	
	var hover = normal.duplicate() as StyleBoxFlat
	hover.bg_color = WARNA_TOMBOL_HOVER
	hover.border_color = WARNA_BORDER_FOKUS
	
	var fokus = hover.duplicate() as StyleBoxFlat
	fokus.set_border_width_all(3)
	
	var mati = normal.duplicate() as StyleBoxFlat
	mati.bg_color = WARNA_TOMBOL_MATI
	mati.border_color = WARNA_BORDER_MATI
	
	tombol.add_theme_stylebox_override("normal", normal)
	tombol.add_theme_stylebox_override("hover", hover)
	tombol.add_theme_stylebox_override("pressed", hover)
	tombol.add_theme_stylebox_override("focus", fokus)
	tombol.add_theme_stylebox_override("disabled", mati)

static func pasang_slider_volume(slider: HSlider) -> void:
	if slider == null:
		return
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = Color(0.08, 0.06, 0.06, 0.96)
	track.border_color = Color(0.55, 0.44, 0.24, 0.9)
	track.set_border_width_all(2)
	track.set_corner_radius_all(4)
	track.content_margin_top = 6
	track.content_margin_bottom = 6

	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = WARNA_BORDER
	fill.set_corner_radius_all(3)

	var fill_hl: StyleBoxFlat = fill.duplicate() as StyleBoxFlat
	fill_hl.bg_color = WARNA_BORDER_FOKUS

	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_hl)
