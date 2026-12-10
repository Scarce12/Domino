class_name RunState
extends RefCounted
## Una run completa: 8 mesas de 3 rivales, dinero, colección de fichas, amuletos, estampitas y niveles.

const SAVE_VERSION := 1
const MESAS := 8
## Crecimiento del objetivo por mesa en el modo infinito.
const ENDLESS_GROWTH := 1.9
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
## La persona eligió la semilla (o repitió una): la run no da logros ni desbloqueos.
var seeded := false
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
## Modo infinito: después de ganar la mesa 8 se sigue jugando con objetivos que se disparan.
var endless := false
var rounds_won: int = 0
var best_play: int = 0
## Juego inicial, nivel de apuesta y pactos firmados.
var juego: String = "clasico"
var apuesta: int = 1
var pactos: Array[String] = []
## Estadísticas para el perfil.
var max_money: int = 0
var estampitas_used: int = 0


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
## Run nueva con juego inicial y apuesta.
static func create(p_seed: String, p_juego: String = "clasico", p_apuesta: int = 1) -> RunState:
	var run := RunState.new(p_seed)
	run.juego = p_juego if Juegos.DEFS.has(p_juego) else "clasico"
	run.apuesta = clampi(p_apuesta, 1, Apuestas.MAX)
	Juegos.setup(run.juego, run)
	return run


## Efectos ocultos de la run (juego inicial, apuesta y pactos).
func modifiers() -> Array[Amuleto]:
	var out: Array[Amuleto] = []
	out.append(Juegos.modifier(juego))
	out.append_array(Apuestas.modifiers(apuesta))
	for p in pactos:
		out.append(Pactos.modifier(p))
	return out


## Amuletos más efectos ocultos: lo que participa del puntaje.
func effects() -> Array[Amuleto]:
	var out: Array[Amuleto] = amuletos.duplicate()
	out.append_array(modifiers())
	return out


func max_amuletos() -> int:
	var n := MAX_AMULETOS
	for m in modifiers():
		n += (m as RunModifier).amuleto_slots
	return n


func max_consumables() -> int:
	var n := MAX_CONSUMABLES
	for m in modifiers():
		n += (m as RunModifier).consumable_slots
	return n


func target_factor() -> float:
	var f := 1.0
	for m in modifiers():
		f *= (m as RunModifier).target
	return f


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
	_ensure_capos()
	return Catalog.create_capo(capo_ids[mesa - 1])


## En el modo infinito cada mesa nueva sortea su Capo (con su propio flujo de azar).
func _ensure_capos() -> void:
	var pool: Array = Catalog.capo_ids()
	var crng := rng.stream("capos_infinito")
	while capo_ids.size() < mesa:
		capo_ids.append(pool[crng.randi_range(0, pool.size() - 1)])


## Objetivo base de una mesa: la tabla hasta la 8 y, en el modo infinito, x1,9 por mesa.
static func base_target(m: int) -> int:
	if m <= MESAS:
		return BASE_TARGETS[m - 1]
	return int(round(BASE_TARGETS[MESAS - 1] * pow(ENDLESS_GROWTH, m - MESAS) / 100.0)) * 100


## Sigue jugando después de ganar: mesa 9 en adelante.
func continue_endless() -> void:
	endless = true
	is_over = false
	is_victory = false
	mesa = MESAS + 1
	rival = 0
	_ensure_capos()


func mesa_label() -> String:
	if mesa > MESAS:
		return Lang.t("Mesa %d (infinito)") % mesa
	return Lang.t("Mesa %d/%d") % [mesa, MESAS]


func current_target() -> int:
	var capo_factor := mesa_capo().target_factor() if is_capo_round() else 1.0
	return int(round(base_target(mesa) * float(rival_info()["target_mult"]) * target_factor() * capo_factor))


func start_round() -> RoundState:
	var capo: Capo = mesa_capo() if is_capo_round() else null
	current_round = RoundState.new(collection, rng.stream("pozo"), current_target(), levels, effects(), capo)
	current_round.base_money = money
	return current_round


func play(placements: Array[Placement]) -> PlayResult:
	var result := current_round.play(placements)
	if result.valid:
		best_play = maxi(best_play, result.total)
	return result


func interest_cap() -> int:
	var cap := INTEREST_MAX
	for am in effects():
		cap += am.interest_cap_bonus()
	return maxi(cap, 0)


## Llamar al ganar la ronda. Cobra las recompensas, avanza al siguiente rival y
## devuelve el detalle: [{ "label": String, "amount": int }].
func cash_out() -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	var reward: int = rival_info()["reward"]
	if apuesta >= 2 and rival == 0:
		reward = 0
	lines.append({"label": Lang.t("Venciste a %s") % rival_name(), "amount": reward})
	if current_round.turns_left > 0:
		lines.append({"label": Lang.t("Turnos sin usar (%d)") % current_round.turns_left,
				"amount": current_round.turns_left})
	if current_round.money_earned != 0:
		lines.append({"label": "Ganado en la mesa", "amount": current_round.money_earned})
	for am in effects():
		lines.append_array(am.cash_out_lines(current_round))
	var interest := mini(money / INTEREST_STEP, interest_cap())
	if interest > 0:
		lines.append({"label": Lang.t("Interés ($1 cada $%d)") % INTEREST_STEP, "amount": interest})
	for line in lines:
		money += line["amount"]
	money = maxi(money, 0)
	max_money = maxi(max_money, money)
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
		if mesa > MESAS and not endless:
			mesa = MESAS
			is_over = true
			is_victory = true


## La Fénix: si la tenés, se quema y la ronda se vuelve a jugar.
func try_revive() -> bool:
	for i in amuletos.size():
		if amuletos[i].id == "fenix":
			amuletos.remove_at(i)
			return true
	return false


## Descuento total sobre los precios de la tienda.
func price_discount() -> int:
	var d := 0
	for am in effects():
		d += am.price_discount()
	return d


func can_add_amuleto() -> bool:
	return amuletos.size() < max_amuletos()


func can_add_consumable() -> bool:
	return consumables.size() < max_consumables()


func has_amuleto(id: String) -> bool:
	for am in amuletos:
		if am.id == id:
			return true
	return false


## Usa la estampita número `index` sobre las fichas dadas. Devuelve "" o el motivo del error.
func use_consumable(index: int, targets: Array[Tile], in_round: bool = true) -> String:
	var id := consumables[index]
	var err := Estampitas.apply(id, self, current_round if in_round else null, targets)
	if err == "":
		consumables.remove_at(index)
		estampitas_used += 1
		max_money = maxi(max_money, money)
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
		"version": SAVE_VERSION, "seed": seed_text, "seeded": seeded, "mesa": mesa, "rival": rival, "money": money,
		"collection": tiles, "amuletos": ams, "consumables": consumables, "levels": lv,
		"capos": capo_ids, "endless": endless, "rng": rng.save_states(), "rounds_won": rounds_won, "best_play": best_play,
		"juego": juego, "apuesta": apuesta, "pactos": pactos, "max_money": max_money,
		"estampitas_used": estampitas_used,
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
	run.juego = str(d.get("juego", "clasico"))
	run.seeded = bool(d.get("seeded", false))
	run.endless = bool(d.get("endless", false))
	run.apuesta = int(d.get("apuesta", 1))
	for p in d.get("pactos", []):
		if Pactos.DEFS.has(p):
			run.pactos.append(str(p))
	run.max_money = int(d.get("max_money", 0))
	run.estampitas_used = int(d.get("estampitas_used", 0))
	return run
