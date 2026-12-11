extends SceneTree
## Cartas ampliadas x3 para revisar el pixel art de cerca: arriba el diseño nuevo, abajo el clásico.
## Uso: Godot_console.exe --path . --script res://tools/card_sheet.gd -- <salida.png>


func _initialize() -> void:
	_run.call_deferred()


func _texs() -> Array:
	return [
		PixelArt.amuleto_card("mate_cocido", 0), PixelArt.amuleto_card("hormiga", 1),
		PixelArt.amuleto_card("eco", 2), PixelArt.amuleto_card("la_banca", 3),
		PixelArt.estampita_card("fuego"), PixelArt.tiza_card(5), PixelArt.tiza_card(8),
		PixelArt.sobre_card("fichas"), PixelArt.sobre_card("estampitas"), PixelArt.pacto_card(Pactos.DEFS.keys()[0]),
	]


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://cards.png"
	var bg := ColorRect.new()
	bg.color = Pal.FELT_DARK
	bg.size = Vector2(1280, 720)
	root.size = Vector2i(640, 700)
	root.add_child(bg)
	var y := 6
	for classic in [false, true]:
		PixelArt.classic_cards = classic
		var x := 6
		for tex in _texs():
			var t := TextureRect.new()
			t.texture = tex
			t.scale = Vector2(3, 3)
			t.position = Vector2(x, y)
			root.add_child(t)
			x += 126
			if x > 600:
				x = 6
				y += 172
		y += 4
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(out)
	print("cartas: ", out)
	quit()
