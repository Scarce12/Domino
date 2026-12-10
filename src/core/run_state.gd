class_name RunState
extends RefCounted
## Una run completa: 8 mesas de 3 rivales, dinero, colección de fichas, amuletos, estampitas y niveles.

const SAVE_VERSION := 1
const MESAS := 8
## Objetivo del primer rival de cada mesa. Ajustado con tools/simulate.gd.
const BASE_TARGETS: Array[int] = [300, 800, 1800, 3500, 6500, 11000, 17000, 26000]
const RIVALS := [
	{"name": "El Parroquiano", "target_mult": 1.0, "reward": 3},
	{"name": "El Veterano", "target_mult": 1.5, "reward": 4},
	{"name": "El Capo", "target_mult": 1.75, "reward": 5},
]
const CAPO_INDEX := 2
const MAX_AMULETOS := 5
const MAX_CONSUMABLES := 2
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
## Ids de estampitas guardadas.
var consumables: Array[String] = []
var levels: Dictionary = {}
## Un Capo por mesa, sorteado al empezar la run.
var capo_ids: Array[String] = []
var current_round: RoundState
var is_over := false
var is_victory := false
var rounds_won: int = 0
var best_play: int = 0


func _init(p_seed: String, assign_capos: bool = true) -> void:
	seed_text = p_seed
	rng = RunRng.new(p_seed)
	collection = Pozo.standard_set(6)
	if assign_capos:
		var pool: Array = Catalog.capo_ids()
		RunRng.shuffle(pool, rng.stream("capos"))
		for i in MESAS:
			capo_ids.append(pool[i % pool.size()])


## Semilla legible al azar (no determinista: solo para empezar runs nuevas).
static func random_seed() -> String:
	const CHARS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var s := ""
	for i in 8:
		s += CHARS[randi() % CHARS.length()]
	return s


func rival_info() -> Dictionary:
	return RIVALS[rival]


func is_capo_round() -> bool:
	return rival == CAPO_INDEX


## Nombre del rival actual (el Capo usa su propio nombre).
func rival_name() -> String:
	if is_capo_round():
		return mesa_capo().display_name
	return rival_info()["name"]


func mesa_capo() -> Capo:
	return Catalog.create_capo(capo_ids[mesa - 1])


func current_target() -> int:
	return int(round(BASE_TARGETS[mesa - 1] * float(rival_info()["target_mult"])))


func start_round() -> RoundState:
	var capo: Capo = mesa_capo() if is_capo_round() else null
	current_round = RoundState.new(collection, rng.stream("pozo"), current_target(), levels, amuletos, capo)
	current_round.base_money = money
	return current_round


func play(placements: Array[Placement]) -> PlayResult:
	var result := current_round.play(placements)
	if result.valid:
		best_play = maxi(best_play, result.total)
	return result


func interest_cap() -> int:
	var cap := INTEREST_MAX
	for am in amuletos:
		cap += am.interest_cap_bonus()
	return cap


## Llamar al ganar la ronda. Cobra las recompensas, avanza al siguiente rival y
## devuelve el detalle: [{ "label": String, "amount": int }].
func cash_out() -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	lines.append({"label": "Venciste a %s" % rival_name(), "amount": rival_info()["reward"]})
	if current_round.turns_left > 0:
		lines.append({"label": "Turnos sin usar (%d)" % current_round.turns_left,
				"amount": current_round.turns_left})
	if current_round.money_earned != 0:
		lines.append({"label": "Ganado en la mesa", "amount": current_round.money_earned})
	for am in amuletos:
		lines.append_array(am.cash_out_lines(current_round))
	var interest := mini(money / INTEREST_STEP, interest_cap())
	if interest > 0:
		lines.append({"label": "Interés ($1 cada $%d)" % INTEREST_STEP, "amount": interest})
	for line in lines:
		money += line["amount"]
	money = maxi(money, 0)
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


func can_add_consumable() -> bool:
	return consumables.size() < MAX_CONSUMABLES


func has_amuleto(id: String) -> bool:
	for am in amuletos:
		if am.id == id:
			return true
	return false


## Usa la estampita número `index` sobre las fichas dadas. Devuelve "" o el motivo del error.
func use_consumable(index: int, targets: Array[Tile]) -> String:
	var id := consumables[index]
	var err := Estampitas.apply(id, self, current_round, targets)
	if err == "":
		consumables.remove_at(index)
	return err


# ------------------------------------------------------------------ guardado

func to_dict() -> Dictionary:
	var tiles := []
	for t in collection:
		tiles.append([t.a, t.b, t.enhancement])
	var ams := []
	for am in amuletos:
		ams.append({"id": am.id, "state": am.state})
	var lv := {}
	for j in levels:
		lv[str(j)] = levels[j]
	return {
		"version": SAVE_VERSION, "seed": seed_text, "mesa": mesa, "rival": rival, "money": money,
		"collection": tiles, "amuletos": ams, "consumables": consumables, "levels": lv,
		"capos": capo_ids, "rng": rng.save_states(), "rounds_won": rounds_won, "best_play": best_play,
	}


static func from_dict(d: Dictionary) -> RunState:
	var run := RunState.new(str(d["seed"]), false)
	run.mesa = int(d["mesa"])
	run.rival = int(d["rival"])
	run.money = int(d["money"])
	run.collection.clear()
	for t in d["collection"]:
		run.collection.append(Tile.new(int(t[0]), int(t[1]), int(t[2])))
	for a in d["amuletos"]:
		if Catalog.AMULETOS.has(a["id"]):
			var am := Catalog.create_amuleto(a["id"])
			for k in a["state"]:
				am.state[k] = a["state"][k]
			run.amuletos.append(am)
	for c in d["consumables"]:
		run.consumables.append(str(c))
	for j in d["levels"]:
		run.levels[int(j)] = int(d["levels"][j])
	for c in d["capos"]:
		run.capo_ids.append(str(c))
	run.rng.load_states(d["rng"])
	run.rounds_won = int(d["rounds_won"])
	run.best_play = int(d["best_play"])
	return run
