class_name Shop
extends RefCounted
## La tienda entre rondas: amuletos y tizas (suben el nivel de una jugada).

const AMULETO_SLOTS := 2
const TIZA_SLOTS := 2
const TIZA_PRICE := 3
const REROLL_BASE := 5

var run: RunState
## Cada oferta: { "kind": "amuleto"|"tiza", "amuleto": Amuleto, "jugada": int, "price": int, "sold": bool }
var offers: Array[Dictionary] = []
var reroll_cost: int = REROLL_BASE
var _rng: RandomNumberGenerator


func _init(p_run: RunState) -> void:
	run = p_run
	_rng = run.rng.stream("tienda")
	_generate()


func _generate() -> void:
	offers.clear()
	var pool: Array = Catalog.amuleto_ids().filter(func(id): return not run.has_amuleto(id))
	RunRng.shuffle(pool, _rng)
	for i in mini(AMULETO_SLOTS, pool.size()):
		var am := Catalog.create_amuleto(pool[i])
		offers.append({"kind": "amuleto", "amuleto": am, "jugada": -1, "price": am.price, "sold": false})
	for i in TIZA_SLOTS:
		var jugada := _rng.randi_range(0, Scoring.Jugada.size() - 1)
		offers.append({"kind": "tiza", "amuleto": null, "jugada": jugada, "price": TIZA_PRICE, "sold": false})


## Devuelve "" si se puede comprar, o el motivo por el que no.
func why_not(index: int) -> String:
	var offer := offers[index]
	if offer["sold"]:
		return "Ya lo compraste."
	if run.money < offer["price"]:
		return "No te alcanza la plata."
	if offer["kind"] == "amuleto" and not run.can_add_amuleto():
		return "No tenés lugar para más amuletos (máx. %d). Vendé uno." % RunState.MAX_AMULETOS
	return ""


func buy(index: int) -> bool:
	if why_not(index) != "":
		return false
	var offer := offers[index]
	run.money -= offer["price"]
	offer["sold"] = true
	if offer["kind"] == "amuleto":
		run.amuletos.append(offer["amuleto"])
	else:
		var j: int = offer["jugada"]
		run.levels[j] = run.levels.get(j, 1) + 1
	return true


func reroll() -> bool:
	if run.money < reroll_cost:
		return false
	run.money -= reroll_cost
	reroll_cost += 1
	_generate()
	return true


static func sell_value(am: Amuleto) -> int:
	return maxi(1, am.price / 2)


func sell(amuleto_index: int) -> void:
	var am := run.amuletos[amuleto_index]
	run.money += sell_value(am)
	run.amuletos.remove_at(amuleto_index)
