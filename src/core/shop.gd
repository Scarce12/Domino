class_name Shop
extends RefCounted
## La tienda entre rondas: amuletos, tizas, estampitas y sobres.

const AMULETO_SLOTS := 2
const CONSUMABLE_SLOTS := 2
## Sobres por tienda: no cambian al barajar (se renuevan con cada rival).
const SOBRE_SLOTS := 1
const TIZA_PRICE := 3
const SOBRE_PRICE := 4
const REROLL_BASE := 5
## Probabilidad de cada rareza al sortear un amuleto: común, poco común, raro, legendario.
const RARITY_WEIGHTS := [62.0, 27.0, 9.0, 2.0]
const SOBRES := {
	"fichas": {"name": "Sobre de Fichas", "desc": "Elegí 1 de 3 fichas especiales para sumar a tu colección."},
	"estampitas": {"name": "Sobre de Estampitas", "desc": "Elegí 1 de 3 estampitas."},
	"tizas": {"name": "Sobre de Tizas", "desc": "Elegí 1 de 3 tizas: la jugada sube de nivel al instante."},
}

var run: RunState
## Cada oferta: { "kind": "amuleto"|"tiza"|"estampita"|"sobre", "amuleto": Amuleto, "jugada": int,
##                "id": String, "price": int, "sold": bool }
var offers: Array[Dictionary] = []
var reroll_cost: int = REROLL_BASE
var _rng: RandomNumberGenerator


func _init(p_run: RunState) -> void:
	run = p_run
	_rng = run.rng.stream("tienda")
	_generate()
	var ids: Array = SOBRES.keys()
	for i in SOBRE_SLOTS:
		var id: String = ids[_rng.randi_range(0, ids.size() - 1)]
		ids.erase(id)
		offers.append(_offer("sobre", {"id": id, "price": SOBRE_PRICE}))


func _offer(kind: String, data: Dictionary) -> Dictionary:
	var o := {"kind": kind, "amuleto": null, "jugada": -1, "id": "", "price": 0, "sold": false}
	o.merge(data, true)
	o["price"] = maxi(1, int(o["price"]) - run.price_discount())
	return o


## Regenera amuletos y consumibles (el sobre se mantiene al barajar).
func _generate() -> void:
	var sobres: Array[Dictionary] = []
	for o in offers:
		if o["kind"] == "sobre":
			sobres.append(o)
	offers.clear()
	var taken: Array = []
	for i in AMULETO_SLOTS:
		var am := random_amuleto(_rng, taken)
		if am:
			taken.append(am.id)
			offers.append(_offer("amuleto", {"amuleto": am, "price": am.price}))
	for i in CONSUMABLE_SLOTS:
		if _rng.randf() < 0.5:
			offers.append(_offer("tiza", {"jugada": _rng.randi_range(0, Scoring.Jugada.size() - 1),
					"price": TIZA_PRICE}))
		else:
			var ids := Estampitas.ids()
			var id: String = ids[_rng.randi_range(0, ids.size() - 1)]
			offers.append(_offer("estampita", {"id": id, "price": Estampitas.price(id)}))
	offers.append_array(sobres)


## Sortea un amuleto que el jugador no tenga, respetando las probabilidades de rareza.
func random_amuleto(rng: RandomNumberGenerator, exclude: Array = []) -> Amuleto:
	var roll := rng.randf() * 100.0
	var rarity := 0
	var acc := 0.0
	for r in RARITY_WEIGHTS.size():
		acc += RARITY_WEIGHTS[r]
		if roll < acc:
			rarity = r
			break
	var available: Array = []
	for id in Catalog.amuleto_ids():
		if not run.has_amuleto(id) and not exclude.has(id) and not Catalog.locked.has(id):
			available.append(id)
	if available.is_empty():
		return null
	var same: Array = available.filter(func(id): return Catalog.amuleto_rarity(id) == rarity)
	var pool: Array = same if not same.is_empty() else available
	return Catalog.create_amuleto(pool[rng.randi_range(0, pool.size() - 1)])


## Devuelve "" si se puede comprar, o el motivo por el que no.
func why_not(index: int) -> String:
	var offer := offers[index]
	if offer["sold"]:
		return "Ya lo compraste."
	if run.money < offer["price"]:
		return "No te alcanza la plata."
	if offer["kind"] == "amuleto" and not run.can_add_amuleto():
		return Lang.t("No tenés lugar para más amuletos (máx. %d). Vendé uno.") % run.max_amuletos()
	if offer["kind"] == "estampita" and not run.can_add_consumable():
		return Lang.t("No tenés lugar para más estampitas (máx. %d).") % run.max_consumables()
	return ""


## Compra la oferta. Para los sobres devuelve las opciones para elegir (si no, []).
func buy(index: int) -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	if why_not(index) != "":
		return choices
	var offer := offers[index]
	run.money -= offer["price"]
	offer["sold"] = true
	match offer["kind"]:
		"amuleto":
			run.amuletos.append(offer["amuleto"])
		"tiza":
			level_up(offer["jugada"])
		"estampita":
			run.consumables.append(offer["id"])
		"sobre":
			choices = open_sobre(offer["id"])
	return choices


func level_up(jugada: int) -> void:
	run.levels[jugada] = run.levels.get(jugada, 1) + 1


## Las 3 opciones de un sobre: { "kind": "tile"|"estampita"|"tiza", "tile": Tile, "id": String, "jugada": int }
func open_sobre(sobre_id: String) -> Array[Dictionary]:
	var rng := run.rng.stream("sobres")
	var choices: Array[Dictionary] = []
	var used: Array = []
	for i in 3:
		match sobre_id:
			"fichas":
				var a := rng.randi_range(0, Estampitas.MAX_PIP)
				var b := rng.randi_range(0, Estampitas.MAX_PIP)
				var enh: int = Tile.Enhancement.NONE
				if rng.randf() < 0.7:
					enh = rng.randi_range(1, Tile.Enhancement.size() - 1)
				choices.append({"kind": "tile", "tile": Tile.new(mini(a, b), maxi(a, b), enh)})
			"estampitas":
				var ids := Estampitas.ids().filter(func(x): return not used.has(x))
				var id: String = ids[rng.randi_range(0, ids.size() - 1)]
				used.append(id)
				choices.append({"kind": "estampita", "id": id})
			"tizas":
				var options := range(Scoring.Jugada.size()).filter(func(x): return not used.has(x))
				var j: int = options[rng.randi_range(0, options.size() - 1)]
				used.append(j)
				choices.append({"kind": "tiza", "jugada": j})
	return choices


## Aplica la opción elegida de un sobre. Devuelve "" o el motivo si no se pudo.
func take_choice(choice: Dictionary) -> String:
	match choice["kind"]:
		"tile":
			run.collection.append(choice["tile"])
		"estampita":
			if not run.can_add_consumable():
				return "No tenés lugar para más estampitas."
			run.consumables.append(choice["id"])
		"tiza":
			level_up(choice["jugada"])
	return ""


func reroll() -> bool:
	if run.money < reroll_cost:
		return false
	run.money -= reroll_cost
	reroll_cost += 1
	_generate()
	return true


static func sell_value(am: Amuleto) -> int:
	return maxi(1, am.price / 2) + am.sell_bonus()


func sell(amuleto_index: int) -> void:
	var am := run.amuletos[amuleto_index]
	run.money += sell_value(am)
	run.amuletos.remove_at(amuleto_index)


func sell_consumable(index: int) -> void:
	run.money += 1
	run.consumables.remove_at(index)
