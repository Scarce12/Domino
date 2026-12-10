extends TestCase


func test_doble_seis_tiene_28_fichas() -> void:
	assert_eq(Pozo.standard_set(6).size(), 28)


func test_doble_nueve_tiene_55_fichas() -> void:
	assert_eq(Pozo.standard_set(9).size(), 55)


func test_ficha_basica() -> void:
	var t := Tile.new(2, 5)
	assert_eq(t.pips(), 7)
	assert_false(t.is_double())
	assert_eq(t.other(2), 5)
	assert_eq(t.other(5), 2)
	assert_true(Tile.new(4, 4).is_double())


func test_misma_semilla_mismo_orden() -> void:
	var p1 := Pozo.new(Pozo.standard_set(), RunRng.new("abc").stream("pozo"))
	var p2 := Pozo.new(Pozo.standard_set(), RunRng.new("abc").stream("pozo"))
	assert_eq(str(p1.draw(10)), str(p2.draw(10)))


func test_flujos_independientes() -> void:
	var rng := RunRng.new("abc")
	var a := Pozo.new(Pozo.standard_set(), rng.stream("pozo"))
	rng.stream("tienda").randi()  # usar otro flujo no altera el pozo
	var b := Pozo.new(Pozo.standard_set(), RunRng.new("abc").stream("pozo"))
	assert_eq(str(a.draw(10)), str(b.draw(10)))


func test_pozo_put_bottom() -> void:
	var pozo := Pozo.new(Pozo.standard_set(), RunRng.new("x").stream("pozo"))
	var drawn := pozo.draw(3)
	assert_eq(pozo.size(), 25)
	pozo.put_bottom(drawn)
	assert_eq(pozo.size(), 28)
	assert_true(pozo.tiles[0] == drawn[2] or pozo.tiles.slice(0, 3).has(drawn[0]))


func test_cadena_extremos() -> void:
	var c := Chain.new()
	c.place(Tile.new(2, 5), Chain.Side.RIGHT)
	assert_eq(c.left_end, 2)
	assert_eq(c.right_end, 5)
	assert_eq(c.place(Tile.new(5, 3), Chain.Side.RIGHT), [5, 3] as Array[int])
	assert_eq(c.right_end, 3)
	c.place(Tile.new(6, 2), Chain.Side.LEFT)
	assert_eq(c.left_end, 6)
	assert_eq(c.size(), 3)
	assert_eq(str(c.tiles), "[[6|2], [2|5], [5|3]]")


func test_cadena_ilegal() -> void:
	var c := Chain.new()
	c.place(Tile.new(1, 1), Chain.Side.RIGHT)
	assert_true(c.place(Tile.new(2, 3), Chain.Side.RIGHT).is_empty())
	assert_eq(c.size(), 1)


func test_clone_no_comparte_estado() -> void:
	var c := Chain.new()
	c.place(Tile.new(1, 2), Chain.Side.RIGHT)
	var copy := c.clone()
	copy.place(Tile.new(2, 4), Chain.Side.RIGHT)
	assert_eq(c.size(), 1)
	assert_eq(c.right_end, 2)


func test_traducciones() -> void:
	TranslationServer.set_locale("en")
	assert_eq(Lang.t("Nueva partida"), "New run")
	assert_eq(Lang.t("Venciste a %s") % "X", "Beat X")
	TranslationServer.set_locale("pt_BR")
	assert_eq(Lang.t("Cerrar"), "Fechar")
	TranslationServer.set_locale("es")
	assert_eq(Lang.t("Cerrar"), "Cerrar")
