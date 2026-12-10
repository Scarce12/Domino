extends TestCase

const R := Chain.Side.RIGHT


func _single(t: Tile) -> Array[Placement]:
	var p: Array[Placement] = [Placement.new(t, R)]
	return p


func test_moves_mesa_vacia() -> void:
	var hand: Array[Tile] = [Tile.new(1, 2), Tile.new(5, 6)]
	var moves := Moves.enumerate(Chain.new(), hand, 3)
	# [1|2] y [5|6] solas; no encajan entre sí, así que no hay secuencias de 2.
	assert_eq(moves.size(), 2)


func test_moves_secuencias() -> void:
	var c := Chain.new()
	c.place(Tile.new(0, 1), R)
	var hand: Array[Tile] = [Tile.new(1, 2), Tile.new(2, 3)]
	var moves := Moves.enumerate(c, hand, 3)
	assert_eq(moves.size(), 2)


func test_moves_todas_validas() -> void:
	var rs := RoundState.new(Pozo.standard_set(), RunRng.new("m").stream("pozo"), 100)
	rs.play(_single(rs.hand[0]))
	for m in rs.legal_moves():
		var typed: Array[Placement] = []
		typed.assign(m)
		assert_true(rs.preview(typed).valid)


func test_objetivos_por_rival() -> void:
	var run := RunState.new("r")
	assert_eq(run.current_target(), RunState.BASE_TARGETS[0])
	run.rival = 2
	assert_eq(run.current_target(), int(round(RunState.BASE_TARGETS[0] * 1.75)))


func test_cada_mesa_tiene_capo() -> void:
	var run := RunState.new("r")
	assert_eq(run.capo_ids.size(), RunState.MESAS)
	run.rival = RunState.CAPO_INDEX
	assert_true(run.start_round().capo != null)
	run.rival = 0
	assert_true(run.start_round().capo == null)


func test_cobro_y_avance() -> void:
	var run := RunState.new("r")
	run.money = 10
	var rs := run.start_round()
	rs.turns_left = 2
	var lines := run.cash_out()
	# 3 (rival) + 2 (turnos) + 2 (interés por $10)
	assert_eq(run.money, 17)
	assert_eq(lines.size(), 3)
	assert_eq(run.rival, 1)
	assert_eq(run.mesa, 1)


func test_victoria_al_final() -> void:
	var run := RunState.new("r")
	run.mesa = RunState.MESAS
	run.rival = 2
	run.start_round()
	run.cash_out()
	assert_true(run.is_over)
	assert_true(run.is_victory)


func test_interes_maximo() -> void:
	var run := RunState.new("r")
	run.money = 100
	run.start_round().turns_left = 0
	run.cash_out()
	assert_eq(run.money, 100 + 3 + RunState.INTEREST_MAX)


func test_interes_compuesto() -> void:
	var run := RunState.new("r")
	run.money = 100
	run.amuletos.append(Catalog.create_amuleto("interes_compuesto"))
	run.start_round().turns_left = 0
	run.cash_out()
	assert_eq(run.money, 100 + 3 + RunState.INTEREST_MAX + 5)


func test_tienda_ofertas() -> void:
	var run := RunState.new("t")
	var shop := Shop.new(run)
	assert_eq(shop.offers.size(), Shop.AMULETO_SLOTS + Shop.CONSUMABLE_SLOTS + Shop.SOBRE_SLOTS)
	assert_eq(shop.offers.back()["kind"], "sobre")


func test_tienda_comprar_amuleto() -> void:
	var run := RunState.new("t")
	run.money = 50
	var shop := Shop.new(run)
	var price: int = shop.offers[0]["price"]
	shop.buy(0)
	assert_eq(run.amuletos.size(), 1)
	assert_eq(run.money, 50 - price)
	assert_eq(shop.why_not(0), "Ya lo compraste.")


func test_tienda_sin_plata() -> void:
	var run := RunState.new("t")
	run.money = 0
	var shop := Shop.new(run)
	shop.buy(0)
	assert_eq(run.amuletos.size(), 0)
	assert_false(shop.reroll())


func test_tienda_no_ofrece_repetidos() -> void:
	var run := RunState.new("t")
	for id in Catalog.amuleto_ids():
		if id != "mate_cocido":
			run.amuletos.append(Catalog.create_amuleto(id))
	var shop := Shop.new(run)
	assert_eq(shop.offers[0]["amuleto"].id, "mate_cocido")
	assert_true(shop.offers[1]["kind"] != "amuleto")


func test_barajar_conserva_sobre() -> void:
	var run := RunState.new("t")
	run.money = 50
	var shop := Shop.new(run)
	var sobre: Dictionary = shop.offers.back()
	shop.reroll()
	assert_true(shop.offers.back() == sobre)


func test_vender() -> void:
	var run := RunState.new("t")
	run.money = 20
	run.amuletos.append(Catalog.create_amuleto("abuela_rosa"))  # precio 6 - vende a 3
	var shop := Shop.new(run)
	shop.sell(0)
	assert_eq(run.money, 23)
	assert_true(shop.reroll())
	assert_eq(run.money, 18)
	assert_eq(shop.reroll_cost, Shop.REROLL_BASE + 1)


func test_sobres() -> void:
	var run := RunState.new("t")
	var shop := Shop.new(run)
	for sobre in Shop.SOBRES:
		var choices := shop.open_sobre(sobre)
		assert_eq(choices.size(), 3, sobre)
	var tiles := shop.open_sobre("fichas")
	var before := run.collection.size()
	shop.take_choice(tiles[0])
	assert_eq(run.collection.size(), before + 1)
	var tizas := shop.open_sobre("tizas")
	shop.take_choice(tizas[0])
	assert_eq(run.levels[tizas[0]["jugada"]], 2)


func test_catalogo_ids_coinciden() -> void:
	assert_eq(Catalog.amuleto_ids().size(), 110)
	assert_eq(Catalog.capo_ids().size(), 28)
	assert_eq(Estampitas.DEFS.size(), 32)
	for id in Catalog.amuleto_ids():
		var am := Catalog.create_amuleto(id)
		assert_eq(am.id, id)
		assert_true(am.display_name != "" and am.description != "", id)
	for id in Catalog.capo_ids():
		var c := Catalog.create_capo(id)
		assert_eq(c.id, id)
		assert_true(c.description != "", id)


func test_amuletos_simples() -> void:
	var cases := [
		["mate_cocido", Tile.new(1, 2), 43],      # (13 + 30) x 1
		["cinco_de_oro", Tile.new(5, 2), 68],     # 17 x (1 + 3)
		["la_blanca", Tile.new(0, 3), 28],        # (10 + 3 + 15) x 1
		["plata_dulce", Tile.new(4, 4), 114],     # (30 + 8) x 3: el dinero no cambia el puntaje
		["vino_tinto", Tile.new(1, 2), 65],       # 13 x 5
		["domino_de_oro", Tile.new(1, 2), 39],    # 13 x 3
		["eco", Tile.new(1, 2), 16],              # (10 + 3 + 3) x 1
	]
	for c in cases:
		var am: Array[Amuleto] = [Catalog.create_amuleto(c[0])]
		var r := Scoring.evaluate(Chain.new(), _single(c[1]), {}, am)
		assert_eq(r.total, c[2], c[0])


func test_ultima_copa_y_billetera() -> void:
	var copa: Array[Amuleto] = [Catalog.create_amuleto("la_ultima_copa")]
	var r := Scoring.evaluate(Chain.new(), _single(Tile.new(1, 2)), {}, copa, {"is_last_turn": true})
	assert_eq(r.total, 26)
	var bill: Array[Amuleto] = [Catalog.create_amuleto("billetera_flaca")]
	r = Scoring.evaluate(Chain.new(), _single(Tile.new(1, 2)), {}, bill, {"money": 9})
	assert_eq(r.total, 39)  # 13 x (1 + 2)


func test_pasos_marcan_ficha() -> void:
	var r := Scoring.evaluate(Chain.new(), _single(Tile.new(1, 2)))
	assert_eq(r.steps[0]["tile"], -1)
	assert_eq(r.steps[2]["tile"], 0)


func test_contrabandista_descuenta() -> void:
	var run := RunState.new("t")
	var full := Shop.new(run).offers[0]["price"] as int
	run.amuletos.append(Catalog.create_amuleto("contrabandista"))
	var cheap := Shop.new(run).offers[0]["price"] as int
	assert_true(cheap <= full, "precio con descuento")


func test_fenix_revive_una_vez() -> void:
	var run := RunState.new("t")
	run.amuletos.append(Catalog.create_amuleto("fenix"))
	assert_true(run.try_revive())
	assert_false(run.try_revive())
	assert_eq(run.amuletos.size(), 0)


func test_pactos_dan_y_cobran() -> void:
	var run := RunState.new("p")
	run.money = 10
	var base_target := run.current_target()
	Pactos.sign("oro", run)
	assert_eq(run.money, 22)
	assert_eq(run.current_target(), int(round(base_target * 1.1)))
	Pactos.sign("hueco", run)
	assert_eq(run.max_amuletos(), RunState.MAX_AMULETOS + 1)
	Pactos.sign("sangre", run)
	var rs := run.start_round()
	assert_eq(rs.turns_left, RoundState.TURNS - 1)
	var ofertas := Pactos.offer(run, 2)
	assert_eq(ofertas.size(), 2)
	assert_false(ofertas.has("oro"))


func test_pacto_tijera_no_deja_menos_de_12() -> void:
	var run := RunState.new("p")
	for i in 5:
		Pactos.sign("tijera", run)
	assert_true(run.collection.size() >= 12)


func test_juegos_iniciales() -> void:
	assert_eq(RunState.create("j", "pesado").collection.size(), 21)
	assert_eq(RunState.create("j", "nueve").collection.size(), 55)
	var dorado := RunState.create("j", "dorado")
	assert_eq(dorado.money, 0)
	assert_eq(dorado.collection.filter(func(t): return t.enhancement == Tile.Enhancement.GOLD).size(), 4)
	var santero := RunState.create("j", "santero")
	assert_eq(santero.consumables.size(), 2)
	assert_eq(santero.max_consumables(), RunState.MAX_CONSUMABLES + 1)
	var bar := RunState.create("j", "bar")
	assert_eq(bar.start_round().discards_left, RoundState.DISCARDS + 1)


func test_apuestas_se_acumulan() -> void:
	var a1 := RunState.create("a", "clasico", 1)
	var a4 := RunState.create("a", "clasico", 4)
	assert_eq(a4.current_target(), int(round(a1.current_target() * 1.2)))
	assert_eq(a4.start_round().discards_left, RoundState.DISCARDS - 1)
	var a2 := RunState.create("a", "clasico", 2)
	a2.start_round()
	assert_eq(a2.cash_out()[0]["amount"], 0)


func test_guardado_conserva_pactos_y_juego() -> void:
	var run := RunState.create("g", "dorado", 3)
	Pactos.sign("reloj", run)
	var copy := RunState.from_dict(run.to_dict())
	assert_eq(copy.juego, "dorado")
	assert_eq(copy.apuesta, 3)
	assert_eq(copy.pactos.size(), 1)
	assert_eq(copy.current_target(), run.current_target())


## Revisión de las cuentas: con amuletos al azar, cada paso del desglose acumula bien,
## el total es Fichas x Mult y el puntaje de la ronda sube exactamente eso.
func test_cuentas_del_puntaje_son_consistentes() -> void:
	var ids := Catalog.amuleto_ids()
	for k in 40:
		var run := RunState.create("CUENTA%d" % k)
		var rng := RandomNumberGenerator.new()
		rng.seed = k
		for i in 5:
			run.amuletos.append(Catalog.create_amuleto(ids[rng.randi() % ids.size()]))
		var rs := run.start_round()
		for turn in 4:
			var moves := rs.legal_moves()
			if moves.is_empty() or rs.is_won() or rs.is_lost():
				break
			var m: Array = moves[rng.randi() % moves.size()]
			var typed: Array[Placement] = []
			typed.assign(m)
			var before := rs.score
			var result := run.play(typed)
			if not result.valid:
				continue
			var chips := 0.0
			var mult := 0.0
			for st in result.steps:
				match st["kind"]:
					"chips": chips += float(st["amount"])
					"mult": mult += float(st["amount"])
					"xmult": mult *= float(st["amount"])
				if st["kind"] in ["chips", "mult", "xmult"]:
					assert_true(is_equal_approx(chips, float(st["chips"])) and is_equal_approx(mult, float(st["mult"])),
							"paso %s acumula mal (%s)" % [st["source"], run.seed_text])
			assert_true(is_equal_approx(chips, result.chips) and is_equal_approx(mult, result.mult),
					"el desglose no llega al resultado final")
			assert_eq(result.total, int(floor(result.chips * result.mult)))
			assert_eq(rs.score - before, result.total)


func test_modo_infinito() -> void:
	var run := RunState.create("INFINITO")
	run.mesa = RunState.MESAS
	var t8 := RunState.base_target(8)
	run.continue_endless()
	assert_eq(run.mesa, 9)
	assert_true(run.endless and not run.is_over)
	assert_true(RunState.base_target(9) > t8 and RunState.base_target(10) > RunState.base_target(9))
	assert_true(run.mesa_capo() != null, "el infinito sortea Capo")
	run.rival = RunState.CAPO_INDEX
	run._advance()
	assert_eq(run.mesa, 10)
	assert_true(not run.is_over, "en el infinito no se gana al pasar la mesa 8")
	var back := RunState.from_dict(run.to_dict())
	assert_true(back.endless)
	assert_eq(back.mesa, 10)


func test_logros_desbloquean_amuletos() -> void:
	var ids := Catalog.amuleto_ids()
	var locked := Logros.locked_amuletos([])
	assert_eq(locked.size(), 31)
	for am in locked:
		assert_true(ids.has(am), "amuleto bloqueado inexistente: %s" % am)
		assert_true(Logros.lock_of(am) != "")
	assert_eq(Logros.locked_amuletos(Logros.DEFS.keys()).size(), 0)
	assert_true(Logros.DEFS.size() >= 50)
	# la tienda nunca ofrece un amuleto bloqueado
	Catalog.locked = locked
	var run := RunState.create("BLOQUEOS")
	var shop := Shop.new(run)
	for i in 60:
		var am := shop.random_amuleto(run.rng.stream("test"))
		assert_true(am != null and not locked.has(am.id))
	Catalog.locked = []
