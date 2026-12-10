class_name RoundState
extends RefCounted
## Una ronda contra un rival: pozo, mano, mesa, turnos, descartes y puntaje.

const HAND_SIZE := 7
const TURNS := 4
const DISCARDS := 3
const MAX_DISCARD := 5

var pozo: Pozo
var hand: Array[Tile] = []
var chain := Chain.new()
var target: int
var score: int = 0
var money_earned: int = 0
## Dinero de la run al empezar la ronda (para amuletos que dependen del dinero).
var base_money: int = 0
var turns_left: int = TURNS
var discards_left: int = DISCARDS
var hand_size: int = HAND_SIZE
var max_tiles: int = Scoring.MAX_TILES_PER_PLAY
var levels: Dictionary = {}
var amuletos: Array[Amuleto] = []
var capo: Capo = null
var jugadas_played: Array[int] = []
var discards_used: int = 0
var collection_size: int = 0
## Multiplicador extra para la próxima jugada (Estampita de la Fe). Se consume al jugar.
var bonus_xmult: float = 1.0


func _init(collection: Array[Tile], rng: RandomNumberGenerator, p_target: int,
		p_levels: Dictionary = {}, p_amuletos: Array[Amuleto] = [], p_capo: Capo = null) -> void:
	pozo = Pozo.new(collection, rng)
	collection_size = collection.size()
	target = p_target
	levels = p_levels
	amuletos = p_amuletos
	capo = p_capo
	for am in amuletos:
		am.modify_round(self)
	if capo:
		capo.modify_round(self)
	refill_hand()
	for am in amuletos:
		am.on_round_start(self)


func refill_hand() -> void:
	hand.append_array(pozo.draw(hand_size - hand.size()))


func allowed_sides() -> Array[int]:
	if capo:
		return capo.allowed_sides()
	return [Chain.Side.LEFT, Chain.Side.RIGHT]


## Calcula el resultado de una jugada sin aplicarla (para mostrar una vista previa).
func preview(placements: Array[Placement]) -> PlayResult:
	if turns_left <= 0:
		return PlayResult.invalid("No quedan turnos.")
	var sides := allowed_sides()
	for p in placements:
		if not hand.has(p.tile):
			return PlayResult.invalid(Lang.t("%s no está en tu mano.") % p.tile)
		if not sides.has(p.side):
			return PlayResult.invalid(Lang.t("%s: no se puede jugar de ese lado.") % capo.display_name)
	var extra := {
		"turns_left": turns_left,
		"is_last_turn": turns_left == 1,
		"money": base_money + money_earned,
		"pozo_size": pozo.size(),
		"discards_left": discards_left,
		"discards_used": discards_used,
		"turn_number": jugadas_played.size(),
		"hand_left": hand.size() - placements.size(),
		"collection_size": collection_size,
		"amuleto_count": amuletos.filter(func(a): return not a.hidden).size(),
		"distinct_jugadas": _distinct_jugadas(),
		"bonus_xmult": bonus_xmult,
		"max_tiles": max_tiles,
	}
	var result := Scoring.evaluate(chain, placements, levels, amuletos, extra, max_tiles, capo)
	if result.valid and capo:
		var err := capo.validate(placements, result.jugada, self)
		if err != "":
			return PlayResult.invalid(err)
	return result


func play(placements: Array[Placement]) -> PlayResult:
	var result := preview(placements)
	if not result.valid:
		return result
	chain = result.chain_after
	for p in placements:
		hand.erase(p.tile)
	score += result.total
	money_earned += result.money
	turns_left -= 1
	jugadas_played.append(result.jugada)
	bonus_xmult = 1.0
	for am in amuletos:
		am.on_played(result, result.ctx)
	if capo:
		capo.on_played(result, self)
	refill_hand()
	return result


## Devuelve fichas al fondo del pozo y roba la misma cantidad. No consume turno.
func discard(tiles: Array[Tile]) -> bool:
	if discards_left <= 0 or tiles.is_empty() or tiles.size() > MAX_DISCARD:
		return false
	for t in tiles:
		if not hand.has(t):
			return false
	for t in tiles:
		hand.erase(t)
	pozo.put_bottom(tiles)
	discards_left -= 1
	discards_used += 1
	for am in amuletos:
		am.on_discard(tiles, self)
	refill_hand()
	return true


func _distinct_jugadas() -> int:
	var seen := {}
	for j in jugadas_played:
		seen[j] = true
	return seen.size()


## Hay al menos una jugada que el Capo permite (si no, el jugador puede pasar el turno).
func has_valid_play() -> bool:
	for m in legal_moves():
		var typed: Array[Placement] = []
		typed.assign(m)
		if preview(typed).valid:
			return true
	return false


func pass_turn() -> void:
	if turns_left > 0:
		turns_left -= 1


func legal_moves() -> Array:
	return Moves.enumerate(chain, hand, max_tiles, allowed_sides())


func can_play_tile(t: Tile) -> bool:
	for side in allowed_sides():
		if chain.can_place(t, side):
			return true
	return false


func has_legal_play() -> bool:
	for t in hand:
		if can_play_tile(t):
			return true
	return false


func is_won() -> bool:
	return score >= target


func is_lost() -> bool:
	return not is_won() and turns_left <= 0
