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
	assert_eq(shop.offers.size(), Shop.AMULETO_SLOTS + Shop.CONSUMABLE_SLOTS + 1)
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
	assert_eq(Catalog.amuleto_ids().size(), 30)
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
