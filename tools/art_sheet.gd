extends SceneTree
## Hoja de muestras de todo el arte generado (para revisar y pulir).
## Uso: Godot_console.exe --path . --script res://tools/art_sheet.gd -- <salida.png>


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "user://sheet.png"
	var bg := ColorRect.new()
	bg.color = Pal.FELT_DARK
	bg.size = Vector2(640, 360)
	root.add_child(bg)
	var x := 4
	# Fichas: todas las mejoras, vertical y horizontal
	for enh in Tile.Enhancement.values():
		_add(PixelArt.tile(enh + 1, 6 - enh, enh, false), Vector2(x, 4))
		x += 26
	_add(PixelArt.tile_back(false), Vector2(x, 4))
	x += 26
	for v in range(0, 10):
		_add(PixelArt.tile(v, v, 0, false), Vector2(x, 4))
		x += 24
	var y := 54
	x = 4
	for pair in [[1, 2], [3, 4], [5, 6], [6, 6], [0, 5], [7, 8]]:
		_add(PixelArt.tile(pair[0], pair[1], 0, true), Vector2(x, y))
		x += 46
	_add(PixelArt.tile(2, 5, Tile.Enhancement.GOLD, true), Vector2(x, y))
	x += 46
	_add(PixelArt.tile(2, 5, Tile.Enhancement.GLASS, true), Vector2(x, y))
	x += 46
	_add(PixelArt.tile_back(true), Vector2(x, y))
	# Amuletos
	y = 84
	x = 4
	for id in Catalog.amuleto_ids():
		_add(PixelArt.amuleto_card(id, Catalog.amuleto_rarity(id)), Vector2(x, y))
		x += 36
		if x > 600:
			x = 4
			y += 50
	# Estampitas, tizas, sobres
	y += 50
	x = 4
	for id in Estampitas.ids():
		_add(PixelArt.estampita_card(id), Vector2(x, y))
		x += 36
	_add(PixelArt.tiza_card(3), Vector2(x, y))
	x += 36
	for s in ["sobre_fichas", "sobre_estampitas", "sobre_tizas"]:
		_add(PixelArt.icon(s), Vector2(x, y + 10))
		x += 28
	# Caras
	y += 50
	x = 4
	for id in ["parroquiano", "veterano"] + Catalog.capo_ids():
		_add(PixelArt.icon(id), Vector2(x, y))
		x += 28
	# Paneles y botones
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.SLATE))
	p.position = Vector2(330, y - 4)
	p.size = Vector2(90, 40)
	root.add_child(p)
	var colors := [Pal.CHIPS, Pal.MULT, Pal.ORANGE]
	for i in 3:
		var b := Button.new()
		b.text = ["Jugar", "Descartar", "Tienda"][i]
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, PixelArt.button_style(colors[i], st))
		b.position = Vector2(430 + i * 66, y)
		root.add_child(b)
	await process_frame
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(out)
	print("hoja: ", out)
	quit()


func _add(tex: Texture2D, pos: Vector2) -> void:
	var t := TextureRect.new()
	t.texture = tex
	t.position = pos
	root.add_child(t)
