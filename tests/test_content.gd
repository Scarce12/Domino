extends TestCase
## Capos, estampitas, amuletos que crecen y guardado.

const R := Chain.Side.RIGHT
const L := Chain.Side.LEFT


func _single(t: Tile, side: int = R) -> Array[Placement]:
	var p: Array[Placement] = [Placement.new(t, side)]
	return p


func _round_with(hand: Array[Tile], capo_id: String = "", amuletos: Array[Amuleto] = []) -> RoundState:
	var capo: Capo = Catalog.create_capo(capo_id) if capo_id != "" else null
	var rs := RoundState.new(Pozo.standard_set(), RunRng.new("c").stream("pozo"), 99999, {}, amuletos, capo)
	rs.hand.clear()
	rs.hand.append_array(hand)
	return rs


func test_mudo_anula_dobles() -> void:
	var rs := _round_with([Tile.new(6, 6)], "el_mudo")
	var r := rs.preview(_single(rs.hand[0]))
	assert_eq(r.total, 90)  # (30 + 0) x 3: la ficha no suma
	assert_eq(r.steps.back()["kind"], "debuff")


func test_tuerto_solo_derecha() -> void:
	var rs := _round_with([Tile.new(1, 2), Tile.new(2, 3)], "el_tuerto")
	rs.chain.place(Tile.new(0, 2), R)
	rs.chain.place(Tile.new(2, 0), L)  # extremos 2 y 2 - nada
	assert_false(rs.preview(_single(rs.hand[0], L)).valid)
	assert_true(rs.preview(_single(rs.hand[0], R)).valid)
	for m in rs.legal_moves():
		for p in m:
			assert_eq(p.side, R)


func test_manco_y_avaro_y_tahur() -> void:
	assert_eq(_round_with([], "el_manco").max_tiles, 2)
	assert_eq(_round_with([], "el_avaro").turns_left, RoundState.TURNS - 1)
	var rs := RoundState.new(Pozo.standard_set(), RunRng.new("c").stream("pozo"), 1, {}, [],
			Catalog.create_capo("el_tahur"))
	assert_eq(rs.hand.size(), RoundState.HAND_SIZE - 2)


func test_sombra_divide_mult() -> void:
	var rs := _round_with([Tile.new(6, 6)], "la_sombra")
	assert_eq(rs.preview(_single(rs.hand[0])).total, 63)  # 42 x 1.5


func test_cobrador() -> void:
	var rs := _round_with([Tile.new(1, 2)], "el_cobrador")
	rs.play(_single(rs.hand[0]))
	assert_eq(rs.money_earned, -1)


func test_rencoroso() -> void:
	var rs := _round_with([Tile.new(1, 2), Tile.new(2, 5), Tile.new(4, 4)], "el_rencoroso")
	assert_true(rs.play(_single(rs.hand[0])).valid)  # Suelta
	rs.hand.erase(rs.hand.back())  # sin robar del pozo para controlar la mano
	var again := rs.preview(_single(rs.hand[0]))
	assert_false(again.valid, "otra Suelta no se permite")


func test_amuleto_que_crece_no_crece_en_vista_previa() -> void:
	var hormiga := Catalog.create_amuleto("hormiga")
	var ams: Array[Amuleto] = [hormiga]
	var rs := _round_with([Tile.new(1, 2), Tile.new(2, 3)], "", ams)
	rs.preview(_single(rs.hand[0]))
	assert_eq(int(hormiga.state.get("chips", 0)), 0)
	rs.play(_single(rs.hand[0]))
	assert_eq(int(hormiga.state.get("chips", 0)), 4)


func test_coleccionista_cuenta_capicuas() -> void:
	var col := Catalog.create_amuleto("coleccionista")
	var ams: Array[Amuleto] = [col]
	var rs := _round_with([Tile.new(1, 3)], "", ams)
	rs.chain.place(Tile.new(3, 1), R)
	var r := rs.play(_single(rs.hand[0]))
	assert_eq(r.jugada, Scoring.Jugada.CAPICUA)
	assert_eq(int(col.state["mult"]), 2)


func test_manos_rapidas() -> void:
	var ams: Array[Amuleto] = [Catalog.create_amuleto("manos_rapidas")]
	assert_eq(_round_with([], "", ams).max_tiles, 4)


func test_estampita_oro_es_permanente() -> void:
	var run := RunState.new("e")
	run.consumables.append("oro")
	var rs := run.start_round()
	var t := rs.hand[0]
	var targets: Array[Tile] = [t]
	assert_eq(run.use_consumable(0, targets), "")
	assert_eq(t.enhancement, Tile.Enhancement.GOLD)
	assert_true(run.collection.has(t))
	assert_eq(run.consumables.size(), 0)


func test_estampita_tijera_y_gemelo() -> void:
	var run := RunState.new("e")
	var rs := run.start_round()
	var t := rs.hand[0]
	var targets: Array[Tile] = [t]
	Estampitas.apply("gemelo", run, rs, targets)
	assert_eq(run.collection.size(), 29)
	Estampitas.apply("tijera", run, rs, targets)
	assert_eq(run.collection.size(), 28)
	assert_false(rs.hand.has(t))


func test_estampita_suma_y_espejo() -> void:
	var run := RunState.new("e")
	var t := Tile.new(2, 9)
	var targets: Array[Tile] = [t]
	Estampitas.apply("suma", run, null, targets)
	assert_eq(str(t), "[3|9]")
	Estampitas.apply("espejo", run, null, targets)
	assert_eq(str(t), "[9|9]")


func test_estampita_requiere_fichas() -> void:
	var run := RunState.new("e")
	var none: Array[Tile] = []
	assert_true(Estampitas.apply("oro", run, null, none) != "")
	run.money = 7
	assert_eq(Estampitas.apply("fortuna", run, null, none), "")
	assert_eq(run.money, 14)


func test_bandoneon_crece_al_descartar() -> void:
	var ams: Array[Amuleto] = [Catalog.create_amuleto("bandoneon")]
	var rs := _round_with([Tile.new(1, 2), Tile.new(3, 4), Tile.new(5, 5)], "", ams)
	var d: Array[Tile] = [rs.hand[1]]
	assert_true(rs.discard(d))
	assert_eq(int(ams[0].state["mult"]), 2)
	assert_eq(rs.discards_used, 1)


func test_paraguas_protege_del_mudo() -> void:
	var ams: Array[Amuleto] = [Catalog.create_amuleto("paraguas")]
	var rs := _round_with([Tile.new(6, 6)], "el_mudo", ams)
	assert_eq(rs.preview(_single(rs.hand[0])).total, 126)  # (30 + 12) x 3


func test_cura_bloquea_mejoras() -> void:
	var rs := _round_with([Tile.new(6, 6, Tile.Enhancement.STONE)], "el_cura")
	assert_eq(rs.preview(_single(rs.hand[0])).total, 126)  # sin los +30 de Piedra


func test_mozo_mitad_de_puntos() -> void:
	var rs := _round_with([Tile.new(1, 3)], "el_mozo")
	assert_eq(rs.preview(_single(rs.hand[0])).total, 12)  # (10 + 2) x 1


func test_duquesa_exige_dos() -> void:
	var rs := _round_with([Tile.new(1, 3)], "la_duquesa")
	assert_false(rs.preview(_single(rs.hand[0])).valid)


func test_estampita_fe_y_tiempo() -> void:
	var run := RunState.new("e")
	var rs := run.start_round()
	var none: Array[Tile] = []
	var turns := rs.turns_left
	assert_eq(Estampitas.apply("tiempo", run, rs, none), "")
	assert_eq(rs.turns_left, turns + 1)
	assert_true(Estampitas.apply("tiempo", run, null, none) != "")
	var t := rs.hand[0]
	var p: Array[Placement] = [Placement.new(t, R)]
	var before := rs.preview(p).total
	Estampitas.apply("fe", run, rs, none)
	assert_eq(rs.preview(p).total, before * 2)


func test_estampita_resta_trueque_doble() -> void:
	var run := RunState.new("e")
	var a := Tile.new(0, 5)
	var b := Tile.new(2, 4)
	var one: Array[Tile] = [a]
	Estampitas.apply("resta", run, null, one)
	assert_eq(str(a), "[0|4]")
	var two: Array[Tile] = [a, b]
	Estampitas.apply("trueque", run, null, two)
	assert_eq(str(a), "[2|4]")
	Estampitas.apply("doble", run, null, one)
	assert_eq(str(a), "[2|2]")


func test_guardar_y_cargar() -> void:
	var run := RunState.new("GUARDADO")
	run.mesa = 3
	run.rival = 1
	run.money = 17
	run.collection[0].enhancement = Tile.Enhancement.FIRE
	var h := Catalog.create_amuleto("hormiga")
	h.state["chips"] = 12
	run.amuletos.append(h)
	run.consumables.append("cristal")
	run.levels[Scoring.Jugada.CAPICUA] = 3
	run.rng.stream("pozo").randi()
	var json := JSON.stringify(run.to_dict())
	var loaded := RunState.from_dict(JSON.parse_string(json))
	assert_eq(loaded.mesa, 3)
	assert_eq(loaded.rival, 1)
	assert_eq(loaded.money, 17)
	assert_eq(loaded.collection[0].enhancement, Tile.Enhancement.FIRE)
	assert_eq(int(loaded.amuletos[0].state["chips"]), 12)
	assert_eq(loaded.consumables[0], "cristal")
	assert_eq(loaded.levels[Scoring.Jugada.CAPICUA], 3)
	assert_eq(loaded.capo_ids, run.capo_ids)
	# Misma mano al empezar la ronda: el RNG quedó en el mismo estado.
	assert_eq(str(loaded.start_round().hand), str(run.start_round().hand))


# ---------------------------------------------------------------- Capos que meten mano

func _capo_round(capo_id: String) -> RoundState:
	return RoundState.new(Pozo.standard_set(), RunRng.new("manos").stream("pozo"), 99999, {}, [],
			Catalog.create_capo(capo_id))


func test_carterista_roba_la_mas_alta() -> void:
	var rs := _capo_round("el_carterista")
	var stolen: Tile = rs.capo_action["tiles"][0]
	assert_true(not rs.hand.has(stolen))
	assert_eq(rs.hand.size(), RoundState.HAND_SIZE)
	assert_eq(rs.pozo.tiles[0], stolen)  # quedó en el fondo del pozo


func test_barajador_cambia_dos() -> void:
	var rs := _capo_round("el_barajador")
	assert_eq(rs.capo_action["tiles"].size(), 2)
	assert_eq(rs.hand.size(), RoundState.HAND_SIZE)
	for t in rs.capo_action["tiles"]:
		assert_true(not rs.hand.has(t))


func test_ilusionista_da_vuelta_dos() -> void:
	var rs := _capo_round("el_ilusionista")
	assert_eq(rs.face_down.size(), 2)
	# Se pueden jugar igual: al jugarlas dejan de estar boca abajo
	var t: Tile = rs.face_down[0]
	rs.play(_single(t))
	assert_true(not rs.face_down.has(t))


func test_escribano_traba_dos() -> void:
	var rs := _capo_round("el_escribano")
	assert_eq(rs.locked.size(), 2)
	var t: Tile = rs.locked[0]
	assert_true(not rs.preview(_single(t)).valid)
	assert_true(not rs.discard([t]))
	for m in rs.legal_moves():
		for p in m:
			assert_true(not rs.locked.has(p.tile))


func test_albanil_pone_ficha_en_la_mesa() -> void:
	var rs := _capo_round("el_albanil")
	assert_eq(rs.chain.size(), 1)  # abre la mesa
	var before := rs.chain.size()
	rs.capo_turn()
	assert_eq(rs.chain.size(), before + 1)


func test_barrendero_saca_una_punta() -> void:
	var rs := _round_with([], "el_barrendero")
	rs.chain.place(Tile.new(1, 2), R)
	rs.chain.place(Tile.new(2, 3), R)
	rs.chain.place(Tile.new(3, 4), R)
	rs.capo_turn()
	assert_eq(rs.chain.size(), 2)
	assert_true(rs.chain.left_end == 2 or rs.chain.right_end == 3)


func test_chain_saca_puntas() -> void:
	var c := Chain.new()
	c.place(Tile.new(1, 2), R)
	c.place(Tile.new(2, 5), R)
	c.place(Tile.new(0, 1), L)
	var t := c.remove_end(R)
	assert_eq(t.b, 5)
	assert_eq(c.right_end, 2)
	c.remove_end(L)
	assert_eq(c.left_end, 1)
	c.remove_end(L)
	assert_true(c.is_empty())


func test_todos_los_capos_tienen_frases() -> void:
	for id in Catalog.capo_ids():
		assert_true(CapoFrases.has_capo(id), id)
		for moment in ["intro", "azar", "jugada", "grande", "de_una", "habilidad", "gana", "pierde"]:
			var raw: Array = CapoFrases.lines(id, moment)
			assert_true(raw.size() > 0, "%s sin %s" % [id, moment])


func test_espanol_neutro() -> void:
	var before := TranslationServer.get_locale()
	Lang.apply("es_neutro")
	assert_eq(Lang.t("Elegí fichas"), "Elige fichas")
	assert_eq(Lang.t("Me ganaste. Pero el café lo pagás vos."), "Me ganaste. Pero el café lo pagas tú.")
	assert_true("vos" not in " ".join(CapoFrases.lines("el_cobrador", "pierde")), "frases en neutro")
	Lang.apply("es")
	assert_eq(Lang.t("Elegí fichas"), "Elegí fichas")
	TranslationServer.set_locale(before)
