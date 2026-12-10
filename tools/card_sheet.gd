extends SceneTree
## Cartas ampliadas x3 (una de cada tipo) para revisar el pixel art de cerca.
## Uso: Godot_console.exe --path . --script res://tools/card_sheet.gd -- <salida.png>


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://cards.png"
	var bg := ColorRect.new()
	bg.color = Pal.FELT_DARK
	bg.size = Vector2(640, 360)
	root.add_child(bg)
	var texs: Array = [
		PixelArt.amuleto_card("mate_cocido", 0), PixelArt.amuleto_card("hormiga", 1),
		PixelArt.amuleto_card("eco", 2), PixelArt.amuleto_card("la_banca", 3),
		PixelArt.estampita_card("fuego"), PixelArt.tiza_card(5), PixelArt.tiza_card(8),
		PixelArt.sobre_card("fichas"), PixelArt.sobre_card("tizas"), PixelArt.empty_card(),
	]
	var x := 4
	var y := 4
	for tex in texs:
		var t := TextureRect.new()
		t.texture = tex
		t.scale = Vector2(3, 3)
		t.position = Vector2(x, y)
		root.add_child(t)
		x += 120
		if x > 560:
			x = 4
			y += 170
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(out)
	print("cartas: ", out)
	quit()
