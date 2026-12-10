class_name Pactos
extends RefCounted
## Pactos: después de vencer a un Capo podés firmar uno. Siempre dan algo y siempre cobran algo.
## "mod" son los campos de RunModifier; "now" son efectos inmediatos (ver apply_now).

const DEFS := {
	"sangre": {"name": "Pacto de Sangre", "icon": "diablo", "good": "+3 Mult en cada jugada.",
			"bad": "-1 turno por ronda.", "mod": {"mult": 3, "turns": -1}},
	"oro": {"name": "Pacto del Oro", "icon": "cinco_de_oro", "good": "+$12 ahora.",
			"bad": "Objetivos +10%.", "mod": {"target": 1.1}, "now": {"money": 12}},
	"mano": {"name": "Pacto de la Mano", "icon": "bolsillo", "good": "+1 ficha en la mano.",
			"bad": "-1 descarte por ronda.", "mod": {"hand": 1, "discards": -1}},
	"reloj": {"name": "Pacto del Reloj", "icon": "reloj_de_bolsillo", "good": "+1 turno por ronda.",
			"bad": "Objetivos +15%.", "mod": {"turns": 1, "target": 1.15}},
	"codicia": {"name": "Pacto de la Codicia", "icon": "ahorrista", "good": "Tope de interés +$3.",
			"bad": "Todo en la tienda cuesta $1 más.", "mod": {"interest": 3, "discount": -1}},
	"hueco": {"name": "Pacto del Hueco", "icon": "la_yapa", "good": "+1 lugar para amuletos.",
			"bad": "-$1 en cada ronda ganada.", "mod": {"amuleto_slots": 1, "reward": -1}},
	"saber": {"name": "Pacto del Saber", "icon": "maestro", "good": "Sube 1 nivel todas las jugadas.",
			"bad": "Objetivos +20%.", "mod": {"target": 1.2}, "now": {"levels": 1}},
	"fuego": {"name": "Pacto del Fuego", "icon": "fuego", "good": "4 fichas al azar de tu colección se vuelven de Fuego.",
			"bad": "Perdés $6.", "now": {"enhance": Tile.Enhancement.FIRE, "count": 4, "money": -6}},
	"riesgo": {"name": "Pacto del Riesgo", "icon": "doble_o_nada", "good": "x1.5 Mult en todas las jugadas.",
			"bad": "Objetivos +35%.", "mod": {"xmult": 1.5, "target": 1.35}},
	"pozo": {"name": "Pacto del Pozo", "icon": "pozo_profundo", "good": "+2 descartes por ronda.",
			"bad": "-1 ficha en la mano.", "mod": {"discards": 2, "hand": -1}},
	"brazo": {"name": "Pacto del Brazo", "icon": "manos_rapidas", "good": "+1 ficha por turno.",
			"bad": "-1 turno por ronda.", "mod": {"tiles": 1, "turns": -1}},
	"tijera": {"name": "Pacto de la Tijera", "icon": "tijera", "good": "Se queman tus 4 fichas más bajas.",
			"bad": "Perdés $3.", "now": {"cut": 4, "money": -3}},
}


static func ids() -> Array:
	return DEFS.keys()


static func display_name(id: String) -> String:
	return DEFS[id]["name"]


static func modifier(id: String) -> RunModifier:
	return RunModifier.new(DEFS[id]["name"], DEFS[id].get("mod", {}))


## Elige `count` pactos que el jugador todavía no firmó.
static func offer(run: RunState, count: int = 2) -> Array[String]:
	var pool: Array = DEFS.keys().filter(func(i): return not run.pactos.has(i))
	RunRng.shuffle(pool, run.rng.stream("pactos"))
	var out: Array[String] = []
	for i in mini(count, pool.size()):
		out.append(pool[i])
	return out


static func sign(id: String, run: RunState) -> void:
	run.pactos.append(id)
	var now: Dictionary = DEFS[id].get("now", {})
	run.money = maxi(0, run.money + int(now.get("money", 0)))
	if now.has("levels"):
		for j in Scoring.Jugada.values():
			run.levels[j] = run.levels.get(j, 1) + int(now["levels"])
	if now.has("enhance"):
		var plain := run.collection.filter(func(t): return t.enhancement == Tile.Enhancement.NONE)
		RunRng.shuffle(plain, run.rng.stream("pactos"))
		for i in mini(int(now["count"]), plain.size()):
			plain[i].enhancement = int(now["enhance"])
	if now.has("cut"):
		var sorted := run.collection.duplicate()
		sorted.sort_custom(func(a, b): return a.pips() < b.pips())
		for i in mini(int(now["cut"]), sorted.size() - 12):
			run.collection.erase(sorted[i])
