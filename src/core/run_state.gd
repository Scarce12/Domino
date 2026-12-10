class_name RunState
extends RefCounted
## Una run completa: 8 mesas de 3 rivales, dinero, colección de fichas, amuletos y niveles.

const MESAS := 8
## Objetivo del primer rival de cada mesa. Ajustado con tools/simulate.gd.
const BASE_TARGETS: Array[int] = [300, 800, 1800, 3500, 6500, 11000, 17000, 26000]
const RIVALS := [
	{"name": "El Parroquiano", "target_mult": 1.0, "reward": 3},
	{"name": "El Veterano", "target_mult": 1.5, "reward": 4},
	{"name": "El Capo", "target_mult": 2.0, "reward": 5},
]
const MAX_AMULETOS := 5
const START_MONEY := 4
const INTEREST_STEP := 5
const INTEREST_MAX := 5

var seed_text: String
var rng: RunRng
var mesa: int = 1
var rival: int = 0
var money: int = START_MONEY
var collection: Array[Tile] = []
var amuletos: Array[Amuleto] = []
var levels: Dictionary = {}
var current_round: RoundState
var is_over := false
var is_victory := false
var rounds_won: int = 0
var best_play: int = 0


func _init(p_seed: String) -> void:
	seed_text = p_seed
	rng = RunRng.new(p_seed)
	collection = Pozo.standard_set(6)


## Semilla legible al azar (no determinista: solo para empezar runs nuevas).
static func random_seed() -> String:
	const CHARS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var s := ""
	for i in 8:
		s += CHARS[randi() % CHARS.length()]
	return s


func rival_info() -> Dictionary:
	return RIVALS[rival]


func current_target() -> int:
	return int(round(BASE_TARGETS[mesa - 1] * float(rival_info()["target_mult"])))


func start_round() -> RoundState:
	current_round = RoundState.new(collection, rng.stream("pozo"), current_target(), levels, amuletos)
	current_round.base_money = money
	return current_round


func play(placements: Array[Placement]) -> PlayResult:
	var result := current_round.play(placements)
	if result.valid:
		best_play = maxi(best_play, result.total)
	return result


## Llamar al ganar la ronda. Cobra las recompensas, avanza al siguiente rival y
## devuelve el detalle: [{ "label": String, "amount": int }].
func cash_out() -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	var info := rival_info()
	lines.append({"label": "Venciste a %s" % info["name"], "amount": info["reward"]})
	if current_round.turns_left > 0:
		lines.append({"label": "Turnos sin usar (%d)" % current_round.turns_left,
				"amount": current_round.turns_left})
	if current_round.money_earned > 0:
		lines.append({"label": "Fichas doradas", "amount": current_round.money_earned})
	var interest := mini(money / INTEREST_STEP, INTEREST_MAX)
	if interest > 0:
		lines.append({"label": "Interés ($1 cada $%d)" % INTEREST_STEP, "amount": interest})
	for line in lines:
		money += line["amount"]
	rounds_won += 1
	_advance()
	return lines


func fail() -> void:
	is_over = true
	is_victory = false


func _advance() -> void:
	rival += 1
	if rival >= RIVALS.size():
		rival = 0
		mesa += 1
		if mesa > MESAS:
			mesa = MESAS
			is_over = true
			is_victory = true


func can_add_amuleto() -> bool:
	return amuletos.size() < MAX_AMULETOS


func has_amuleto(id: String) -> bool:
	for am in amuletos:
		if am.id == id:
			return true
	return false
