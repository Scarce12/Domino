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
	# [1|2] derecha; luego [2|3] derecha. [2|3] sola no encaja.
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
	assert_eq(run.current_target(), RunState.BASE_TARGETS[0] * 2)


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


func test_tienda_comprar_amuleto() -> void:
	var run := RunState.new("t")
	run.money = 50
	var shop := Shop.new(run)
	assert_eq(shop.offers.size(), Shop.AMULETO_SLOTS + Shop.TIZA_SLOTS)
	var price: int = shop.offers[0]["price"]
	assert_true(shop.buy(0))
	assert_eq(run.amuletos.size(), 1)
	assert_eq(run.money, 50 - price)
	assert_false(shop.buy(0), "no se compra dos veces")


func test_tienda_tiza_sube_nivel() -> void:
	var run := RunState.new("t")
	run.money = 50
	var shop := Shop.new(run)
	var idx := Shop.AMULETO_SLOTS
	var j: int = shop.offers[idx]["jugada"]
	shop.buy(idx)
	assert_eq(run.levels[j], 2)


func test_tienda_sin_plata() -> void:
	var run := RunState.new("t")
	run.money = 0
	var shop := Shop.new(run)
	assert_false(shop.buy(0))
	assert_false(shop.reroll())


func test_tienda_no_ofrece_repetidos() -> void:
	var run := RunState.new("t")
	for id in Catalog.amuleto_ids():
		if id != "mate_cocido":
			run.amuletos.append(Catalog.create_amuleto(id))
	var shop := Shop.new(run)
	assert_eq(shop.offers[0]["amuleto"].id, "mate_cocido")
	assert_eq(shop.offers.size(), 1 + Shop.TIZA_SLOTS)


func test_vender_y_rebarajar() -> void:
	var run := RunState.new("t")
	run.money = 20
	run.amuletos.append(Catalog.create_amuleto("abuela_rosa"))  # precio 6 → vende a 3
	var shop := Shop.new(run)
	shop.sell(0)
	assert_eq(run.money, 23)
	assert_true(shop.reroll())
	assert_eq(run.money, 18)
	assert_eq(shop.reroll_cost, Shop.REROLL_BASE + 1)


func test_catalogo_ids_coinciden() -> void:
	for id in Catalog.amuleto_ids():
		var am := Catalog.create_amuleto(id)
		assert_eq(am.id, id)
		assert_true(am.display_name != "" and am.description != "", id)


func test_amuletos_nuevos() -> void:
	var cases := [
		["mate_cocido", Tile.new(1, 2), 33],      # (13 + 20) × 1
		["cinco_de_oro", Tile.new(5, 2), 68],     # 17 × (1 + 3)
		["la_blanca", Tile.new(0, 3), 28],        # (10 + 3 + 15) × 1
		["plata_dulce", Tile.new(4, 4), 114],     # (30 + 8) × 3: el dinero no cambia el puntaje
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
	assert_eq(r.total, 39)  # 13 × (1 + 2)


func test_pasos_marcan_ficha() -> void:
	var r := Scoring.evaluate(Chain.new(), _single(Tile.new(1, 2)))
	assert_eq(r.steps[0]["tile"], -1)
	assert_eq(r.steps[2]["tile"], 0)
