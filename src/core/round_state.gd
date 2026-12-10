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
var levels: Dictionary = {}
var amuletos: Array[Amuleto] = []


func _init(collection: Array[Tile], rng: RandomNumberGenerator, p_target: int,
		p_levels: Dictionary = {}, p_amuletos: Array[Amuleto] = []) -> void:
	pozo = Pozo.new(collection, rng)
	target = p_target
	levels = p_levels
	amuletos = p_amuletos
	refill_hand()


func refill_hand() -> void:
	hand.append_array(pozo.draw(HAND_SIZE - hand.size()))


## Calcula el resultado de una jugada sin aplicarla (para mostrar una vista previa).
func preview(placements: Array[Placement]) -> PlayResult:
	if turns_left <= 0:
		return PlayResult.invalid("No quedan turnos.")
	for p in placements:
		if not hand.has(p.tile):
			return PlayResult.invalid("%s no está en tu mano." % p.tile)
	var extra := {
		"turns_left": turns_left,
		"is_last_turn": turns_left == 1,
		"money": base_money + money_earned,
	}
	return Scoring.evaluate(chain, placements, levels, amuletos, extra)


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
	refill_hand()
	return true


func pass_turn() -> void:
	if turns_left > 0:
		turns_left -= 1


func legal_moves() -> Array:
	return Moves.enumerate(chain, hand, Scoring.MAX_TILES_PER_PLAY)


func has_legal_play() -> bool:
	for t in hand:
		if chain.fits_anywhere(t):
			return true
	return false


func is_won() -> bool:
	return score >= target


func is_lost() -> bool:
	return not is_won() and turns_left <= 0
