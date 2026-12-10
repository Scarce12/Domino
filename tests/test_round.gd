extends TestCase


func _round(target: int = 300, seed_text: String = "test") -> RoundState:
	return RoundState.new(Pozo.standard_set(), RunRng.new(seed_text).stream("pozo"), target)


func _first_play(rs: RoundState) -> Array[Placement]:
	var p: Array[Placement] = [Placement.new(rs.hand[0], Chain.Side.RIGHT)]
	return p


func test_reparte_7() -> void:
	var rs := _round()
	assert_eq(rs.hand.size(), 7)
	assert_eq(rs.pozo.size(), 21)


func test_jugar_un_turno() -> void:
	var rs := _round()
	var r := rs.play(_first_play(rs))
	assert_true(r.valid, r.error)
	assert_eq(rs.turns_left, 3)
	assert_eq(rs.hand.size(), 7)
	assert_eq(rs.chain.size(), 1)
	assert_eq(rs.score, r.total)


func test_no_se_juega_ficha_ajena() -> void:
	var rs := _round()
	var p: Array[Placement] = [Placement.new(Tile.new(9, 9), Chain.Side.RIGHT)]
	assert_false(rs.play(p).valid)
	assert_eq(rs.turns_left, 4)


func test_descarte() -> void:
	var rs := _round()
	var out: Array[Tile] = [rs.hand[0], rs.hand[1]]
	assert_true(rs.discard(out))
	assert_eq(rs.discards_left, 2)
	assert_eq(rs.hand.size(), 7)
	assert_eq(rs.pozo.size(), 21)
	assert_eq(rs.turns_left, 4)


func test_descarte_maximo() -> void:
	var rs := _round()
	assert_false(rs.discard(rs.hand.slice(0, 6)))


func test_ganar() -> void:
	var rs := _round(1)
	rs.play(_first_play(rs))
	assert_true(rs.is_won())


func test_perder_al_quedarse_sin_turnos() -> void:
	var rs := _round(999999)
	for i in range(4):
		rs.pass_turn()
	assert_true(rs.is_lost())
	assert_false(rs.preview(_first_play(rs)).valid)


func test_misma_semilla_misma_mano() -> void:
	assert_eq(str(_round(300, "s1").hand), str(_round(300, "s1").hand))
