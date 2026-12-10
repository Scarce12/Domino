extends TestCase

const R := Chain.Side.RIGHT
const L := Chain.Side.LEFT


func _chain(tiles: Array) -> Chain:
	var c := Chain.new()
	for t in tiles:
		c.place(t, R)
	return c


func _plays(pairs: Array) -> Array[Placement]:
	var result: Array[Placement] = []
	for pair in pairs:
		result.append(Placement.new(pair[0], pair[1]))
	return result


func test_suelta() -> void:
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(1, 2), R]]))
	assert_eq(r.jugada, Scoring.Jugada.SUELTA)
	assert_eq(r.total, 13)  # (10 + 3) × 1


func test_doble() -> void:
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(6, 6), R]]))
	assert_eq(r.jugada, Scoring.Jugada.DOBLE)
	assert_eq(r.total, 126)  # (30 + 12) × 3


func test_pareja() -> void:
	var c := _chain([Tile.new(1, 2)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(2, 4), R], [Tile.new(1, 6), L]]))
	assert_eq(r.jugada, Scoring.Jugada.PAREJA)


func test_trio() -> void:
	var c := _chain([Tile.new(4, 1)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(1, 3), R], [Tile.new(3, 6), R], [Tile.new(6, 0), R]]))
	assert_eq(r.jugada, Scoring.Jugada.TRIO)


func test_palo() -> void:
	var c := _chain([Tile.new(2, 5)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(5, 5), R], [Tile.new(5, 1), R], [Tile.new(5, 2), L]]))
	assert_eq(r.jugada, Scoring.Jugada.PALO)


func test_escalera() -> void:
	var c := _chain([Tile.new(1, 2)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(2, 3), R], [Tile.new(3, 4), R], [Tile.new(4, 5), R]]))
	assert_eq(r.jugada, Scoring.Jugada.ESCALERA)
	assert_eq(r.total, 284)  # (50 + 5 + 7 + 9) × 4


func test_escalera_descendente() -> void:
	var c := _chain([Tile.new(1, 6)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(6, 5), R], [Tile.new(5, 4), R], [Tile.new(4, 3), R]]))
	assert_eq(r.jugada, Scoring.Jugada.ESCALERA)


func test_escalera_en_mesa_vacia() -> void:
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(1, 2), R], [Tile.new(2, 3), R], [Tile.new(3, 4), R]]))
	assert_eq(r.jugada, Scoring.Jugada.ESCALERA)


func test_doble_doble() -> void:
	var c := _chain([Tile.new(0, 4)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(4, 4), R], [Tile.new(4, 2), R], [Tile.new(2, 2), R]]))
	assert_eq(r.jugada, Scoring.Jugada.DOBLE_DOBLE)


func test_capicua() -> void:
	var c := _chain([Tile.new(3, 1)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(1, 5), R], [Tile.new(5, 3), R]]))
	assert_eq(r.jugada, Scoring.Jugada.CAPICUA)
	assert_eq(r.total, 564)  # (80 + 6 + 8) × 6


func test_capicua_real() -> void:
	var c := _chain([Tile.new(3, 1)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(1, 3), R], [Tile.new(3, 3), R]]))
	assert_eq(r.jugada, Scoring.Jugada.CAPICUA_REAL)


func test_un_doble_solo_en_mesa_vacia_no_es_capicua() -> void:
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(3, 3), R]]))
	assert_eq(r.jugada, Scoring.Jugada.DOBLE)


func test_jugada_ilegal() -> void:
	var c := _chain([Tile.new(0, 1)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(2, 3), R]]))
	assert_false(r.valid)


func test_demasiadas_fichas() -> void:
	var c := _chain([Tile.new(0, 1)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(1, 2), R], [Tile.new(2, 3), R], [Tile.new(3, 4), R], [Tile.new(4, 5), R]]))
	assert_false(r.valid)


func test_misma_ficha_dos_veces() -> void:
	var t := Tile.new(1, 1)
	var r := Scoring.evaluate(_chain([Tile.new(0, 1)]), _plays([[t, R], [t, R]]))
	assert_false(r.valid)


func test_evaluar_no_modifica_la_mesa() -> void:
	var c := _chain([Tile.new(0, 1)])
	Scoring.evaluate(c, _plays([[Tile.new(1, 2), R]]))
	assert_eq(c.size(), 1)
	assert_eq(c.right_end, 1)


func test_nivel_de_jugada() -> void:
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(1, 2), R]]), {Scoring.Jugada.SUELTA: 2})
	assert_eq(r.total, 46)  # (20 + 3) × 2


func test_mejora_cristal() -> void:
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(1, 2, Tile.Enhancement.GLASS), R]]))
	assert_eq(r.total, 19)  # 13 × 1.5 = 19.5


func test_mejora_fuego_y_dorada() -> void:
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(1, 2, Tile.Enhancement.FIRE), R]]))
	assert_eq(r.total, 65)  # 13 × 5
	var g := Scoring.evaluate(Chain.new(), _plays([[Tile.new(1, 2, Tile.Enhancement.GOLD), R]]))
	assert_eq(g.money, 3)


func test_amuleto_ficha_de_la_suerte() -> void:
	var am: Array[Amuleto] = [load("res://src/content/amuletos/ficha_de_la_suerte.gd").new()]
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(6, 6), R]]), {}, am)
	assert_eq(r.total, 294)  # 42 × (3 + 4)


func test_amuleto_abuela_rosa() -> void:
	var am: Array[Amuleto] = [load("res://src/content/amuletos/abuela_rosa.gd").new()]
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(1, 2), R]]), {}, am)
	assert_eq(r.total, 39)


func test_amuleto_el_contador() -> void:
	var am: Array[Amuleto] = [load("res://src/content/amuletos/el_contador.gd").new()]
	var c := _chain([Tile.new(0, 1), Tile.new(1, 2), Tile.new(2, 0)])
	var r := Scoring.evaluate(c, _plays([[Tile.new(0, 3), R]]), {}, am)
	assert_eq(r.total, 19)  # (10 + 3 + 6) × 1


func test_desglose_registra_pasos() -> void:
	var r := Scoring.evaluate(Chain.new(), _plays([[Tile.new(1, 2, Tile.Enhancement.FIRE), R]]))
	assert_eq(r.steps.size(), 4)  # chips base, mult base, ficha, fuego
	assert_eq(r.steps.back()["mult"], 5.0)
