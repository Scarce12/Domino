extends SceneTree
## Hoja de íconos ampliados x3 con su id, para revisar el pixel art de cerca.
## Uso: Godot_console.exe --path . --script res://tools/icon_sheet.gd -- <salida.png> [filtro]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "user://icons.png"
	var ids: Array = []
	ids.append_array(Catalog.amuleto_ids())
	ids.append_array(Estampitas.ids())
	ids.append_array(["tiza", "sobre_fichas", "sobre_estampitas", "sobre_tizas", "parroquiano", "veterano"])
	ids.append_array(Catalog.capo_ids())
	if args.size() > 1 and args[1].is_valid_int():
		var page := int(args[1])
		ids = ids.slice(page * 55, page * 55 + 55)
	elif args.size() > 1:
		ids = ids.filter(func(i): return args[1] in i)
	var bg := ColorRect.new()
	bg.color = Color("2a2a30")
	bg.size = Vector2(1280, 720)
	root.add_child(bg)
	var font: Font = load("res://assets/fonts/monogram-extended.ttf")
	var x := 6
	var y := 6
	for id in ids:
		var t := TextureRect.new()
		t.texture = ImageTexture.create_from_image(Icons.get_icon(id))
		t.scale = Vector2(2, 2)
		t.position = Vector2(x, y)
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(t)
		var l := Label.new()
		l.text = id.substr(0, 9)
		l.add_theme_font_override("font", font)
		l.add_theme_font_size_override("font_size", 16)
		l.position = Vector2(x, y + 48)
		root.add_child(l)
		x += 58
		if x > 600:
			x = 6
			y += 64
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(out)
	print("iconos: ", out)
	quit()
