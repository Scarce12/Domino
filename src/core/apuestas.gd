class_name Apuestas
extends RefCounted
## Apuestas (dificultad): cada nivel suma su regla a todas las anteriores.

const MAX := 8
const DEFS := [
	{"name": "Mesa Blanca", "desc": "Las reglas de siempre.", "color": "e8e0c8", "mod": {}},
	{"name": "Mesa Roja", "desc": "El Parroquiano no paga recompensa.", "color": "c8412f", "mod": {}},
	{"name": "Mesa Verde", "desc": "Objetivos +20%.", "color": "3c9a4a", "mod": {"target": 1.2}},
	{"name": "Mesa Azul", "desc": "-1 descarte por ronda.", "color": "2a8fbd", "mod": {"discards": -1}},
	{"name": "Mesa Negra", "desc": "Todo en la tienda cuesta $1 más.", "color": "2a2a2a", "mod": {"discount": -1}},
	{"name": "Mesa Violeta", "desc": "Objetivos +20% (otra vez).", "color": "7b4aa8", "mod": {"target": 1.2}},
	{"name": "Mesa Naranja", "desc": "Tope de interés -$2.", "color": "d07a1c", "mod": {"interest": -2}},
	{"name": "Mesa Dorada", "desc": "-1 turno por ronda. Solo para leyendas.", "color": "e0b440", "mod": {"turns": -1}},
]


static func display_name(level: int) -> String:
	return DEFS[clampi(level, 1, MAX) - 1]["name"]


## Modificadores acumulados hasta el nivel dado.
static func modifiers(level: int) -> Array[RunModifier]:
	var out: Array[RunModifier] = []
	for i in clampi(level, 1, MAX):
		if not DEFS[i]["mod"].is_empty():
			out.append(RunModifier.new(DEFS[i]["name"], DEFS[i]["mod"]))
	return out
