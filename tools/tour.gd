extends SceneTree
## Recorrido automático por las pantallas que guarda capturas (para revisar la interfaz sin jugar a mano).
## Uso (con ventana, no headless): Godot_console.exe --path . --script res://tools/tour.gd -- <carpeta_salida>

var _out := "user://tour"
var _n := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_out = args[0]
	if args.size() > 1:
		root.get_node("Settings").language = args[1]
		root.get_node("Settings").apply()
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _shot(name: String) -> void:
	await process_frame
	await process_frame
	_n += 1
	var path := "%s/%02d_%s.png" % [_out, _n, name]
	root.get_texture().get_image().save_png(path)
	print("captura: ", path)


func _wait(s: float) -> void:
	await create_timer(s).timeout


func _run() -> void:
	var main: Control = load("res://src/game/main.tscn").instantiate()
	var profile = root.get_node("Profile")
	profile.read_only = true
	profile.tips_seen = []
	profile.tips_forced = true  # para que las capturas muestren los consejos
	root.add_child(main)
	await _wait(0.6)
	await _shot("titulo")
	main._show_new_run()
	await _wait(0.4)
	await _shot("nueva_partida")
	main._show_achievements()
	await _wait(0.4)
	await _shot("logros")
	main._show_credits()
	await _wait(0.4)
	await _shot("creditos")
	main._close_overlay()

	main._start_run("TOUR1")
	await _wait(0.3)
	var screen = main._screen
	await _shot("ronda")

	# Elegir la mejor jugada de 2+ fichas que encuentre el generador de movimientos.
	var rs: RoundState = screen.rs
	var best: Array[Placement] = []
	var best_total := -1
	for m in rs.legal_moves():
		var typed: Array[Placement] = []
		typed.assign(m)
		var r: PlayResult = rs.preview(typed)
		if typed.size() >= 2 and r.total > best_total:
			best_total = r.total
			best = typed
	screen.staged = best
	screen._refresh()
	await _shot("vista_previa")

	screen._play()
	await _wait(0.9)
	await _shot("animando")
	await _wait(3.0)
	await _shot("despues_de_jugar")

	# Elegir extremo: forzar una ficha que encaje en ambos extremos.
	var both := Tile.new(rs.chain.left_end, rs.chain.right_end)
	rs.hand[0] = both
	screen._refresh()
	for v in screen.hand_layer.get_children():
		if v.tile == both:
			screen._on_tile_clicked(v, MOUSE_BUTTON_LEFT)
	await _shot("elegir_extremo")
	screen._cancel_pending()
	screen.staged.clear()
	# Marcar dos fichas para descartar.
	screen.marked.assign([rs.hand[0], rs.hand[1]])
	screen._refresh()
	await _shot("marcadas_descarte")

	# Ganar la ronda para ver el cobro.
	screen.marked.clear()
	rs.target = rs.score
	screen._refresh()
	screen._check_end()
	await _wait(1.0)
	await _shot("cobro")

	main.run.money = 25
	main._show_shop()
	await _wait(0.4)
	await _shot("tienda")
	var shop_screen = main._screen
	shop_screen._on_buy(0)
	await _wait(0.4)
	await _shot("tienda_compra")

	var sobre_choices: Array[Dictionary] = shop_screen.shop.open_sobre("fichas")
	shop_screen._open_pack("fichas", sobre_choices)
	await _wait(1.0)
	await _shot("sobre")
	shop_screen._close_overlay()
	shop_screen._show_collection()
	await _wait(0.4)
	await _shot("coleccion")
	shop_screen._close_overlay()

	# Ronda contra un Capo, con amuletos y estampitas
	main.run.rival = RunState.CAPO_INDEX
	for id in ["domino_de_oro", "eco", "el_contador"]:
		main.run.amuletos.append(Catalog.create_amuleto(id))
	main.run.consumables.assign(["oro", "suma"])
	main._show_round()
	await _wait(0.8)
	await _shot("capo_intro")
	await _wait(3.0)
	await _shot("ronda_capo")
	var s2 = main._screen
	s2._show_plays()
	await _wait(0.3)
	await _shot("jugadas")
	main._show_options()
	await _wait(0.3)
	await _shot("opciones")
	main._close_overlay()

	main._pacto_modal()
	await _wait(0.6)
	await _shot("pacto")
	main._toast_achievement("millon")
	await _wait(0.6)
	await _shot("logro_toast")
	main._close_overlay()

	main.run.fail()
	main._show_end()
	await _wait(0.5)
	await _shot("derrota")
	quit()
