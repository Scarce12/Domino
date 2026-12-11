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
## Lo último que hizo el Capo con las manos (ver Capo.act); la pantalla lo anima y lo vacía.
var capo_action: Dictionary = {}
## Fichas con candado este turno: no se pueden jugar ni descartar.
var locked: Array[Tile] = []
## Fichas boca abajo en la mano: no se ven hasta jugarlas o descartarlas.
var face_down: Array[Tile] = []
## Azar de la ronda (para lo que hace el Capo).
var rng: RandomNumberGenerator
## Si es true, el Capo mete mano apenas termina cada jugada. La pantalla lo apaga para hacerlo
## después de animar la jugada (llamando a capo_turn()).
var auto_capo_turn := true


func _init(collection: Array[Tile], rng: RandomNumberGenerator, p_target: int,
		p_levels: Dictionary = {}, p_amuletos: Array[Amuleto] = [], p_capo: Capo = null) -> void:
	pozo = Pozo.new(collection, rng)
	self.rng = rng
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
	_capo_turn()


## Al empezar cada turno el Capo puede meter mano (y se sueltan los candados del turno anterior).
func capo_turn() -> void:
	_capo_turn()


func _capo_turn() -> void:
	locked.clear()
	capo_action = {}
	if capo and turns_left > 0:
		capo_action = capo.act(self)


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
		if locked.has(p.tile):
			return PlayResult.invalid(Lang.t("%s: esa ficha tiene candado este turno.") % capo.display_name)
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
		face_down.erase(p.tile)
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
	if auto_capo_turn:
		_capo_turn()
	return result


## Devuelve fichas al fondo del pozo y roba la misma cantidad. No consume turno.
func discard(tiles: Array[Tile]) -> bool:
	if discards_left <= 0 or tiles.is_empty() or tiles.size() > MAX_DISCARD:
		return false
	for t in tiles:
		if not hand.has(t) or locked.has(t):
			return false
	for t in tiles:
		hand.erase(t)
		face_down.erase(t)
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
		if auto_capo_turn:
			_capo_turn()


func legal_moves() -> Array:
	return Moves.enumerate(chain, playable_hand(), max_tiles, allowed_sides())


## La mano sin las fichas con candado.
func playable_hand() -> Array[Tile]:
	if locked.is_empty():
		return hand
	var out: Array[Tile] = []
	for t in hand:
		if not locked.has(t):
			out.append(t)
	return out


func can_play_tile(t: Tile) -> bool:
	for side in allowed_sides():
		if chain.can_place(t, side):
			return true
	return false


func has_legal_play() -> bool:
	for t in playable_hand():
		if can_play_tile(t):
			return true
	return false


func is_won() -> bool:
	return score >= target


func is_lost() -> bool:
	return not is_won() and turns_left <= 0
