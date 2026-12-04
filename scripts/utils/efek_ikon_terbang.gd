class_name EfekIkonTerbang
extends Node2D

static func lempar_ikon(
	induk: Node,
	tex: Texture2D,
	region: Rect2,
	asal: Vector2,
	tujuan: Vector2,
	durasi: float = 0.55,
	tinggi_lengkungan: float = 28.0,
	putar_derajat: float = 0.0,
	warna_aura: Color = Color(0.0, 0.0, 0.0, 0.0),
	tetap_tinggal: bool = false,
	skala_ikon: float = 1.0
) -> Node2D:
	if induk == null or tex == null:
		return null
		
	var wadah = Node2D.new()
	wadah.z_index = 25
	wadah.global_position = asal
	induk.add_child(wadah)
	
	if warna_aura.a > 0.01:
		var aura = Polygon2D.new()
		aura.color = warna_aura
		aura.polygon = PackedVector2Array([
			Vector2(0, -10), Vector2(10, 0), Vector2(0, 10), Vector2(-10, 0)
		])
		wadah.add_child(aura)
		
	var sp = Sprite2D.new()
	sp.texture = tex
	sp.scale = Vector2.ONE * skala_ikon
	if region.size != Vector2.ZERO:
		sp.region_enabled = true
		sp.region_rect = region
	wadah.add_child(sp)
	
	var tw = wadah.create_tween()
	tw.tween_method(func(t: float) -> void:
		if not is_instance_valid(wadah):
			return
		var pos_sekarang: Vector2 = asal.lerp(tujuan, t)
		pos_sekarang.y -= sin(t * PI) * tinggi_lengkungan
		wadah.global_position = pos_sekarang
		if absf(putar_derajat) > 0.01:
			sp.rotation_degrees = putar_derajat * t
	, 0.0, 1.0, maxf(0.12, durasi)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	if tetap_tinggal:
		tw.tween_callback(func() -> void:
			if is_instance_valid(wadah):
				wadah.z_index = 0
				sp.rotation_degrees = 0.0
		)
	else:
		tw.tween_property(wadah, "scale", Vector2(1.35, 1.35), 0.1)
		tw.parallel().tween_property(wadah, "modulate:a", 0.0, 0.16)
		tw.tween_callback(wadah.queue_free)
		
	return wadah
